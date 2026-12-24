/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// What fits in ChatShell's width, and how its workspace comes and goes, as
// upstream's WorkspaceManager and ResizeObserverManager. An app may animate the
// shell's width as it shows or hides the workspace, which then waits, hidden,
// for the width to settle.

import { tracked } from '@glimmer/tracking';
import { associateDestroyableChild } from '@ember/destroyable';
import { waitForPromise } from '@ember/test-waiters';
import { task, timeout } from 'ember-concurrency';
import { modifier } from 'ember-modifier';
import { afterRender } from '../../utils/after-render.ts';
import { observeResize } from '../../utils/resize-observer.ts';

// As upstream: how often it checks whether the width still changes.
const SETTLE_INTERVAL = 50;

// Upstream's fallbacks for the --cds-aichat-* properties.
const LENGTHS = {
  'history-width': 320,
  'messages-max-width': 672,
  'messages-min-width': 320,
  'workspace-min-width': 640,
};

/** One of AI Chat's layout properties, in pixels. */
export function layoutLength(
  element: Element,
  name: keyof typeof LENGTHS,
): number {
  const value = parseFloat(
    getComputedStyle(element).getPropertyValue(`--cds-aichat-${name}`),
  );

  return Number.isNaN(value) ? LENGTHS[name] : value;
}

export interface ShellWidths {
  shell: number;
  /** Inside the frame. */
  body: number;
  history: number;
  messagesMax: number;
  messagesMin: number;
  workspaceMin: number;
}

// Not client rects, which a transform around the shell would scale. There's
// nothing to measure while it isn't displayed.
function measure(shell: HTMLElement): ShellWidths | undefined {
  if (shell.offsetWidth === 0) {
    return undefined;
  }

  return {
    shell: shell.offsetWidth,
    body: shell.clientWidth,
    history: layoutLength(shell, 'history-width'),
    messagesMax: layoutLength(shell, 'messages-max-width'),
    messagesMin: layoutLength(shell, 'messages-min-width'),
    workspaceMin: layoutLength(shell, 'workspace-min-width'),
  };
}

/**
 * Calls back with a shell's widths once it has rendered, and as its size or its
 * style attribute, which can set the layout properties, changes. Returns the
 * teardown.
 */
export function observeShellWidths(
  destroyable: object,
  shell: HTMLElement,
  callback: (widths: ShellWidths) => void,
): () => void {
  const update = () => {
    const widths = measure(shell);

    if (widths) {
      callback(widths);
    }
  };

  const cancel = afterRender(destroyable, update);
  const unobserve = observeResize(shell, update);
  const styles = new MutationObserver(update);

  styles.observe(shell, { attributeFilter: ['style'] });

  return () => {
    cancel();
    unobserve();
    styles.disconnect();
  };
}

/** Whether the history fits beside the messages. */
export function fitsHistory({ body, history, messagesMin }: ShellWidths) {
  return body >= messagesMin + history;
}

export type WorkspaceState =
  'closed' | 'checking' | 'opening' | 'open' | 'checking-closing' | 'closing';

export interface ChatShellLayoutCallbacks {
  historyShown: () => void;
  historyHidden: () => void;
  workspaceOpened: () => void;
  workspaceClosed: () => void;
}

export default class ChatShellLayout {
  @tracked widths?: ShellWidths;
  @tracked workspace: WorkspaceState = 'closed';
  /** Whether the workspace slides in, not only moves into its panel. */
  @tracked isSlidingIn = false;
  /** From when the workspace's panel starts to open until it has closed. */
  @tracked isPanelShown = false;

  readonly #args: { showHistory?: boolean };
  readonly #callbacks: ChatShellLayoutCallbacks;
  #shell?: HTMLElement;
  #shown?: boolean;

  constructor(
    owner: object,
    args: { showHistory?: boolean },
    callbacks: ChatShellLayoutCallbacks,
  ) {
    associateDestroyableChild(owner, this);
    this.#args = args;
    this.#callbacks = callbacks;
  }

  get isHistoryShown() {
    return Boolean(
      this.#args.showHistory && this.widths && fitsHistory(this.widths),
    );
  }

