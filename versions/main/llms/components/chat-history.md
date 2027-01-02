# Chat history

`ChatHistory` is the entry-point shell for the chat history feature: a
`header`/`toolbar`/`content` block, assembled from `ChatHistoryHeader`,
`ChatHistoryToolbar`, `ChatHistoryContent` and `ChatHistoryPanel` (in turn
yielding `ChatHistoryPanelItems`, `ChatHistoryPanelItem` and
`ChatHistoryPanelMenu`). Renaming an item swaps it for a
`ChatHistoryPanelItemInput`; deleting one shows a `ChatHistoryDeletePanel`
overlay. `ChatHistorySearchItem` renders search results and
`ChatHistoryLoading` the loading state. Each has its own stories under
**AI Chat/Chat history**.

```js
import { ChatHistory } from 'carbon-components-ember/ai-chat';
```

## Blocks

- `<:header>`: Typically a `ChatHistoryHeader`.
- `<:toolbar>`: Typically a `ChatHistoryToolbar`.
- `<:content>`: Typically a `ChatHistoryContent` wrapping a `ChatHistoryPanel` (or a `ChatHistoryLoading`).
- default block: Anything after the content.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ChatHistory,
  ChatHistoryContent,
  ChatHistoryDeletePanel,
  ChatHistoryHeader,
  ChatHistoryPanel,
  ChatHistorySearchItem,
  ChatHistoryToolbar,
} from 'carbon-components-ember/ai-chat';
import Delete from 'carbon-components-ember/components/icons/delete';
import PinFilled from 'carbon-components-ember/components/icons/pin-filled';
import Search from 'carbon-components-ember/components/icons/search';
import Time from 'carbon-components-ember/components/icons/time';

import type { ChatHistoryItemAction } from 'carbon-components-ember/components/ai-chat/chat-history-panel-item';

// Mirrors `@carbon/ai-chat-components`' `Components/Chat history` stories
// (chat-history/__stories__/chat-history.stories.js). Every sub-component
// also has its own `AI Chat/Chat history/<Name>` stories file next to it,
// carrying the docs-app page for that component.
type Chat = {
  id: string;
  name: string;
  lastUpdated: string;
  selected?: boolean;
  renameInvalid?: boolean;
  renameInvalidMessage?: string;
};

type Section = { section: string; chats: Chat[] };

const HISTORY_ITEM_ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Pin to top' },
  { text: 'Rename' },
  { text: 'Delete', delete: true, divider: true, icon: Delete },
];

const PINNED_HISTORY_ITEM_ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Unpin' },
  { text: 'Rename' },
  { text: 'Delete', delete: true, divider: true, icon: Delete },
];

const NAMES = [
  "Here's the onboarding doc that includes all the information to get started.",
  "Let's use this as the master invoice document.",
  'Noticed some discrepancies between these two files.',
];

const PINNED_HISTORY_ITEMS: Chat[] = [
  { id: 'pinned-0', name: NAMES[0]!, lastUpdated: 'Feb 10, 6:30 PM' },
  {
    id: 'pinned-1',
    name: NAMES[1]!,
    selected: true,
    lastUpdated: 'Feb 10, 5:45 PM',
  },
  { id: 'pinned-2', name: NAMES[2]!, lastUpdated: 'Feb 10, 4:20 PM' },
  {
    id: 'pinned-3',
    name: 'Do we need a PO number on every documentation here?',
    lastUpdated: 'Feb 10, 3:10 PM',
  },
];

