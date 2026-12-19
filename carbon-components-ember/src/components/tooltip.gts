/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import { task, timeout } from 'ember-concurrency';
import { scheduleTask } from 'ember-lifeline';
import Popover from './popover.gts';
import { isActivationKey } from '../utils/keyboard.ts';
import { afterRender } from '../utils/after-render.ts';

import type Owner from '@ember/owner';
import type { ModifierLike } from '@glint/template';
import type { PopoverAlignment, PopoverSignature } from './popover.gts';

/**
 * Names or describes the trigger, as Carbon React does by cloning it with
 * `aria-labelledby` or `aria-describedby`. A value of the trigger's own wins
 * while it has one. That comes from the caller's template, whose changes no
 * modifier sees, so it watches the attribute.
 */
function describe(
  trigger: Element,
  attribute: 'aria-labelledby' | 'aria-describedby',
  id: string,
) {
  const sync = () => {
    if (!trigger.hasAttribute(attribute)) {
      trigger.setAttribute(attribute, id);
    }
  };

  sync();
  const observer = new MutationObserver(sync);

  observer.observe(trigger, { attributeFilter: [attribute] });

  return () => {
    observer.disconnect();

    if (trigger.getAttribute(attribute) === id) {
      trigger.removeAttribute(attribute);
    }
  };
}

/**
 * Observe a press before the trigger takes focus, even if the trigger stops
 * propagation. Capture clicks too so DismissibleTag's button still closes
 * the tooltip. A release outside the wrapper ends the press as well.
 */
const onTriggerEvents = modifier(
  (
    wrapper: HTMLElement,
    [onClick, onMouseDown, onMouseUp]: [
      (event: MouseEvent) => void,
      (event: MouseEvent) => void,
      () => void,
    ],
  ) => {
    const controller = new AbortController();
    const options = { capture: true, signal: controller.signal };

    wrapper.addEventListener('click', onClick, options);
    wrapper.addEventListener(
      'mousedown',
      (event) => {
        onMouseDown(event);
        wrapper.ownerDocument.addEventListener('mouseup', onMouseUp, {
          ...options,
          once: true,
        });
      },
      options,
    );

    return () => controller.abort();
  },
);

export interface TooltipSignature {
  Element: PopoverSignature['Element'];
  Args: {
    /** Where the tooltip is placed relative to the trigger */
    align?: PopoverAlignment;
    /**
     * Label text identifying the trigger. It names the trigger element through
     * `aria-labelledby` (use it for icon-only triggers).
     */
    label?: string;
    /** Description text for the trigger, linked through `aria-describedby` */
    description?: string;
    /**
     * **Experimental:** Keeps the tooltip within the viewport (or
     * `autoAlignBoundary`, if provided), as `Popover`'s `autoAlign` does.
     * Defaults to the `enable-v12-autoalign` feature flag.
     */
    autoAlign?: boolean;
    /**
     * **Experimental:** Specify a bounding element to be used for autoAlign
     * calculations. The viewport is used by default.
     */
    autoAlignBoundary?: PopoverSignature['Args']['autoAlignBoundary'];
    /** Close the tooltip when the trigger is activated (click, Enter, Space) */
    closeOnActivation?: boolean;
    /** Render the tooltip open on initial render */
    defaultOpen?: boolean;
    /** Render a drop shadow on the tooltip */
    dropShadow?: boolean;
    /** Delay in ms before the tooltip shows on hover */
    enterDelayMs?: number;
    /** Render with the high contrast theme */
    highContrast?: boolean;
    /** Delay in ms before the tooltip hides after the pointer leaves */
    leaveDelayMs?: number;
  };
  Blocks: {
    /**
     * The trigger element the tooltip is attached to. Put `trigger` on it to
     * name or describe it, as a trigger that comes, goes or changes needs;
     * without it, the tooltip does that to the first element in the block.
     */
    default: [trigger: ModifierLike<{ Element: Element }>];
    /** Custom tooltip content, used instead of @label/@description */
    content: [];
  };
}

export default class Tooltip extends Component<TooltipSignature> {
  @tracked open: boolean;
  #focusByMouse = false;

  constructor(owner: Owner, args: TooltipSignature['Args']) {
    super(owner, args);
    this.open = args.defaultOpen ?? false;
  }

  get id() {
    return `${guidFor(this)}-tooltip`;
  }

  get align() {
    return this.args.align ?? 'top';
  }

  get dropShadow() {
    return this.args.dropShadow ?? false;
  }

  get highContrast() {
    return this.args.highContrast ?? true;
  }

  get triggerAttribute() {
    return this.args.label ? 'aria-labelledby' : 'aria-describedby';
  }

  // The elements the yielded modifier is on.
  #triggers = new Set<Element>();
  #wrapper?: HTMLElement;
  #fallback?: Element;
  #undoFallback?: () => void;

  trigger = modifier((element: Element) => {
    this.#triggers.add(element);
    // A trigger that renders after the first element takes over from it.
    this.#undoFallback?.();
    const undo = describe(element, this.triggerAttribute, this.id);

    return () => {
      this.#triggers.delete(element);
      undo();
      // Once the last one goes, the first element is the trigger again.
      afterRender(this, () =>
        this.#describeFallback(this.triggerAttribute, this.id),
      );
    };
  });

