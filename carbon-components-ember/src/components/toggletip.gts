import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import ToggletipButtonComponent from './toggletip/toggletip-button.gts';
import ToggletipContentComponent from './toggletip/toggletip-content.gts';
import captureElement from '../modifiers/capture-element.ts';
import closeOnOutsideClick from '../modifiers/close-on-outside-click.ts';
import Popover from './popover.gts';

import type Owner from '@ember/owner';
import type { WithBoundArgs } from '@glint/template';
import type { PopoverAlignment, PopoverSignature } from './popover.gts';

export interface ToggletipSignature {
  Args: {
    /**
     * Specify how the toggletip should align with its trigger button.
     * Defaults to `bottom`.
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
     * **Experimental:** The element `autoAlign` keeps the toggletip within.
     * Defaults to the viewport.
     */
    autoAlignBoundary?: PopoverSignature['Args']['autoAlignBoundary'];
    /**
     * Specify if the toggletip should be open by default.
     */
    defaultOpen?: boolean;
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

  onKeyDown = (event: KeyboardEvent) => {
    if (this.open && event.key === 'Escape') {
      event.preventDefault();
      event.stopPropagation();
      this.close(true);
    }
  };

  onFocusOut = (event: FocusEvent) => {
    if (this.open && event.relatedTarget === null) {
      return;
    }

    if (!this.element?.contains(event.relatedTarget as Node | null)) {
      this.open = false;
    }
  };

  <template>
    <Popover
      class="cds--toggletip {{if this.open 'cds--toggletip--open'}}"
      @align={{@align}}
      @alignmentAxisOffset={{@alignmentAxisOffset}}
      @autoAlign={{@autoAlign}}
      @autoAlignBoundary={{@autoAlignBoundary}}
      @caret={{true}}
      @dropShadow={{false}}
      @highContrast={{true}}
      @open={{this.open}}
      {{captureElement this.setElement}}
      {{closeOnOutsideClick this.onOutsideClick capture=true onWindowBlur=true}}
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
