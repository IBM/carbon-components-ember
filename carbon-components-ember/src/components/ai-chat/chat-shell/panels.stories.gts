import { trackedObject } from '@ember/reactive/collections';
import { expect, waitFor, within } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Toggle from '../../toggle.gts';
import CardFooter from '../card-footer.gts';
import ChatPanel from '../chat-panel.gts';
import ChatShell from '../chat-shell.gts';
import '#storybook/styles/ai-chat/chat-shell/panels.css';

import type { TOC } from '@ember/component/template-only';
import type { ChatPanelSignature } from '../chat-panel.gts';
import type { ChatShellSignature } from '../chat-shell.gts';

// Mirrors `@carbon/ai-chat-components`' `Preview/Chat shell/Panels` stories
// (chat-shell/__stories__/panel.stories.js).

type StoryArgs = ChatPanelSignature['Args'];

const ACTIONS = [
  { id: 'secondary', label: 'Secondary', kind: 'secondary' as const },
  { id: 'primary', label: 'Primary', kind: 'primary' as const },
];

const PANELS = [
  {
    id: 'primary-full',
    label: 'fullscreen takeover panel. (highest priority)',
  },
  { id: 'tertiary-full', label: 'fullscreen panel' },
  { id: 'tertiary', label: 'standard panel' },
  { id: 'tertiary-no-header', label: 'standard panel takeover panel' },
] as const;

type PanelId = (typeof PANELS)[number]['id'];

const Shell: TOC<{
  Args: { corners?: ChatShellSignature['Args']['cornerAll'] };
  Blocks: { panels: [] };
}> = <template>
  <ChatShell
    class="ai-chat-chat-shell-panels-story__shell"
    @aiEnabled={{true}}
    @showFrame={{true}}
    @cornerAll={{@corners}}
    @showHistory={{false}}
  >
    <:header>
      <div
        class="ai-chat-chat-shell-panels-story__sample ai-chat-chat-shell-panels-story__sample--header"
      >Header</div>
    </:header>
    <:messages>
      <div
        class="ai-chat-chat-shell-panels-story__sample ai-chat-chat-shell-panels-story__sample--messages"
      >Messages</div>
    </:messages>
    <:input>
      <div
        class="ai-chat-chat-shell-panels-story__sample ai-chat-chat-shell-panels-story__sample--input"
      >Input</div>
    </:input>
    <:panels>{{yield to="panels"}}</:panels>
  </ChatShell>
</template>;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Chat shell/Panels',
  component: ChatPanel,
  parameters: {
    docs: {
      description: {
        component: `Use \`ChatPanel\` for panels over the chat, in \`ChatShell\`'s \`panels\` block, with \`header\`, \`body\` and \`footer\` blocks. Of the open panels, the shell shows the one with the highest \`@priority\`, between equals the last in the page, and makes what it covers inert.

When the active panel closes or is removed, the shell restores its trigger if focus stayed within the panel. A panel covered by another keeps its trigger for later. If the trigger can't take focus, the shell focuses the first control of the remaining panel, or its dialog; with no panel left, it calls \`@onPanelFocusFallback\`. Panels don't trap Tab, and initial focus and Escape are the app's: skip initial focus when \`@onOpenEnd\` reports \`isReactivation\`.

[Source code](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/chat-shell) | [Feedback](https://github.com/carbon-design-system/carbon-ai-chat/issues)`,
      },
    },
  },
});

export const Default = meta.story({
  args: {
    open: true,
    priority: 0,
    fullWidth: false,
    showChatHeader: true,
    showFrame: true,
    aiEnabled: false,
    animationOnOpen: 'slide-in-from-bottom',
    animationOnClose: 'slide-out-to-bottom',
    panelAriaLabel: 'Configurable panel',
  },
  argTypes: {
    open: { control: 'boolean' },
    priority: { control: { type: 'number', min: 0, max: 2, step: 1 } },
    fullWidth: { control: 'boolean' },
    showChatHeader: { control: 'boolean' },
    showFrame: { control: 'boolean' },
    aiEnabled: { control: 'boolean' },
    animationOnOpen: {
      control: { type: 'select' },
      options: [
        'slide-in-from-bottom',
        'slide-in-from-end',
        'slide-in-from-start',
        'fade-in',
      ],
    },
    animationOnClose: {
      control: { type: 'select' },
      options: [
        'slide-out-to-bottom',
        'slide-out-to-end',
        'slide-out-to-start',
        'fade-out',
      ],
    },
    panelAriaLabel: { control: 'text' },
  },
  render: (args: StoryArgs) => <template>
    <Shell @corners="round">
      <:panels>
        <ChatPanel
          @open={{args.open}}
          @priority={{args.priority}}
          @fullWidth={{args.fullWidth}}
          @showChatHeader={{args.showChatHeader}}
          @showFrame={{args.showFrame}}
          @aiEnabled={{args.aiEnabled}}
          @animationOnOpen={{args.animationOnOpen}}
          @animationOnClose={{args.animationOnClose}}
          @panelAriaLabel={{args.panelAriaLabel}}
        >
          <:header><h4>Panel Header</h4></:header>
          <:body>
            <div class="ai-chat-chat-shell-panels-story__panel-sample">
              <p>This is a configurable panel embedded in the chat shell. Use
                the controls to adjust panel properties and see how they affect
                the display.</p>
              <p>Toggle the "open" control to see the panel's animation
                behavior.</p>
            </div>
          </:body>
          <:footer><CardFooter @actions={{ACTIONS}} /></:footer>
        </ChatPanel>
      </:panels>
    </Shell>
  </template>,
});