const HISTORY_ITEMS: Section[] = [
  {
    section: 'Today',
    chats: [
      { id: 'today-0', name: NAMES[0]!, lastUpdated: 'Feb 10, 6:30 PM' },
      { id: 'today-1', name: NAMES[1]!, lastUpdated: 'Feb 10, 5:45 PM' },
      { id: 'today-2', name: NAMES[2]!, lastUpdated: 'Feb 10, 4:20 PM' },
      {
        id: 'today-3',
        name: 'Do we need a PO number on every documentation here?',
        lastUpdated: 'Feb 10, 3:10 PM',
      },
    ],
  },
  {
    section: 'Yesterday',
    chats: [
      { id: 'yesterday-0', name: NAMES[0]!, lastUpdated: 'Feb 9, 8:15 PM' },
      { id: 'yesterday-1', name: NAMES[1]!, lastUpdated: 'Feb 9, 6:30 PM' },
      { id: 'yesterday-2', name: NAMES[2]!, lastUpdated: 'Feb 9, 4:45 PM' },
      {
        id: 'yesterday-3',
        name: "Let's troubleshoot this.",
        lastUpdated: 'Feb 9, 2:20 PM',
      },
    ],
  },
  {
    section: 'Previous 7 days',
    chats: [
      { id: 'previous-0', name: NAMES[0]!, lastUpdated: 'Feb 5, 7:00 PM' },
      { id: 'previous-1', name: NAMES[1]!, lastUpdated: 'Feb 4, 4:30 PM' },
      { id: 'previous-2', name: NAMES[2]!, lastUpdated: 'Feb 4, 2:15 PM' },
      {
        id: 'previous-3',
        name: "Let's troubleshoot this.",
        lastUpdated: 'Feb 3, 11:45 AM',
      },
    ],
  },
];

const SEARCH_ATTRIBUTES = {
  labelText: 'Search',
  placeholder: 'Search',
  closeButtonLabelText: 'Clear search',
};

const updateChat = (chats: Chat[], id: string, change: Partial<Chat>) =>
  chats.map((chat) => (chat.id === id ? { ...chat, ...change } : chat));

const sectionFor = (timestamp: number) => {
  const today = new Date('Feb 10, 7:30 PM').setHours(0, 0, 0, 0);
  const yesterday = today - 24 * 60 * 60 * 1000;

  if (timestamp > today) {
    return 'Today';
  }

  if (timestamp > yesterday) {
    return 'Yesterday';
  }

  return 'Previous 7 days';
};

type StoryArgs = {
  headerTitle?: string;
  searchOff?: boolean;
  autofocus?: boolean;
  overflowMenuLabel?: string;
  showCloseAction?: boolean;
  showActions?: boolean;
  onSelect?: (itemId: string) => void;
};

type History = {
  pinnedItems: Chat[];
  regularItems: Section[];
  selectedId?: string;
  renamingId?: string;
  itemToDelete?: string;
  searchValue: string;
};

const searchResults = ({ pinnedItems, regularItems, searchValue }: History) =>
  [...pinnedItems, ...regularItems.flatMap((section) => section.chats)].filter(
    (chat) => chat.name.toLowerCase().includes(searchValue),
  );

const searchTotalCount = (history: History) =>
  history.searchValue ? searchResults(history).length : '';

const visibleSections = (sections: Section[]) =>
  sections.filter((section) => section.chats.length > 0);

