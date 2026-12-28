/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import WorkspaceShellHeader from './workspace-shell-header.gts';
import './workspace-shell.scss';
import { afterRender } from '../../utils/after-render.ts';
import { observeResize } from '../../utils/resize-observer.ts';

import type { WithBoundArgs } from '@glint/template';

export interface WorkspaceShellSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Enables automatic header collapsible behavior: the header yielded to
     * the `header` block becomes collapsible whenever the body would
     * otherwise have less room than the header itself takes up.
     * @default false
     */
    autoCollapsibleHeader?: boolean;
  };
  Blocks: {
    toolbar: [];
    notification: [];
    /**
     * Yields a `WorkspaceShellHeader` pre-bound with `@collapsible` driven
     * by `@autoCollapsibleHeader` - use this instead of importing
     * `WorkspaceShellHeader` directly to get the automatic behavior (same
     * `WithBoundArgs` pattern `Layer` uses for its own ambient context).
     */
    header: [
      WorkspaceShellHeader: WithBoundArgs<
        typeof WorkspaceShellHeader,
        'collapsible' | 'onInsert'
      >,
    ];
    body: [];
    footer: [];
  };
}

/**
 * Ported, simplified version of upstream's `HeaderCollapsibleManager`: sums
 * the current heights of the toolbar/notification/header/footer areas
 * against the shell's own total height, and reports whether the header
 * should collapse to leave the body enough room. The expanded header
 * height is captured once (the first time it's seen un-collapsed) and
 * reused for all later calculations, so collapsing the header doesn't
 * itself change the measurement it's based on and cause it to flip back
 * open every other frame.
 */
class CollapseTracker {
  private expandedHeaderHeight?: number;

  measure(root: HTMLElement): boolean {
    const height = (selector: string) =>
      root.querySelector<HTMLElement>(selector)?.offsetHeight ?? 0;
    const toolbarHeight = height('.cds-aichat-workspace-shell__toolbar');
    const notificationHeight = height(
      '.cds-aichat-workspace-shell__notification',
    );
    const footerHeight = height('.cds-aichat-workspace-shell__footer');
    const currentHeaderHeight = height(
      '.cds-aichat-workspace-shell__header, .cds-aichat-workspace-shell__header-details',
    );

    const isCurrentlyCollapsed = Boolean(
      root.querySelector('.cds-aichat-workspace-shell__header-details'),
    );

    if (
      !this.expandedHeaderHeight &&
      !isCurrentlyCollapsed &&
      currentHeaderHeight > 0
    ) {
      this.expandedHeaderHeight = currentHeaderHeight;
    }

    const headerHeight = this.expandedHeaderHeight || currentHeaderHeight;
    const availableBodyHeight =
      root.offsetHeight -
      toolbarHeight -
      notificationHeight -
      headerHeight -
      footerHeight;

    return availableBodyHeight < headerHeight;
  }
}

/**
 * The outer AI Chat "workspace" surface: a vertical stack of an optional
 * toolbar, notification area, header, scrollable body and footer.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-workspace-shell`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/workspace-shell).
 */
export default class WorkspaceShell extends Component<WorkspaceShellSignature> {
  @tracked shouldCollapseHeader = false;
  // One per header: it remembers the expanded header's height.
  @tracked private tracker = new CollapseTracker();

  observeCollapse = modifier((element: HTMLElement) => {
    // Read here, so that a new one measures again.
    const { tracker } = this;

    if (!this.args.autoCollapsibleHeader) {
      return undefined;
    }

    return observeResize(element, () => {
      this.shouldCollapseHeader = tracker.measure(element);
    });
  });

  #hasHadHeader = false;

  // Expands a header that replaces another, to measure its own height.
  measureAnew = (): void => {
    if (!this.#hasHadHeader) {
      this.#hasHadHeader = true;

      return;
    }

    afterRender(this, () => {
      this.tracker = new CollapseTracker();
      this.shouldCollapseHeader = false;
    });
  };

  <template>
    <div
      class="cds-aichat-workspace-shell"
      ...attributes
      {{this.observeCollapse}}
    >
      <div class="cds-aichat-workspace-shell__toolbar">
        {{~yield to="toolbar"~}}
      </div>
      <div class="cds-aichat-workspace-shell__notification">
        {{~yield to="notification"~}}
      </div>
      {{yield
        (component
          WorkspaceShellHeader
          collapsible=(if @autoCollapsibleHeader this.shouldCollapseHeader)
          onInsert=this.measureAnew
        )
        to="header"
      }}
      <div class="cds-aichat-workspace-shell__body-wrapper">
        {{~yield to="body"~}}
      </div>
      {{~yield to="footer"~}}
    </div>
  </template>
}
