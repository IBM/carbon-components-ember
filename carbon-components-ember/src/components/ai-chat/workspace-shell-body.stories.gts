import { LongWorkspaceContent } from '#storybook/fixtures/ai-chat-workspace.gts';
import preview from '#storybook/preview.ts';
import WorkspaceShell from './workspace-shell.gts';
import WorkspaceShellBody from './workspace-shell-body.gts';
import '#storybook/styles/ai-chat/workspace-shell-body.css';

// Mirrors `@carbon/ai-chat-components`' `workspace-shell-body.stories.js`
// (`Components/Workspace shell/Body`): `Default`, `LongContent`,
// `WithCustomContent` and `EmptyState`, each rendered inside a
// `WorkspaceShell` like upstream's decorator.

const SHORT_TEXT =
  'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco.';

const meta = preview.meta({
  title: 'AI Chat/Workspace shell/Body',
  component: WorkspaceShellBody,
  parameters: {
    docs: {
      description: {
        component:
          'The main, scrollable content area of a `WorkspaceShell`. The content automatically scrolls if it exceeds the available height.',
      },
    },
  },
});

export const Default = meta.story({
  render: () => <template>
    <div class="ai-chat-workspace-shell-body-story__host">
      <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
        <:body>
          <WorkspaceShellBody>{{SHORT_TEXT}}</WorkspaceShellBody>
        </:body>
      </WorkspaceShell>
    </div>
  </template>,
});

export const LongContent = meta.story({
  render: () => <template>
    <div class="ai-chat-workspace-shell-body-story__host">
      <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
        <:body>
          <WorkspaceShellBody>
            <LongWorkspaceContent />
          </WorkspaceShellBody>
        </:body>
      </WorkspaceShell>
    </div>
  </template>,
});

export const WithCustomContent = meta.story({
  render: () => <template>
    <div class="ai-chat-workspace-shell-body-story__host">
      <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
        <:body>
          <WorkspaceShellBody>
            <div>
              <h3 class="ai-chat-workspace-shell-body-story__spaced">Custom
                Content Example</h3>
              <p class="ai-chat-workspace-shell-body-story__spaced">
                This body can contain any custom HTML or components. The content
                will automatically scroll if it exceeds the available height.
              </p>
              <div class="ai-chat-workspace-shell-body-story__grid">
                <div class="ai-chat-workspace-shell-body-story__card">
                  <h4
                    class="ai-chat-workspace-shell-body-story__card-title"
                  >Card 1</h4>
                  <p>Custom card content</p>
                </div>
                <div class="ai-chat-workspace-shell-body-story__card">
                  <h4
                    class="ai-chat-workspace-shell-body-story__card-title"
                  >Card 2</h4>
                  <p>Custom card content</p>
                </div>
                <div class="ai-chat-workspace-shell-body-story__card">
                  <h4
                    class="ai-chat-workspace-shell-body-story__card-title"
                  >Card 3</h4>
                  <p>Custom card content</p>
                </div>
              </div>
            </div>
          </WorkspaceShellBody>
        </:body>
      </WorkspaceShell>
    </div>
  </template>,
});

export const EmptyState = meta.story({
  render: () => <template>
    <div class="ai-chat-workspace-shell-body-story__host">
      <WorkspaceShell class="ai-chat-workspace-shell-body-story__shell">
        <:body>
          <WorkspaceShellBody>
            <div class="ai-chat-workspace-shell-body-story__empty-state">
              <h3 class="ai-chat-workspace-shell-body-story__spaced">No content
                available</h3>
              <p class="ai-chat-workspace-shell-body-story__empty-text">
                This workspace is empty. Add content to get started.
              </p>
            </div>
          </WorkspaceShellBody>
        </:body>
      </WorkspaceShell>
    </div>
  </template>,
});

// docs-app's live demo: the body on its own, outside a `WorkspaceShell`.
export const Standalone = meta.story({
  render: () => <template>
    <div class="ai-chat-workspace-shell-body-story__preview">
      <WorkspaceShellBody>
        <p>Workspace body content goes here.</p>
      </WorkspaceShellBody>
    </div>
  </template>,
});