function historyState(args: StoryArgs) {
  const state = trackedObject<History>({
    pinnedItems: PINNED_HISTORY_ITEMS,
    regularItems: HISTORY_ITEMS,
    selectedId: 'pinned-1',
    renamingId: undefined,
    itemToDelete: undefined,
    searchValue: '',
  });

  const mapChats = (change: (chats: Chat[]) => Chat[]) => {
    state.pinnedItems = change(state.pinnedItems);
    state.regularItems = state.regularItems.map((section) => ({
      ...section,
      chats: change(section.chats),
    }));
  };

  const search = (value: string) => {
    state.searchValue = value.toLowerCase();
  };

  const select = (detail: { itemId?: string }) => {
    state.selectedId = detail.itemId;

    if (detail.itemId) {
      args.onSelect?.(detail.itemId);
    }
  };

  const pin = (itemId: string) => {
    const chat = state.regularItems
      .flatMap((section) => section.chats)
      .find((c) => c.id === itemId);

    if (!chat) {
      return;
    }

    state.regularItems = state.regularItems.map((section) => ({
      ...section,
      chats: section.chats.filter((c) => c.id !== itemId),
    }));
    state.pinnedItems = [chat, ...state.pinnedItems];
  };

  const unpin = (itemId: string) => {
    const chat = state.pinnedItems.find((c) => c.id === itemId);

    if (!chat) {
      return;
    }

    state.pinnedItems = state.pinnedItems.filter((c) => c.id !== itemId);
    const timestamp = Date.parse(chat.lastUpdated);
    const target = sectionFor(timestamp);

    state.regularItems = state.regularItems.map((section) => {
      if (section.section !== target) {
        return section;
      }

      const index = section.chats.findIndex(
        (c) => timestamp >= Date.parse(c.lastUpdated),
      );
      const chats = [...section.chats];

      chats.splice(index === -1 ? chats.length : index, 0, chat);

      return { ...section, chats };
    });
  };

  const handleMenuAction = (detail: { action?: string; itemId?: string }) => {
    const { itemId } = detail;

    if (!itemId) {
      return;
    }

    switch (detail.action) {
      case 'Delete':
        state.itemToDelete = itemId;
        break;
      case 'Rename':
        state.renamingId = itemId;
        break;
      case 'Pin to top':
        pin(itemId);
        break;
      case 'Unpin':
        unpin(itemId);
        break;
    }
  };

  const renameChange = (itemId: string, value: string) => {
    const invalid = value.length > 75;

    mapChats((chats) =>
      updateChat(chats, itemId, {
        renameInvalid: invalid,
        renameInvalidMessage: invalid
          ? 'Title cannot exceed 75 characters.'
          : '',
      }),
    );
  };

  const renameSave = (itemId: string, name: string) => {
    mapChats((chats) => updateChat(chats, itemId, { name }));
    state.renamingId = undefined;
  };

  const renameCancel = () => {
    state.renamingId = undefined;
  };

  const cancelDelete = () => {
    state.itemToDelete = undefined;
  };

  const confirmDelete = () => {
    const id = state.itemToDelete;

    mapChats((chats) => chats.filter((chat) => chat.id !== id));
    state.itemToDelete = undefined;
  };

  return {
    state,
    search,
    select,
    handleMenuAction,
    renameChange,
    renameSave,
    renameCancel,
    cancelDelete,
    confirmDelete,
  };
}

const args: StoryArgs = {
  headerTitle: 'Chats',
  searchOff: false,
  autofocus: false,
  overflowMenuLabel: 'Options',
  showCloseAction: true,
  showActions: false,
  onSelect: (...values: unknown[]) => console.log('onSelect', ...values),
};

const {
  state,
  search,
  select,
  handleMenuAction,
  renameChange,
  renameSave,
  renameCancel,
  cancelDelete,
  confirmDelete,
} = historyState(args);