export const Embedded = meta.story({
  parameters: { controls: { disable: true } },
  render: () => {
    const open = trackedObject<Record<PanelId, boolean>>({
      'primary-full': false,
      'tertiary-full': false,
      tertiary: false,
      'tertiary-no-header': false,
    });
    const isOpen = (id: PanelId) => open[id];

    const setOpen = (id: PanelId, value: boolean) => {
      open[id] = value;
    };

    return <template>
      <div class="ai-chat-chat-shell-panels-story__controls">
        <p>Toggle open/closed various example panels. Only one panel will be
          opened at a time. Which panel is opened will depend first on its
          "priority" attribute, and in the case of a priority tie, on their
          order in the page.</p>
        {{#each PANELS key="id" as |item|}}
          <Toggle
            @id="chat-panel-{{item.id}}"
            @labelText={{item.label}}
            @toggled={{isOpen item.id}}
            @onToggle={{fn setOpen item.id}}
          />
        {{/each}}
      </div>
      <Shell @corners="round">
        <:panels>
          <ChatPanel
            @open={{open.tertiary}}
            @showChatHeader={{true}}
            @showFrame={{true}}
            @animationOnOpen="slide-in-from-bottom"
            @animationOnClose="slide-out-to-bottom"
            @panelAriaLabel="Standard panel"
          >
            <:header><h4>Standard panel</h4></:header>
            <:body>Slide in from bottom with frame while showing chat header<br
              />
              Lowest priority panel.</:body>
          </ChatPanel>
          <ChatPanel
            @open={{isOpen "tertiary-no-header"}}
            @animationOnOpen="slide-in-from-bottom"
            @animationOnClose="slide-out-to-bottom"
            @panelAriaLabel="Standard panel takeover panel"
          >
            <:header><h4>Standard panel takeover panel</h4></:header>
            <:body>Slide in from bottom without chat header or content frame<br
              />
              Lowest priority panel.</:body>
          </ChatPanel>
          <ChatPanel
            @open={{isOpen "tertiary-full"}}
            @showChatHeader={{true}}
            @showFrame={{true}}
            @fullWidth={{true}}
            @animationOnOpen="slide-in-from-bottom"
            @animationOnClose="slide-out-to-bottom"
            @panelAriaLabel="Fullscreen panel"
          >
            <:header><h4>Fullscreen panel</h4></:header>
            <:body>
              <p>Slide in from bottom full width with frame. This panel
                demonstrates all panel slots: header, body, and footer. These
                slots are compatible with all panel views.</p>
            </:body>
            <:footer><CardFooter @actions={{ACTIONS}} /></:footer>
          </ChatPanel>
          <ChatPanel
            @open={{isOpen "primary-full"}}
            @priority={{2}}
            @fullWidth={{true}}
            @panelAriaLabel="Fullscreen takeover panel"
          >
            <:header><h4>Fullscreen takeover panel. (highest priority)</h4></:header>
            <:body>No animation take over panel<br />
              Highest priority, full width</:body>
          </ChatPanel>
        </:panels>
      </Shell>
    </template>;
  },
});

Embedded.test(
  'shows the highest priority open panel',
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      canvas.getByRole('switch', { name: 'standard panel' }),
    );
    const standard = await canvas.findByRole('dialog', {
      name: 'Standard panel',
    });

    await waitFor(() => expect(standard).toBeVisible());

    await userEvent.click(
      canvas.getByRole('switch', { name: /highest priority/ }),
    );
    const takeover = await canvas.findByRole('dialog', {
      name: 'Fullscreen takeover panel',
    });

    await waitFor(() => expect(takeover).toBeVisible());
    await waitFor(() => expect(standard).not.toBeVisible());
    await expect(within(takeover).getByRole('heading')).toBeVisible();
  },
);
