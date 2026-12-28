/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Button from './button.gts';

import type { ButtonSignature } from './button.gts';
import type { IconComponent } from './icon.gts';

export type ChatButtonKind =
  'primary' | 'secondary' | 'danger' | 'ghost' | 'tertiary';
export type ChatButtonSize = 'sm' | 'md' | 'lg';

const SIZES: ChatButtonSize[] = ['sm', 'md', 'lg'];

export interface ChatButtonSignature {
  Element: ButtonSignature['Element'];
  Args: {
    /** Disables the button. */
    disabled?: boolean;
    /**
     * Renders a quick action: a small ghost button, whatever `@kind` and
     * `@size` say.
     */
    isQuickAction?: boolean;
    /** Shows a quick action as the one picked. */
    isSelected?: boolean;
    /**
     * The button's style.
     * @default 'primary'
     */
    kind?: ChatButtonKind;
    /** An icon component, shown at 16px after the label. */
    renderIcon?: IconComponent;
    /**
     * The button's size.
     * @default 'lg'
     */
    size?: ChatButtonSize;
  };
  Blocks: {
    /** The button's label. */
    default: [];
  };
}

/**
 * A button for starting or steering a conversation with an AI assistant, as
 * Carbon React's `ChatButton`, which it exports as `preview__ChatButton`.
 * Clicks are a plain `{{on "click"}}`. AI Chat's own button is the
 * `ChatButton` from `carbon-components-ember/ai-chat`.
 */
export default class ChatButton extends Component<ChatButtonSignature> {
  get kind() {
    return this.args.isQuickAction ? 'ghost' : this.args.kind;
  }

  // As Carbon React's, `lg` for a size it doesn't take.
  get size() {
    const { isQuickAction, size } = this.args;

    if (isQuickAction) {
      return 'sm';
    }

    return size && !SIZES.includes(size) ? 'lg' : size;
  }

  <template>
    <Button
      @disabled={{@disabled}}
      @kind={{this.kind}}
      @renderIcon={{@renderIcon}}
      @size={{this.size}}
      class="cds--chat-btn
        {{if @renderIcon 'cds--chat-btn--with-icon'}}
        {{if @isQuickAction 'cds--chat-btn--quick-action'}}
        {{if @isSelected 'cds--chat-btn--quick-action--selected'}}"
      ...attributes
    >{{yield}}</Button>
  </template>
}