<template>
  <div class="ai-chat-chat-history-story__container">

    <ChatHistory>
      <:header>
        <ChatHistoryHeader @headerTitle="Chats" @showCloseAction={{true}} />
      </:header>
      <:toolbar>
        <ChatHistoryToolbar
          @searchOff={{false}}
          @autofocus={{false}}
          @searchAttributes={{SEARCH_ATTRIBUTES}}
          @onSearch={{search}}
        />
      </:toolbar>
      <:content>
        <ChatHistoryContent
          @resultsLabel="Results"
          @resultsCount={{searchTotalCount state}}
        >
          <ChatHistoryPanel
            @showActions={{false}}
            aria-label="Chat history"
            as |Items|
          >
            <Items as |_Item Menu|>
              {{#if state.searchValue}}
                <Menu @title="Search results" @expanded={{true}}>
                  <:titleIcon><Search /></:titleIcon>
                  <:default>
                    {{#each (searchResults state) as |result|}}
                      <ChatHistorySearchItem
                        @id={{result.id}}
                        @name={{result.name}}
                        @date={{result.lastUpdated}}
                        @onSelect={{select}}
                      />
                    {{else}}
                      <ChatHistorySearchItem @disabled={{true}}>
                        No available chats
                      </ChatHistorySearchItem>
                    {{/each}}
                  </:default>
                </Menu>
              {{else}}
                {{#if state.pinnedItems.length}}
                  <Menu @title="Pinned">
                    <:titleIcon><PinFilled /></:titleIcon>
                    <:default as |Item|>
                      {{#each state.pinnedItems as |chat|}}
                        <Item
                          @id={{chat.id}}
                          @name={{chat.name}}
                          @selected={{eq chat.id state.selectedId}}
                          @rename={{eq chat.id state.renamingId}}
                          @renameInvalid={{chat.renameInvalid}}
                          @renameInvalidMessage={{chat.renameInvalidMessage}}
                          @overflowMenuLabel="Options"
                          @actions={{PINNED_HISTORY_ITEM_ACTIONS}}
                          @onSelect={{select}}
                          @onMenuAction={{handleMenuAction}}
                          @onRenameChange={{fn renameChange chat.id}}
                          @onRenameSave={{fn renameSave chat.id}}
                          @onRenameCancel={{renameCancel}}
                        />
                      {{/each}}
                    </:default>
                  </Menu>
                {{/if}}
                {{#each (visibleSections state.regularItems) as |section|}}
                  <Menu @title={{section.section}}>
                    <:titleIcon><Time /></:titleIcon>
                    <:default as |Item|>
                      {{#each section.chats as |chat|}}
                        <Item
                          @id={{chat.id}}
                          @name={{chat.name}}
                          @selected={{eq chat.id state.selectedId}}
                          @rename={{eq chat.id state.renamingId}}
                          @renameInvalid={{chat.renameInvalid}}
                          @renameInvalidMessage={{chat.renameInvalidMessage}}
                          @overflowMenuLabel="Options"
                          @actions={{HISTORY_ITEM_ACTIONS}}
                          @onSelect={{select}}
                          @onMenuAction={{handleMenuAction}}
                          @onRenameChange={{fn renameChange chat.id}}
                          @onRenameSave={{fn renameSave chat.id}}
                          @onRenameCancel={{renameCancel}}
                        />
                      {{/each}}
                    </:default>
                  </Menu>
                {{/each}}
              {{/if}}
            </Items>
          </ChatHistoryPanel>
        </ChatHistoryContent>
        {{#if state.itemToDelete}}
          <ChatHistoryDeletePanel
            @itemId={{state.itemToDelete}}
            @onCancel={{cancelDelete}}
            @onConfirm={{confirmDelete}}
          />
        {{/if}}
      </:content>
    </ChatHistory>

  </div>
</template>
```

### Search Results

```gts
import {
  ChatHistory,
  ChatHistoryContent,
  ChatHistoryHeader,
  ChatHistoryPanel,
  ChatHistorySearchItem,
  ChatHistoryToolbar,
} from 'carbon-components-ember/ai-chat';
import Search from 'carbon-components-ember/components/icons/search';

const NAMES = [
  "Here's the onboarding doc that includes all the information to get started.",
  "Let's use this as the master invoice document.",
  'Noticed some discrepancies between these two files.',
];

const SEARCH_RESULTS = [
  ...NAMES,
  'Do we need a PO number on every documentation here?',
];

<template>
  <div class="ai-chat-chat-history-story__container">

    <ChatHistory>
      <:header><ChatHistoryHeader @headerTitle="Chats" /></:header>
      <:toolbar><ChatHistoryToolbar /></:toolbar>
      <:content>
        <ChatHistoryContent @resultsLabel="Results" @resultsCount="4">
          <ChatHistoryPanel aria-label="Search results" as |Items|>
            <Items as |_Item Menu|>
              <Menu @title="Search results" @expanded={{true}}>
                <:titleIcon><Search /></:titleIcon>
                <:default>
                  {{#each SEARCH_RESULTS as |result|}}
                    <ChatHistorySearchItem @date="Monday, 12:04 PM">
                      {{result}}
                    </ChatHistorySearchItem>
                  {{/each}}
                </:default>
              </Menu>
            </Items>
          </ChatHistoryPanel>
        </ChatHistoryContent>
      </:content>
    </ChatHistory>

  </div>
</template>
```

### Loading

```gts
import {
  ChatHistory,
  ChatHistoryContent,
  ChatHistoryHeader,
  ChatHistoryLoading,
  ChatHistoryToolbar,
} from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-story__container">

    <ChatHistory>
      <:header><ChatHistoryHeader @headerTitle="Chats" /></:header>
      <:toolbar><ChatHistoryToolbar /></:toolbar>
      <:content>
        <ChatHistoryContent><ChatHistoryLoading /></ChatHistoryContent>
      </:content>
    </ChatHistory>

  </div>
</template>
```

### Empty State

```gts
import {
  ChatHistory,
  ChatHistoryContent,
  ChatHistoryHeader,
  ChatHistoryToolbar,
} from 'carbon-components-ember/ai-chat';

<template>
  <div class="ai-chat-chat-history-story__container">

    <ChatHistory>
      <:header><ChatHistoryHeader @headerTitle="Chats" /></:header>
      <:toolbar><ChatHistoryToolbar /></:toolbar>
      <:content><ChatHistoryContent /></:content>
    </ChatHistory>

  </div>
</template>
```

### Delete Flow

```gts
// As in an example above: PINNED_HISTORY_ITEMS, HISTORY_ITEMS.

import {
  ChatHistory,
  ChatHistoryContent,
  ChatHistoryDeletePanel,
  ChatHistoryHeader,
  ChatHistoryPanel,
  ChatHistoryToolbar,
} from 'carbon-components-ember/ai-chat';
import Delete from 'carbon-components-ember/components/icons/delete';
import PinFilled from 'carbon-components-ember/components/icons/pin-filled';
import Time from 'carbon-components-ember/components/icons/time';

import type { ChatHistoryItemAction } from 'carbon-components-ember/components/ai-chat/chat-history-panel-item';

// Mirrors `@carbon/ai-chat-components`' `Components/Chat history` stories
// (chat-history/__stories__/chat-history.stories.js). Every sub-component
// also has its own `AI Chat/Chat history/<Name>` stories file next to it,
// carrying the docs-app page for that component.
type Chat = {
  id: string;
  name: string;
  lastUpdated: string;
  selected?: boolean;
  renameInvalid?: boolean;
  renameInvalidMessage?: string;
};

type Section = { section: string; chats: Chat[] };

const HISTORY_ITEM_ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Pin to top' },
  { text: 'Rename' },
  { text: 'Delete', delete: true, divider: true, icon: Delete },
];

const PINNED_HISTORY_ITEM_ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Unpin' },
  { text: 'Rename' },
  { text: 'Delete', delete: true, divider: true, icon: Delete },
];

const NAMES = [
  "Here's the onboarding doc that includes all the information to get started.",
  "Let's use this as the master invoice document.",
  'Noticed some discrepancies between these two files.',
];

<template>
  <div class="ai-chat-chat-history-story__container">

    <ChatHistory>
      <:header><ChatHistoryHeader @headerTitle="Chats" /></:header>
      <:toolbar><ChatHistoryToolbar /></:toolbar>
      <:content>
        <ChatHistoryContent>
          <ChatHistoryPanel as |Items|>
            <Items as |_Item Menu|>
              <Menu @title="Pinned" @expanded={{true}}>
                <:titleIcon><PinFilled /></:titleIcon>
                <:default as |Item|>
                  {{#each PINNED_HISTORY_ITEMS as |chat|}}
                    <Item
                      @id={{chat.id}}
                      @name={{chat.name}}
                      @selected={{chat.selected}}
                      @actions={{PINNED_HISTORY_ITEM_ACTIONS}}
                    />
                  {{/each}}
                </:default>
              </Menu>
              {{#each HISTORY_ITEMS as |section|}}
                <Menu @title={{section.section}} @expanded={{true}}>
                  <:titleIcon><Time /></:titleIcon>
                  <:default as |Item|>
                    {{#each section.chats as |chat|}}
                      <Item
                        @id={{chat.id}}
                        @name={{chat.name}}
                        @actions={{HISTORY_ITEM_ACTIONS}}
                      />
                    {{/each}}
                  </:default>
                </Menu>
              {{/each}}
            </Items>
          </ChatHistoryPanel>
        </ChatHistoryContent>
        <ChatHistoryDeletePanel @itemId="today-0" />
      </:content>
    </ChatHistory>

  </div>
</template>
```

### Rename And Delete

A flat list wired for selection, rename (via the overflow menu), delete (via the `ChatHistoryDeletePanel` overlay) and new chat.

```gts
import { trackedObject } from '@ember/reactive/collections';
import {
  ChatHistory,
  ChatHistoryContent,
  ChatHistoryDeletePanel,
  ChatHistoryHeader,
  ChatHistoryPanel,
  ChatHistoryToolbar,
} from 'carbon-components-ember/ai-chat';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { ChatHistoryItemAction } from 'carbon-components-ember/components/ai-chat/chat-history-panel-item';

// The docs-app demo's actions.
const ITEM_ACTIONS: ChatHistoryItemAction[] = [
  { text: 'Rename', icon: Edit },
  { text: 'Delete', icon: TrashCan, delete: true, divider: true },
];

// The docs-app `ChatHistory` page's demo: rename, delete and new chat.
function renameAndDeleteState() {
  const state = trackedObject<{
    chats: { id: string; name: string }[];
    selectedId: string;
    renamingId?: string;
    deletingId?: string;
  }>({
    chats: [
      { id: '1', name: 'Trip planning' },
      { id: '2', name: 'Recipe ideas' },
      { id: '3', name: 'Budget review' },
    ],
    selectedId: '1',
    renamingId: undefined,
    deletingId: undefined,
  });

  const select = (detail: { itemId?: string }) => {
    if (detail.itemId) {
      state.selectedId = detail.itemId;
    }
  };

  const handleMenuAction = (detail: { action?: string; itemId?: string }) => {
    if (detail.action === 'Rename') {
      state.renamingId = detail.itemId;
    } else if (detail.action === 'Delete') {
      state.deletingId = detail.itemId;
    }
  };

  const saveRename = (itemId: string, newName: string) => {
    state.chats = state.chats.map((chat) =>
      chat.id === itemId ? { ...chat, name: newName } : chat,
    );
    state.renamingId = undefined;
  };

  const cancelRename = () => {
    state.renamingId = undefined;
  };

  const confirmDelete = (detail: { itemId?: string }) => {
    state.chats = state.chats.filter((chat) => chat.id !== detail.itemId);
    state.deletingId = undefined;
  };

  const cancelDelete = () => {
    state.deletingId = undefined;
  };

  const newChat = () => {
    const id = String(Date.now());

    state.chats = [{ id, name: 'New chat' }, ...state.chats];
    state.selectedId = id;
  };

  return {
    state,
    select,
    handleMenuAction,
    saveRename,
    cancelRename,
    confirmDelete,
    cancelDelete,
    newChat,
  };
}

const {
  state,
  select,
  handleMenuAction,
  saveRename,
  cancelRename,
  confirmDelete,
  cancelDelete,
  newChat,
} = renameAndDeleteState();

<template>
  <div class="ai-chat-chat-history-story__container">

    <ChatHistory>
      <:header>
        <ChatHistoryHeader @headerTitle="Chats" />
      </:header>
      <:toolbar>
        <ChatHistoryToolbar @onNewChat={{newChat}} />
      </:toolbar>
      <:content>
        <ChatHistoryContent @resultsCount={{state.chats.length}}>
          <ChatHistoryPanel as |Items|>
            <Items as |Item|>
              {{#each state.chats as |chat|}}
                <Item
                  @id={{chat.id}}
                  @name={{chat.name}}
                  @selected={{eq chat.id state.selectedId}}
                  @rename={{eq chat.id state.renamingId}}
                  @actions={{ITEM_ACTIONS}}
                  @onSelect={{select}}
                  @onMenuAction={{handleMenuAction}}
                  @onRenameSave={{fn saveRename chat.id}}
                  @onRenameCancel={{cancelRename}}
                />
              {{/each}}
            </Items>
          </ChatHistoryPanel>
        </ChatHistoryContent>
        {{#if state.deletingId}}
          <ChatHistoryDeletePanel
            @itemId={{state.deletingId}}
            @onCancel={{cancelDelete}}
            @onConfirm={{confirmDelete}}
          />
        {{/if}}
      </:content>
    </ChatHistory>

  </div>
</template>
```
