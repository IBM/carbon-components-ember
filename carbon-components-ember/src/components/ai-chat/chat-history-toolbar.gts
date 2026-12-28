/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import Search from '../search.gts';
import Button from '../button.gts';
import AddComment from '../icons/add-comment.ts';
import autofocus from '../../modifiers/autofocus.ts';
import { ArgState } from '../../utils/arg-state.ts';
import { textDefaults } from '../../utils/translator.ts';
import './chat-history.scss';

/**
 * Upstream accepts a `searchAttributes` object keyed by literal DOM
 * attribute names (`'label-text'`, `'close-button-label-text'`, ...) meant
 * to be spread onto its internal `cds-search`. This port uses camelCase
 * keys instead, matching this addon's `Search` component's own Ember args.
 */
export type SearchAttributes = {
  labelText?: string;
  placeholder?: string;
  disabled?: boolean;
  value?: string;
  closeButtonLabelText?: string;
};

export interface ChatHistoryToolbarSignature {
  Element: HTMLDivElement;
  Args: {
    /** `true` to focus the search field once it renders. */
    autofocus?: boolean;
    /**
     * The label of the button that starts a chat.
     * @default 'New chat'
     */
    newChatLabel?: string;
    /** `true` to remove the search field from the toolbar. */
    searchOff?: boolean;
    /** Sets the search field's `labelText`, `placeholder`, `value`, `disabled` and `closeButtonLabelText`. */
    searchAttributes?: SearchAttributes;
    /** Called when the new chat button is clicked. */
    onNewChat?: () => void;
    /** Called with the field's value on every input. */
    onSearch?: (value: string) => void;
    /** Called once the search field is cleared, with its clear button or Escape. */
    onSearchClear?: () => void;
  };
  Blocks: {
    /** Upstream slot `actions-start`. */
    actionsStart: [];
    /** Upstream slot `actions-end`. */
    actionsEnd: [];
  };
}

/**
 * Toolbar for a `ChatHistoryShell`: an optional search field, plus a "new
 * chat" icon button.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-history-toolbar`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-history).
 * Doesn't reproduce upstream's deprecated top-level `close-button-label-text`
 * property - only `@searchAttributes.closeButtonLabelText`, matching
 * upstream's own documented preference for the newer prop.
 */
export default class ChatHistoryToolbar extends Component<ChatHistoryToolbarSignature> {
  defaultText = textDefaults(this, 'ai-chat.chat-history-toolbar', {
    'close-button-label-text': 'Clear search',
    'new-chat-label': 'New chat',
    placeholder: 'Search',
  });

  // As upstream's search, which keeps what is typed until `value` changes.
  searchValue = new ArgState(() => this.args.searchAttributes?.value);

  get searchPlaceholder() {
    return (
      this.args.searchAttributes?.placeholder ?? this.defaultText('placeholder')
    );
  }

  search = (event: Event) => {
    const { value } = event.target as HTMLInputElement;

    this.searchValue.value = value;
    this.args.onSearch?.(value);
  };

  handleNewChat = () => this.args.onNewChat?.();

  <template>
    <div class="cds-aichat-history-toolbar" ...attributes>
      {{yield to="actionsStart"}}
      {{#unless @searchOff}}
        <Search
          @className="cds-aichat-history-toolbar__search"
          @labelText={{@searchAttributes.labelText}}
          @disabled={{@searchAttributes.disabled}}
          @value={{this.searchValue.value}}
          @closeButtonLabelText={{or
            @searchAttributes.closeButtonLabelText
            (this.defaultText "close-button-label-text")
          }}
          @onClear={{@onSearchClear}}
          placeholder={{this.searchPlaceholder}}
          {{on "input" this.search}}
          {{autofocus @autofocus}}
        />
      {{/unless}}
      {{yield to="actionsEnd"}}
      <Button
        @hasIconOnly={{true}}
        @iconDescription={{or
          @newChatLabel
          (this.defaultText "new-chat-label")
        }}
        @tooltipAlignment="end"
        @size="md"
        class="cds-aichat-history-toolbar__new-chat"
        {{on "click" this.handleNewChat}}
      >
        <AddComment @size="16" />
      </Button>
    </div>
  </template>
}
