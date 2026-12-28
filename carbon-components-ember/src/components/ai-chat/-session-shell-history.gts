/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import ChatHistory from './chat-history.gts';
import ChatHistoryContent from './chat-history-content.gts';
import ChatHistoryDeletePanel from './chat-history-delete-panel.gts';
import ChatHistoryHeader from './chat-history-header.gts';
import ChatHistoryPanel from './chat-history-panel.gts';
import ChatHistorySearchItem from './chat-history-search-item.gts';
import ChatHistoryToolbar from './chat-history-toolbar.gts';
import Edit from '../icons/edit.ts';
import TrashCan from '../icons/trash-can.ts';
import captureElement from '../../modifiers/capture-element.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { ChatHistoryItemAction } from './chat-history-panel-item.gts';
import type SessionShell from './session-shell.gts';

export interface SessionShellHistorySignature {
  Args: {
    shell: SessionShell;
  };
}

/**
 * `SessionShell`'s history. Which chat is being renamed or deleted lives here,
 * so that closing the history ends it.
 */
export default class SessionShellHistory extends Component<SessionShellHistorySignature> {
  @tracked renamingId: string | null = null;
  @tracked deletingId: string | null = null;
  @tracked query = '';

  defaultText = textDefaults(this, 'ai-chat.session-shell', {
    delete: 'Delete',
    'no-chats': 'No available chats',
    rename: 'Rename',
  });

  #element?: HTMLElement;

  setElement = (element: HTMLElement): void => {
    this.#element = element;
  };

  #find(selector: string) {
    return this.#element?.querySelector<HTMLElement>(selector);
  }

  #row(id: string | null | undefined) {
    return [
      ...(this.#element?.querySelectorAll<HTMLElement>('[data-chat-id]') ?? []),
    ].find((row) => row.dataset['chatId'] === id);
  }

  // Cached, so every item gets the same array.
  @cached
  get actions(): ChatHistoryItemAction[] {
    return [
      { text: this.defaultText('rename'), icon: Edit },
      {
        text: this.defaultText('delete'),
        icon: TrashCan,
        delete: true,
        divider: true,
      },
    ];
  }

  search = (query: string) => {
    this.query = query.trim().toLowerCase();
  };

  clearSearch = () => {
    this.query = '';
  };

  // The ones whose name has what's searched for.
  get items() {
    const items = this.args.shell.args.historyItems ?? [];

    return this.query
      ? items.filter(({ name }) => name.toLowerCase().includes(this.query))
      : items;
  }

  get resultsCount() {
    return this.query ? this.items.length : undefined;
  }

  select = ({ itemId }: { itemId?: string }) => {
    if (itemId) {
      this.args.shell.selectChat(itemId);
    }
  };

  handleMenuAction = ({
    action,
    itemId,
  }: {
    action?: string;
    itemId?: string;
  }) => {
    if (!itemId) {
      return;
    }

    if (action === this.defaultText('rename')) {
      this.renamingId = itemId;
    } else if (action === this.defaultText('delete')) {
      this.deletingId = itemId;
    }
  };

  saveRename = (itemId: string, newName: string) => {
    this.renamingId = null;
    this.args.shell.args.onHistoryItemRename?.(itemId, newName);
  };

  cancelRename = () => {
    this.renamingId = null;
  };

  // The next chat gets the focus, else the one before it, else New chat.
  confirmDelete = ({ itemId }: { itemId?: string }) => {
    const { items } = this;
    const index = items.findIndex((item) => item.id === itemId);
    const neighbor = items[index + 1] ?? items[index - 1];

    this.args.shell.keepFocus(
      () => {
        this.deletingId = null;

        if (itemId) {
          this.args.shell.args.onHistoryItemDelete?.(itemId);
        }
      },
      () =>
        this.#row(neighbor?.id)?.querySelector<HTMLElement>(
          '.cds--side-nav__link',
        ) ?? this.#find('.cds-aichat-history-toolbar__new-chat'),
    );
  };

  // Back to the menu button that asked.
  cancelDelete = () => {
    const id = this.deletingId;

    this.args.shell.keepFocus(
      () => {
        this.deletingId = null;
      },
      () => {
        const row = this.#row(id);

        // The menu button is hidden until the focus is in its row.
        row?.querySelector<HTMLElement>('.cds--side-nav__link')?.focus();

        return row?.querySelector<HTMLElement>('button[aria-haspopup]');
      },
    );
  };

  <template>
    {{! Only SessionShell renders this, and passes it no attributes. }}
    {{! eslint-disable-next-line ember/template-require-splattributes }}
    <ChatHistory {{captureElement this.setElement}}>
      <:header>
        <ChatHistoryHeader
          @showCloseAction={{true}}
          @onClose={{@shell.closeHistory}}
        />
      </:header>
      <:toolbar>
        <ChatHistoryToolbar
          @onNewChat={{@shell.newChat}}
          @onSearch={{this.search}}
          @onSearchClear={{this.clearSearch}}
        />
      </:toolbar>
      <:content>
        <ChatHistoryContent @resultsCount={{this.resultsCount}}>
          <ChatHistoryPanel as |Items|>
            <Items as |Item|>
              {{#each this.items key="id" as |item|}}
                <Item
                  @id={{item.id}}
                  data-chat-id={{item.id}}
                  @name={{item.name}}
                  @selected={{eq item.id @shell.args.selectedHistoryItemId}}
                  @rename={{eq item.id this.renamingId}}
                  @actions={{this.actions}}
                  @onSelect={{this.select}}
                  @onMenuAction={{this.handleMenuAction}}
                  @onRenameSave={{fn this.saveRename item.id}}
                  @onRenameCancel={{this.cancelRename}}
                />
              {{else if this.query}}
                <ChatHistorySearchItem @disabled={{true}}>
                  {{~this.defaultText "no-chats"~}}
                </ChatHistorySearchItem>
              {{/each}}
            </Items>
          </ChatHistoryPanel>
        </ChatHistoryContent>
        {{! Beside ChatHistoryContent, not in it, to cover ChatHistory. }}
        {{#if this.deletingId}}
          <ChatHistoryDeletePanel
            @itemId={{this.deletingId}}
            @onCancel={{this.cancelDelete}}
            @onConfirm={{this.confirmDelete}}
          />
        {{/if}}
      </:content>
    </ChatHistory>
  </template>
}