  get isAtMessagesMaxWidth() {
    return Boolean(this.widths && this.widths.shell <= this.widths.messagesMax);
  }

  /** What the shell takes to show the workspace beside the messages. */
  get #workspaceFitWidth() {
    if (!this.widths) {
      return 0;
    }

    const { workspaceMin, messagesMin, history } = this.widths;

    return workspaceMin + messagesMin + (this.#args.showHistory ? history : 0);
  }

  get #fitsWorkspace() {
    return !this.widths || this.widths.shell >= this.#workspaceFitWidth;
  }

  get isWorkspaceOpen() {
    return this.workspace === 'open';
  }

  get isWorkspaceInPanel() {
    return this.isWorkspaceOpen && !this.#fitsWorkspace;
  }

  get isWorkspaceInline() {
    return this.workspace !== 'closed' && !this.isWorkspaceInPanel;
  }

  get isWorkspaceRendered() {
    return this.workspace !== 'closed' || this.isPanelShown;
  }

  get classes() {
    const state = this.workspace;

    return [
      state !== 'closed' && state !== 'open' && `workspace-${state}`,
      this.isWorkspaceInline &&
        state !== 'checking' &&
        'workspace-in-container',
    ];
  }

  observe = modifier((shell: HTMLElement) => {
    this.#shell = shell;

    return observeShellWidths(this, shell, this.#update);
  });

  #update = (widths: ShellWidths) => {
    const previous = this.widths;

    if (
      previous &&
      Object.entries(widths).every(
        ([name, value]) => previous[name as keyof ShellWidths] === value,
      )
    ) {
      return;
    }

    this.widths = widths;

    const fits = fitsHistory(widths);

    if (this.#args.showHistory && previous && fitsHistory(previous) !== fits) {
      if (fits) {
        this.#callbacks.historyShown();
      } else {
        this.#callbacks.historyHidden();
      }
    }
  };

  /** Runs after `observe`, whose first measurement it needs. */
  syncWorkspace = modifier((_shell: HTMLElement, [show]: [show: boolean]) =>
    afterRender(this, () => this.#showWorkspace(show)),
  );

  #showWorkspace(show: boolean) {
    const previous = this.#shown;

    // The modifier runs again when the argument is set to what it was.
    if (show === previous) {
      return;
    }

    this.#shown = show;

    if (previous === undefined) {
      this.workspace = show ? 'open' : 'closed';

      return;
    }

    void this.settleWidth.cancelAll();

    if (!show && this.workspace === 'open') {
      this.#callbacks.workspaceClosed();
    }

    // The app may be about to widen the shell for the workspace, or to narrow
    // it again.
    if (
      this.#fitsWorkspace !== show &&
      window.innerWidth >= this.#workspaceFitWidth
    ) {
      this.workspace = show ? 'checking' : 'checking-closing';
      void this.settleWidth.perform(show);
    } else {
      this.#finish(show);
    }
  }

  settleWidth = task(async (show: boolean) => {
    const shell = this.#shell!;
    const start = shell.offsetWidth;
    let last = start;
    let isSettled = false;

    while (!isSettled) {
      await timeout(SETTLE_INTERVAL);
      // Until a frame has rendered, a transition hasn't moved on.
      await waitForPromise(
        new Promise((resolve) => requestAnimationFrame(resolve)),
      );

      const width = shell.offsetWidth;

      if (Math.abs(width - start) > 1) {
        this.workspace = show ? 'opening' : 'closing';
      }

      isSettled = width === last;
      last = width;
    }

    this.#finish(show);
  });

  #finish(show: boolean) {
    if (!show) {
      this.workspace = 'closed';

      return;
    }

    const widths = measure(this.#shell!);

    if (widths) {
      this.#update(widths);
    }

    this.isSlidingIn = !this.#fitsWorkspace;
    this.workspace = 'open';
    this.#callbacks.workspaceOpened();
  }

  panelOpening = () => {
    this.isPanelShown = true;
  };

  panelOpened = () => {
    this.isSlidingIn = false;
  };

  panelClosed = () => {
    this.isPanelShown = false;
    this.isSlidingIn = false;
  };
}
