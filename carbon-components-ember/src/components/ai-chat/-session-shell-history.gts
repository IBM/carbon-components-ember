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
import ChatHistoryToolbar from './chat-history-toolbar.gts';
import Edit from '../icons/edit.ts';
import TrashCan from '../icons/trash-can.ts';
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

  defaultText = textDefaults(this, 'ai-chat.session-shell', {
    delete: 'Delete',
    rename: 'Rename',
  });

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

  select = ({ itemId }: { itemId?: string }) => {
    if (itemId) {
      this.args.shell.args.onHistoryItemSelect?.(itemId);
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

  confirmDelete = ({ itemId }: { itemId?: string }) => {
    this.deletingId = null;

    if (itemId) {
      this.args.shell.args.onHistoryItemDelete?.(itemId);
    }
  };

  cancelDelete = () => {
    this.deletingId = null;
  };

  <template>
    {{! Only SessionShell renders this, and passes it no attributes. }}
    {{! eslint-disable-next-line ember/template-require-splattributes }}
    <ChatHistory>
      <:header>
        <ChatHistoryHeader
          @showCloseAction={{true}}
          @onClose={{@shell.closeHistory}}
        />
      </:header>
      <:toolbar>
        <ChatHistoryToolbar @onNewChat={{@shell.newChat}} />
      </:toolbar>
      <:content>
        <ChatHistoryContent @resultsCount={{@shell.args.historyItems.length}}>
          <ChatHistoryPanel as |Items|>
            <Items as |Item|>
              {{#each @shell.args.historyItems key="id" as |item|}}
                <Item
                  @id={{item.id}}
                  @name={{item.name}}
                  @selected={{eq item.id @shell.args.selectedHistoryItemId}}
                  @rename={{eq item.id this.renamingId}}
                  @actions={{this.actions}}
                  @onSelect={{this.select}}
                  @onMenuAction={{this.handleMenuAction}}
                  @onRenameSave={{fn this.saveRename item.id}}
                  @onRenameCancel={{this.cancelRename}}
                />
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
