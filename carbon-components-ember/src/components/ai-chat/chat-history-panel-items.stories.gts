import preview from '#storybook/preview.ts';
import ChatHistoryPanelItems from './chat-history-panel-items.gts';

import '#storybook/styles/ai-chat/chat-history-panel-items.css';

import type { ChatHistoryPanelItemsSignature } from './chat-history-panel-items.gts';

// Upstream documents `cds-aichat-history-panel-items` only inside its
// `Components/Chat history` stories (see chat-history.stories.gts); this
// story carries the docs-app page for the component itself.

const meta = preview.meta({
  title: 'AI Chat/Chat history/Panel items',
  component: ChatHistoryPanelItems,
  parameters: {
    docs: {
      description: {
        component:
          "Plain list wrapper (`role='list'`) for a `ChatHistoryPanel`'s items - yields both `ChatHistoryPanelItem` and `ChatHistoryPanelMenu` pre-bound with `@showActions`, so top-level items and collapsible groups can be mixed directly in the default block. Usually obtained via `ChatHistoryPanel`'s yielded block param rather than imported directly.",
      },
    },
  },
  render: (args: ChatHistoryPanelItemsSignature['Args']) => <template>
    <div class="ai-chat-chat-history-panel-items-story__container">
      <ChatHistoryPanelItems @showActions={{args.showActions}} as |Item Menu|>
        <Item @id="chat-1" @name="Trip planning" @selected={{true}} />
        <Menu @title="Yesterday" as |NestedItem|>
          <NestedItem @id="chat-2" @name="Recipe ideas" />
        </Menu>
      </ChatHistoryPanelItems>
    </div>
  </template>,
});

export const Default = meta.story();