  // Without the yielded modifier, the wrapper's first element is the
  // trigger. The modifiers inside it ran first.
  describeFirstElement = modifier(
    (
      wrapper: HTMLElement,
      [attribute, id]: ['aria-labelledby' | 'aria-describedby', string],
    ) => {
      this.#wrapper = wrapper;
      this.#describeFallback(attribute, id);

      return () => this.#undoFallback?.();
    },
  );

  #describeFallback(
    attribute: 'aria-labelledby' | 'aria-describedby',
    id: string,
  ) {
    const first = this.#wrapper?.firstElementChild;

    if (this.#triggers.size > 0 || this.#undoFallback || !first) {
      return;
    }

    const undo = describe(first, attribute, id);

    this.#fallback = first;

    this.#undoFallback = () => {
      this.#undoFallback = this.#fallback = undefined;
      undo();
    };
  }

  #isTrigger(node: EventTarget | null) {
    return (
      node instanceof Node &&
      [...this.#triggers, this.#fallback].some((el) => el?.contains(node))
    );
  }

  setOpen = task(
    { restartable: true },
    async (open: boolean, delayMs: number) => {
      await timeout(delayMs);
      this.open = open;
    },
  );

  onMouseEnter = () => {
    void this.setOpen.perform(true, this.args.enterDelayMs ?? 100);
  };

  onMouseLeave = () => {
    void this.setOpen.perform(false, this.args.leaveDelayMs ?? 300);
  };

  onMouseDown = (event: MouseEvent) => {
    this.#focusByMouse = this.#isTrigger(event.target);
  };

  onMouseUp = () => {
    this.#focusByMouse = false;
  };

  onFocusIn = () => {
    // A press can focus the trigger before the hover delay has elapsed.
    // Leave the pending hover task alone in that case.
    if (this.#focusByMouse) {
      return;
    }

    void this.setOpen.cancelAll();
    // Deferred via the runloop: a focusin/focusout can fire synchronously as
    // a side effect of a DOM mutation (e.g. a focused trigger becoming
    // `disabled`, which browsers blur automatically), which can happen while
    // Glimmer is still mid-render. Setting a tracked property directly in
    // that window trips the "already used in this computation" assertion.
    scheduleTask(this, 'actions', () => {
      this.open = true;
    });
  };

  onFocusOut = () => {
    this.#focusByMouse = false;
    void this.setOpen.cancelAll();
    scheduleTask(this, 'actions', () => {
      this.open = false;
    });
  };

  close = () => {
    void this.setOpen.cancelAll();
    this.open = false;
  };

  // As in Carbon React, an Escape pressed anywhere closes it while it's open.
  // One pressed in it stops there (see `onKeyDown`), so it never gets here.
  closeOnEscape = modifier((_element: HTMLElement, [open]: [boolean]) => {
    if (!open) {
      return;
    }

    const close = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        this.close();
      }
    };

    document.addEventListener('keydown', close);

    return () => document.removeEventListener('keydown', close);
  });

  // An Escape in it closes only the tooltip, as in Carbon React: a Modal or
  // menu around it stays open until the next one.
  onKeyDown = (event: KeyboardEvent) => {
    if (this.open && event.key === 'Escape') {
      event.stopPropagation();
      this.close();
    }

    if (this.args.closeOnActivation && isActivationKey(event)) {
      void this.setOpen.cancelAll();
      this.open = false;
    }
  };

  // Only a click on the trigger, as React handles it on the trigger.
  onClick = (event: MouseEvent) => {
    if (this.args.closeOnActivation && this.#isTrigger(event.target)) {
      void this.setOpen.cancelAll();
      this.open = false;
    }
  };

  <template>
    <Popover
      class="cds--tooltip"
      @align={{this.align}}
      @autoAlign={{@autoAlign}}
      @autoAlignBoundary={{@autoAlignBoundary}}
      @dropShadow={{this.dropShadow}}
      @highContrast={{this.highContrast}}
      @open={{this.open}}
      ...attributes
      {{on "mouseenter" this.onMouseEnter}}
      {{on "mouseleave" this.onMouseLeave}}
      {{on "focusin" this.onFocusIn}}
      {{on "focusout" this.onFocusOut}}
      {{on "keydown" this.onKeyDown}}
      {{this.closeOnEscape this.open}}
      as |PopoverContent reference|
    >
      <div
        class="cds--tooltip-trigger__wrapper"
        {{reference}}
        {{this.describeFirstElement this.triggerAttribute this.id}}
        {{onTriggerEvents this.onClick this.onMouseDown this.onMouseUp}}
      >
        {{~yield this.trigger~}}
      </div>
      <PopoverContent
        class="cds--tooltip-content"
        id={{this.id}}
        role="tooltip"
        aria-hidden={{if this.open "false" "true"}}
      >
        {{~#if (has-block "content")~}}
          {{yield to="content"}}
        {{~else if @label~}}
          {{@label}}
        {{~else~}}
          {{@description}}
        {{~/if~}}
      </PopoverContent>
    </Popover>
  </template>
}
