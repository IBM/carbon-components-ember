/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { registerDestructor } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
import { task, timeout } from 'ember-concurrency';
import Popover from './popover.gts';
import { isActivationKey, stopKey } from '../utils/keyboard.ts';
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
 * Calls `onClick` on a click in the wrapper before the trigger's own
 * handlers, as Carbon React puts the tooltip's click handler on the trigger
 * itself: a trigger that stops the click, as DismissibleTag's button does,
 * still closes the tooltip.
 */
const onClickFirst = modifier(
  (wrapper: HTMLElement, [onClick]: [(event: MouseEvent) => void]) => {
    wrapper.addEventListener('click', onClick, { capture: true });

    return () =>
      wrapper.removeEventListener('click', onClick, { capture: true });
  },
);

export interface TooltipSignature {
  Element: PopoverSignature['Element'];
  Args: {
    /**
     * Where the tooltip is placed relative to the trigger
     * @default 'top'
     */
    align?: PopoverAlignment;
    /**
     * Label text identifying the trigger. It names the trigger element through
     * `aria-labelledby` (use it for icon-only triggers).
     */
    label?: string;
    /** Description text for the trigger, linked through `aria-describedby` */
    description?: string;
    /**
     * **Experimental:** Offsets the tooltip along its alignment axis, as
     * `Popover`'s `alignmentAxisOffset` does.
     */
    alignmentAxisOffset?: PopoverSignature['Args']['alignmentAxisOffset'];
    /**
     * The element type to render the outermost node as.
     * @default 'span'
     */
    as?: PopoverSignature['Args']['as'];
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
    /** Specify the background token to use, as `Popover`'s does. */
    backgroundToken?: PopoverSignature['Args']['backgroundToken'];
    /** Render a border on the tooltip. */
    border?: PopoverSignature['Args']['border'];
    /** Render a caret, as `Popover`'s `caret` does. */
    caret?: PopoverSignature['Args']['caret'];
    /**
     * Close the tooltip when the trigger is activated (click, Enter, Space)
     * @default false
     */
    closeOnActivation?: boolean;
    /**
     * Render the tooltip open on initial render
     * @default false
     */
    defaultOpen?: boolean;
    /**
     * Render a drop shadow on the tooltip
     * @default false
     */
    dropShadow?: boolean;
    /**
     * Delay in ms before the tooltip shows on hover
     * @default 100
     */
    enterDelayMs?: number;
    /**
     * Render with the high contrast theme
     * @default true
     */
    highContrast?: boolean;
    /** Render the tab tip variant, as `Popover`'s `isTabTip` does. */
    isTabTip?: PopoverSignature['Args']['isTabTip'];
    /**
     * Delay in ms before the tooltip hides after the pointer leaves
     * @default 300
     */
    leaveDelayMs?: number;
    /**
     * Called when focus leaves the tooltip, or on a click outside it while
     * it's open, as `Popover`'s `onRequestClose` is. The tooltip closes
     * itself either way.
     */
    onRequestClose?: PopoverSignature['Args']['onRequestClose'];
  };
  Blocks: {
    /**
     * The trigger element the tooltip is attached to. Put `trigger` on it to
     * name or describe it, as a trigger that comes, goes or changes needs;
     * without it, the tooltip does that to the first element in the block.
     */
    default: [trigger: ModifierLike<{ Element: Element }>];
    /** Custom tooltip content, used instead of `@label` or `@description`. */
    content: [];
  };
}

export default class Tooltip extends Component<TooltipSignature> {
  @tracked open: boolean;

  constructor(owner: Owner, args: TooltipSignature['Args']) {
    super(owner, args);
    this.open = args.defaultOpen ?? false;
    // A press can outlive the tooltip, as when it's released outside the window.
    // There's no document in SSR.
    registerDestructor(this, () =>
      globalThis.document?.removeEventListener('mouseup', this.#endPress, {
        capture: true,
      }),
    );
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
    this.#leftWhilePressed = false;
    void this.setOpen.perform(true, this.args.enterDelayMs ?? 100);
  };

  // As in Carbon React, a drag that takes the pointer off the trigger, as a
  // Slider's handle does, leaves it open until the press ends.
  #leftWhilePressed = false;

  onMouseLeave = (event: MouseEvent) => {
    if (event.buttons === 1) {
      this.#leftWhilePressed = true;
      this.#awaitEndOfPress();

      return;
    }

    void this.setOpen.perform(false, this.args.leaveDelayMs ?? 300);
  };

  // Focus from a mouse press on the trigger doesn't open it, as in Carbon
  // React: a hover opens it after `@enterDelayMs`.
  #focusByMouse = false;

  onMouseDown = (event: MouseEvent) => {
    if (!this.#isTrigger(event.target)) {
      return;
    }

    this.#focusByMouse = true;
    // Unlike React, also once the press ends: a press that doesn't focus the
    // trigger (Safari's) would otherwise keep the next keyboard focus out.
    this.#awaitEndOfPress();
  };

  #awaitEndOfPress() {
    document.addEventListener('mouseup', this.#endPress, {
      capture: true,
      once: true,
    });
  }

  #endPress = () => {
    this.#focusByMouse = false;

    if (this.#leftWhilePressed) {
      this.#leftWhilePressed = false;
      void this.setOpen.perform(false, this.args.leaveDelayMs ?? 300);
    }
  };

  onFocusIn = () => {
    if (this.#focusByMouse) {
      return;
    }

    void this.setOpen.cancelAll();
    // A focus event can fire mid-render, as when the focused trigger is
    // removed and the browser blurs it, so this waits for the render to end.
    afterRender(this, () => {
      this.open = true;
    });
  };

  onFocusOut = () => {
    this.#focusByMouse = false;
    void this.setOpen.cancelAll();
    afterRender(this, () => {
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
      stopKey(event);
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
      @alignmentAxisOffset={{@alignmentAxisOffset}}
      @as={{@as}}
      @autoAlign={{@autoAlign}}
      @autoAlignBoundary={{@autoAlignBoundary}}
      @backgroundToken={{@backgroundToken}}
      @border={{@border}}
      @caret={{@caret}}
      @dropShadow={{this.dropShadow}}
      @highContrast={{this.highContrast}}
      @isTabTip={{@isTabTip}}
      @onRequestClose={{@onRequestClose}}
      @open={{this.open}}
      ...attributes
      {{on "mouseenter" this.onMouseEnter}}
      {{on "mouseleave" this.onMouseLeave}}
      {{! In the capture phase, before a trigger that focuses itself on mousedown, as ComboButton's does }}
      {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- the focus a press gives comes before mouseup }}
      {{on "mousedown" this.onMouseDown capture=true}}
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
        {{onClickFirst this.onClick}}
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
