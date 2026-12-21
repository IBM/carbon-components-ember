/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { createOverflowHandler } from '@carbon/utilities';
import { modifier } from 'ember-modifier';
import MenuButton from '../menu-button.gts';
import TearsheetHeaderActionItem from './tearsheet-header-action-item.gts';
import setAttributes from '../../modifiers/set-attributes.ts';
import { afterRender } from '../../utils/after-render.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';
import type { ElementAttributes } from '../../modifiers/set-attributes.ts';
import type { MenuButtonSignature } from '../menu-button.gts';
import type Tearsheet from '../tearsheet.gts';

export interface TearsheetHeaderActionsSignature {
  Element: HTMLDivElement;
  Args: {
    /** The Tearsheet it's in: `TearsheetHeaderContent` yields this part bound to it. */
    tearsheet: Tearsheet;
    /**
     * The menu button that the actions which don't fit move into: its
     * `label` (defaults to `Actions`), `kind`, `size` and other arguments,
     * and `attributes` for its element, such as a `class` or an `id`.
     */
    menuButtonProps?: Partial<MenuButtonSignature['Args']> & {
      attributes?: ElementAttributes;
    };
  };
  Blocks: {
    /** The actions, each a `TearsheetHeaderActionItem`. */
    default: [
      HeaderActionItem: WithBoundArgs<
        typeof TearsheetHeaderActionItem,
        'actions'
      >,
    ];
  };
}

/**
 * The actions in a Tearsheet's header, as buttons, with the ones that don't
 * fit moved into a menu.
 */
export default class TearsheetHeaderActions extends Component<TearsheetHeaderActionsSignature> {
  defaultText = textDefaults(this, 'tearsheet-header-actions', {
    'menu-button-label': 'Actions',
  });

  @tracked items: TearsheetHeaderActionItem[] = [];
  @tracked hidden: HTMLElement[] = [];

  // In the order the handler hides them, which is the order they're in.
  get hiddenItems() {
    return this.hidden
      .map((element) => this.items.find((item) => item.element === element))
      .filter((item) => item !== undefined);
  }

  get menuButtonVisible() {
    return this.hiddenItems.length > 0;
  }

  get menuButtonSize() {
    if (this.args.tearsheet.isV12) {
      return 'md';
    }

    return this.args.tearsheet.fullyCollapsed ? 'xs' : 'sm';
  }

  get menuButtonLabel() {
    return (
      this.args.menuButtonProps?.label || this.defaultText('menu-button-label')
    );
  }

  register(item: TearsheetHeaderActionItem) {
    this.items = [...this.items, item];
  }

  unregister(item: TearsheetHeaderActionItem) {
    this.items = this.items.filter((other) => other !== item);
  }

  // Moves the actions that don't fit into the menu, measuring them again as
  // they come and go.
  manageOverflow = modifier(
    (container: HTMLElement, [items]: [items: TearsheetHeaderActionItem[]]) => {
      void items;

      // A new handler reports only the actions it hides, in a frame, so
      // forget the ones the last one hid first.
      const cancel = afterRender(this, () => {
        if (this.hidden.length > 0) {
          this.hidden = [];
        }
      });
      const handler = createOverflowHandler({
        container,
        gap: 8,
        onChange: (_visible, hidden) => {
          this.hidden = hidden;
        },
      });

      return () => {
        cancel();
        handler.disconnect();
      };
    },
  );

  // The title's grid column makes room for the menu button while it shows.
  sizeTitleGrid = modifier((element: HTMLElement, [visible]: [boolean]) => {
    const root = this.args.tearsheet.rootElement;

    if (!visible || !root) {
      return;
    }

    root.style.setProperty(
      '--tearsheet-header-title-grid-width',
      `${element.offsetWidth}px`,
    );

    // `initial` gives Carbon's default, not an outer tearsheet's width.
    return () =>
      root.style.setProperty('--tearsheet-header-title-grid-width', 'initial');
  });

  <template>
    <div
      class="cds--tearsheet__content__header-actions"
      ...attributes
      {{this.manageOverflow this.items}}
    >
      {{~yield (component TearsheetHeaderActionItem actions=this)~}}
      <span
        data-offset="true"
        data-hidden="true"
        class="cds--tearsheet__header-actions-menuButton
          {{unless
            this.menuButtonVisible
            'cds--tearsheet__header-actions-menuButton--hidden'
          }}"
        {{this.sizeTitleGrid this.menuButtonVisible}}
      >
        <MenuButton
          class={{@menuButtonProps.attributes.class}}
          @label={{this.menuButtonLabel}}
          @kind={{@menuButtonProps.kind}}
          @size={{or @menuButtonProps.size this.menuButtonSize}}
          @disabled={{@menuButtonProps.disabled}}
          @menuAlignment={{@menuButtonProps.menuAlignment}}
          @menuBackgroundToken={{@menuButtonProps.menuBackgroundToken}}
          @menuBorder={{@menuButtonProps.menuBorder}}
          @menuTarget={{@menuButtonProps.menuTarget}}
          @tabIndex={{@menuButtonProps.tabIndex}}
          {{setAttributes @menuButtonProps.attributes}}
          as |MenuItem|
        >
          {{#each this.hiddenItems key="@identity" as |item|}}
            <MenuItem
              @label={{item.label}}
              @renderIcon={{item.args.renderIcon}}
              @onClick={{item.activate}}
            />
          {{/each}}
        </MenuButton>
      </span>
    </div>
  </template>
}
