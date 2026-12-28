import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import ToggletipButtonComponent from './toggletip/toggletip-button.gts';
import ToggletipContentComponent from './toggletip/toggletip-content.gts';
import captureElement from '../modifiers/capture-element.ts';
import closeOnOutsideClick from '../modifiers/close-on-outside-click.ts';
import Popover from './popover.gts';
import { afterBlur } from '../utils/after-blur.ts';
import { stopKey } from '../utils/keyboard.ts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type { PopoverAlignment, PopoverSignature } from './popover.gts';

export interface ToggletipSignature {
  Args: {
    /**
     * Specify how the toggletip should align with its trigger button.
     * @default 'bottom'
     */
    align?: PopoverAlignment;
    /**
     * **Experimental:** Offsets the toggletip along its alignment axis, as
     * `Popover`'s does, when it floats.
     */
    alignmentAxisOffset?: PopoverSignature['Args']['alignmentAxisOffset'];
    /**
     * **Experimental:** Keeps the toggletip within the viewport, as
     * `Popover`'s `autoAlign` does. Defaults to the `enable-v12-autoalign`
     * feature flag.
     */
    autoAlign?: boolean;
    /**
     * The element type to render the outermost node as.
     * @default 'span'
     */
    as?: PopoverSignature['Args']['as'];
    /**
     * **Experimental:** The element `autoAlign` keeps the toggletip within.
     * Defaults to the viewport.
     */
    autoAlignBoundary?: PopoverSignature['Args']['autoAlignBoundary'];
    /**
     * Specify if the toggletip should be open by default.
     * @default false
     */
    defaultOpen?: boolean;
    /**
     * Specify the background token to use.
     * @default 'layer'
     */
    backgroundToken?: PopoverSignature['Args']['backgroundToken'];
    /** Specify whether a border should be rendered on the toggletip. */
    border?: PopoverSignature['Args']['border'];
    /**
     * Specify whether a drop shadow should be rendered on the toggletip.
     * @default false
     */
    dropShadow?: PopoverSignature['Args']['dropShadow'];
    /**
     * Render the toggletip using the high-contrast variant.
     * @default true
     */
    highContrast?: PopoverSignature['Args']['highContrast'];
    /** Render the toggletip using the tab tip variant. */
    isTabTip?: PopoverSignature['Args']['isTabTip'];
    /**
     * Called when focus leaves the toggletip, as `Popover`'s
     * `onRequestClose` is. The toggletip closes itself when focus moves to an
     * element outside it.
     */
    onRequestClose?: PopoverSignature['Args']['onRequestClose'];
  };
  Element: PopoverSignature['Element'];
  Blocks: {
    default: [
      {
        Button: WithBoundArgs<
          typeof ToggletipButtonComponent,
          'open' | 'toggle' | 'id' | 'trigger'
        >;
        Content: WithBoundArgs<
          typeof ToggletipContentComponent,
          'id' | 'PopoverContent'
        >;
      },
    ];
  };
}

/**
 * Used as a container for the button and content of a toggletip. Coordinates
 * between interactions with the button and the visibility of the content.
 */
export default class Toggletip extends Component<ToggletipSignature> {
  guid = guidFor(this);
  @tracked open: boolean;

  constructor(owner: Owner, args: ToggletipSignature['Args']) {
    super(owner, args);
    this.open = args.defaultOpen ?? false;
  }
  element?: HTMLElement;

  get dropShadow() {
    return this.args.dropShadow ?? false;
  }

  get highContrast() {
    return this.args.highContrast ?? true;
  }

  get id() {
    return `toggletip-${this.guid}`;
  }

  toggle = () => {
    this.open = !this.open;
  };

  close = (focusButton = false) => {
    if (!this.open) {
      return;
    }

    this.open = false;

    if (focusButton) {
      this.element?.querySelector('button')?.focus();
    }
  };

  setElement = (element: HTMLElement) => {
    this.element = element;
  };

  onOutsideClick = () => {
    if (this.open) {
      this.open = false;
    }
  };

  #pressed = false;

  onMouseDown = () => {
    this.#pressed = true;
  };

  onKeyDown = (event: KeyboardEvent) => {
    this.#pressed = false;

    if (this.open && event.key === 'Escape') {
      stopKey(event);
      this.close(true);
    }
  };

  onFocusOut = (event: FocusEvent) => {
    const next = event.relatedTarget as Node | null;
    const pressed = this.#pressed;

    this.#pressed = false;

    // A press on its text focuses the closest focusable element around it,
    // such as a Modal, or nothing.
    if (
      this.open &&
      (next === null || (pressed && next.contains(this.element ?? null)))
    ) {
      return;
    }

    if (!this.element?.contains(next)) {
      afterBlur(this, event, () => {
        this.open = false;
      });
    }
  };

  <template>
    <Popover
      class="cds--toggletip {{if this.open 'cds--toggletip--open'}}"
      @align={{@align}}
      @alignmentAxisOffset={{@alignmentAxisOffset}}
      @as={{@as}}
      @autoAlign={{@autoAlign}}
      @autoAlignBoundary={{@autoAlignBoundary}}
      @backgroundToken={{@backgroundToken}}
      @border={{@border}}
      @caret={{true}}
      @dropShadow={{this.dropShadow}}
      @highContrast={{this.highContrast}}
      @isTabTip={{@isTabTip}}
      @onRequestClose={{@onRequestClose}}
      @open={{this.open}}
      {{captureElement this.setElement}}
      {{closeOnOutsideClick this.onOutsideClick capture=true onWindowBlur=true}}
      {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding -- focus moves with it }}
      {{on "mousedown" this.onMouseDown}}
      {{on "keydown" this.onKeyDown}}
      {{on "focusout" this.onFocusOut}}
      ...attributes
      as |PopoverContent trigger|
    >
      {{~yield
        (hash
          Button=(component
            ToggletipButtonComponent
            open=this.open
            toggle=this.toggle
            id=this.id
            trigger=trigger
          )
          Content=(component
            ToggletipContentComponent id=this.id PopoverContent=PopoverContent
          )
        )
      ~}}
    </Popover>
  </template>
}
