/**
 * Copyright IBM Corp. 2023, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import { flip, hide, size } from '@floating-ui/dom';
import Button from './button.gts';
import IconButton from './icon-button.gts';
import Menu from './menu.gts';
import ChevronDown from './icons/chevron-down.ts';
import captureElement from '../modifiers/capture-element.ts';
import { clippingBoundary, float } from '../utils/floating.ts';
import { translator } from '../utils/translator.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';

import type { Middleware } from '@floating-ui/dom';
import type { IconButtonSignature } from './icon-button.gts';
import type { MenuSignature } from './menu.gts';
import type { MenuButtonSignature } from './menu-button.gts';

export type ComboButtonTranslationId = 'carbon.combo-button.additional-actions';

const defaultTranslations: Record<ComboButtonTranslationId, string> = {
  'carbon.combo-button.additional-actions': 'Additional actions',
};

export interface ComboButtonSignature {
  Element: HTMLDivElement;
  Args: {
    /** The primary action's text. */
    label: string;
    /** Disables the primary action and the menu trigger. */
    disabled?: boolean;
    /** Called when the primary action is clicked. */
    onClick?: (event: MouseEvent) => void;
    /**
     * The size of the buttons and the menu.
     * @default 'lg'
     */
    size?: MenuSignature['Args']['size'];
    /**
     * Where the menu opens against the button.
     * @default 'bottom'
     */
    menuAlignment?: MenuButtonSignature['Args']['menuAlignment'];
    /** Where the menu trigger's tooltip goes. */
    tooltipAlignment?: IconButtonSignature['Args']['align'];
    /**
     * The menu trigger's label, which also names the menu. Gets Carbon
     * React's message id; `undefined` falls back to the app's translation
     * (`carbon.i18n`), else `Additional actions`.
     */
    translateWithId?: (id: ComboButtonTranslationId) => string | undefined;
  };
  Blocks: {
    /** The additional actions, as Menu yields them. */
    default: MenuSignature['Blocks']['default'];
  };
}

/**
 * A primary action with a menu of additional actions, as Carbon React's
 * ComboButton.
 */
export default class ComboButton extends Component<ComboButtonSignature> {
  featureFlags = new ScopedFeatureFlags(this);

  @tracked open = false;

  id = guidFor(this);
  container?: HTMLElement;

  get size() {
    return this.args.size ?? 'lg';
  }

  get alignment() {
    return this.args.menuAlignment ?? 'bottom';
  }

  t = translator(
    this,
    'combo-button',
    () => this.args.translateWithId,
    defaultTranslations,
  );

  get triggerLabel() {
    return this.t('carbon.combo-button.additional-actions');
  }

  captureContainer = (element: HTMLElement) => {
    this.container = element;
  };

  onPrimaryClick = (event: MouseEvent) => {
    this.args.onClick?.(event);
  };

  toggle = () => {
    this.open = !this.open;
  };

  close = () => {
    this.open = false;
  };

  // As Carbon React's useAttachedMenu: pressing the trigger focuses it, so
  // the menu hands focus back to it when it closes.
  onTriggerMousedown = (event: MouseEvent) => {
    event.preventDefault();

    if (!this.open && event.button === 0) {
      (event.currentTarget as HTMLElement).focus();
    }
  };

  // Carbon React positions the menu against the whole ComboButton, as wide
  // as it when the menu opens straight above or below.
  position = modifier((menu: HTMLElement) => {
    const container = this.container;

    if (!container) {
      return;
    }

    const alignment = this.alignment;
    const middleware: Middleware[] = [];

    if (!this.featureFlags.enabled('enable-v12-dynamic-floating-styles')) {
      middleware.push(
        flip({ crossAxis: false }),
        hide(() => ({ boundary: clippingBoundary(container) })),
      );
    }

    if (alignment === 'bottom' || alignment === 'top') {
      middleware.push(
        size({
          apply({ rects, elements }) {
            elements.floating.style.width = `${rects.reference.width}px`;
          },
        }),
      );
    }

    // Carbon's `cds--combo-button__top*` classes move the menu up for legacy
    // positioning; React's inline Floating UI transform replaces theirs.
    menu.style.transform = 'none';
    const teardown = float(container, menu, {
      placement: alignment,
      middleware,
    });

    return () => {
      teardown();
      menu.style.removeProperty('width');
      menu.style.removeProperty('transform');
    };
  });

  <template>
    {{~this.featureFlags.marker~}}
    <div
      class="cds--combo-button__container cds--combo-button__container--{{this.size}}
        {{if this.open 'cds--combo-button__container--open'}}"
      ...attributes
      aria-owns={{if this.open this.id}}
      {{captureElement this.captureContainer}}
    ><div class="cds--combo-button__primary-action"><Button
          title={{@label}}
          @size={{this.size}}
          @disabled={{@disabled}}
          {{on "click" this.onPrimaryClick}}
        >{{@label}}</Button></div><IconButton
        class="cds--combo-button__trigger"
        @label={{this.triggerLabel}}
        @size={{this.size}}
        @disabled={{@disabled}}
        @align={{@tooltipAlignment}}
        aria-haspopup="true"
        aria-expanded={{if this.open "true" "false"}}
        aria-controls={{if this.open this.id}}
        {{on "click" this.toggle}}
        {{! As in Carbon React: pressing the trigger focuses it, and nothing else. }}
        {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding }}
        {{on "mousedown" this.onTriggerMousedown}}
      ><ChevronDown /></IconButton><Menu
        id={{this.id}}
        class="cds--combo-button__{{this.alignment}}"
        @menuAlignment={{this.alignment}}
        @legacyAutoalign={{false}}
        @label={{this.triggerLabel}}
        @size={{this.size}}
        @open={{this.open}}
        @onClose={{this.close}}
        {{this.position}}
        as |MenuItem MenuItemSelectable MenuItemRadioGroup|
      >
        {{~yield MenuItem MenuItemSelectable MenuItemRadioGroup~}}
      </Menu></div>
  </template>
}
