import { tracked } from '@glimmer/tracking';
import { expect, fn as spy, waitFor } from 'storybook/test';

import preview from '#storybook/preview.ts';
import {
  COMMAND_ITEMS,
  filterItems,
  MENTION_ITEMS,
} from '#storybook/fixtures/prompt-line.ts';
import Button from '../button.gts';
import AddLarge from '../icons/add-large.ts';
import Chat from '../icons/chat.ts';
import ChatOff from '../icons/chat-off.ts';
import Code from '../icons/code.ts';
import Document from '../icons/document.ts';
import Edit from '../icons/edit.ts';
import Idea from '../icons/idea.ts';
import Image from '../icons/image.ts';
import Language from '../icons/language.ts';
import MagicWand from '../icons/magic-wand.ts';
import Microphone from '../icons/microphone.ts';
import Person from '../icons/person.ts';
import Search from '../icons/search.ts';
import ErrorMessage from './error-message.gts';
import FileUploadsList from './file-uploads.gts';
import InputSendControl from './input-send-control.gts';
import PromptLine from './prompt-line.gts';
import PromptLineAutocomplete from './prompt-line-autocomplete.gts';
import PromptLineShell from './prompt-line-shell.gts';
import { FileStatusValue } from './-file-uploads/types.ts';
import { buildCarbonExtensions } from './-prompt-line/tiptap/build-extensions.ts';

import '#storybook/styles/ai-chat/prompt-line.css';

import type { TOC } from '@ember/component/template-only';
import type { IconComponent } from '../icon.gts';
import type { Editor, Extension, JSONContent } from '@tiptap/core';
import type { PromptLineSignature, PromptLineApi } from './prompt-line.gts';
import type {
  FileRemoveEventDetail,
  FileUpload,
} from './-file-uploads/types.ts';
import type {
  AutocompleteConfig,
  StartersConfig,
  SuggestionItem,
  TriggerSuggestionConfig,
} from './-prompt-line/tiptap/types.ts';

// Mirrors `@carbon/ai-chat-components`' `prompt-line.stories.js` (upstream
// title `Preview/Prompt line`), which composes the shell, the prompt line
// and a send control: `Default`, `Expanded`, `CommandsAndMentions`,
// `ConversationStarters`, `FileUploads` and `Typeahead`. The docs-app demos
// are kept as `Standalone`, `RichMode` and `AllTriggers`; `CustomTokens` is
// this addon's own.
//
// Parity gaps (not faked here):
// - The inline message actions are plain icon buttons: upstream's story-only
//   responsive overflow (`createOverflowHandler` + `cds-menu`) isn't
//   reproduced, so the non-expanded stories show the first three actions.

type StoryArgs = PromptLineSignature['Args'] & {
  /** Shell: rounded corners. */
  rounded?: boolean;
  /** Shell: full-width editor row with the inline actions beneath it. */
  expanded?: boolean;
  /** Shell: error state. */
  hasError?: boolean;
  /** Error title shown in `<:fieldMessaging>` (requires `hasError`). */
  errorTitle?: string;
  /** Optional longer description shown below the error title. */
  errorDescription?: string;
  /** Hides the error's description until its button is clicked. */
  errorCollapsible?: boolean;
  /** Uses the error's fullscreen layout. */
  errorFullscreen?: boolean;
  /** Swaps the send button for the stop button. */
  isStopStreamingButtonVisible?: boolean;
  /** Disables only the send button. */
  disableSend?: boolean;
  /** Disables the stop button. */
  isStopStreamingButtonDisabled?: boolean;
  /** Tooltip/accessible label of the send button. */
  buttonLabel?: string;
  /** Tooltip/accessible label of the stop button. */
  stopResponseLabel?: string;
  /** Autocomplete/starter items insert into the editor instead of sending directly. */
  disableDirectSend?: boolean;
  /** Whether the suggestions are attached to the editor, without rounded bottom corners. */
  attached?: boolean;
  /** The host sent a message (send button, or Enter via `onSendIntent`). */
  onSend: (text: string) => void;
  /** The stop button was clicked. */
  onStopStreaming: () => void;
  /** An inline message action was clicked. */
  onAction: (text: string) => void;
  /** A suggestion was inserted into the editor (`PromptLineAutocomplete`'s `@onItemSelected`). */
  onItemSelected: (item: SuggestionItem) => void;
  /** A suggestion was sent directly (`PromptLineAutocomplete`'s `@onItemSend`). */
  onItemSend: (text: string) => void;
  /** A mention/command chip was removed by a user edit (the trigger config's `onRemove`). */
  onTokenRemove: (item: SuggestionItem) => void;
  /** A file chip was removed (`FileUploads`' `@onRemove`). */
  onFileRemove: (detail: FileRemoveEventDetail) => void;
};

const STARTER_ITEMS: SuggestionItem[] = [
  { id: 'starter-1', label: 'Generate a chart for key metrics' },
  { id: 'starter-2', label: 'Convert my question into an SQL query' },
  { id: 'starter-3', label: 'Summarize recent High and Critical incidents' },
  { id: 'starter-4', label: 'Generate test data with similar schema' },
];

const TYPEAHEAD_ITEMS: SuggestionItem[] = [
  { id: 'ta-1', label: 'When is the best time to eat?' },
  { id: 'ta-2', label: 'When is the sun rising today?' },
  { id: 'ta-3', label: 'When is the sun setting today?' },
  { id: 'ta-4', label: 'When is the start of Spring?' },
  { id: 'ta-5', label: 'When is the next full moon?' },
  { id: 'ta-6', label: 'When is the next lunar eclipse?' },
  { id: 'ta-7', label: 'When is the next solar eclipse?' },
];

const ACTIONS: { text: string; icon: IconComponent }[] = [
  { text: 'Summarize conversation', icon: Document },
  { text: 'Translate last message', icon: Language },
  { text: 'Brainstorm ideas', icon: Idea },
  { text: 'Refine my writing', icon: Edit },
  { text: 'Suggest a follow-up', icon: MagicWand },
  { text: 'Explain this code', icon: Code },
  { text: 'Describe an image', icon: Image },
  { text: 'Search the web', icon: Search },
  { text: 'Dictate a message', icon: Microphone },
  { text: 'Start a new chat', icon: Chat },
];
const FEW_ACTIONS = ACTIONS.slice(0, 3);

/**
 * Story-local host state. `PromptLine` is always-controlled: the host keeps
 * the text, clears it on send and hands it back through `@content`.
 */
class Composer {
  @tracked content = '';
  @tracked api: PromptLineApi | undefined;
  @tracked sent: string[] = [];
  args: StoryArgs;

  constructor(args: StoryArgs) {
    this.args = args;
  }

  get hasValidInput() {
    return this.content.trim().length > 0;
  }

  get canSend() {
    return this.hasValidInput && !this.args.disabled && !this.args.disableSend;
  }

  get lastSent() {
    return this.sent[this.sent.length - 1] ?? 'none yet';
  }

  onChange = (value: string, document: JSONContent) => {
    this.content = value;
    this.args.onChange?.(value, document);
  };

  onReady = (api: PromptLineApi) => {
    this.api = api;
    this.args.onReady?.(api);
  };

  onSendIntent = () => {
    this.args.onSendIntent?.();
    this.send();
  };

  send = () => {
    if (!this.canSend) {
      return;
    }

    const text = this.content.trim();

    this.sent = [...this.sent, text];
    this.content = '';
    this.args.onSend(text);
  };
}

/** Host state for the Conversation starters story: a toggle that turns the starter list on/off. */
class StartersComposer extends Composer {
  @tracked startersOn = true;
  @tracked starters: StartersConfig;
  @tracked extensions: Extension[];

  constructor(args: StoryArgs) {
    super(args);
    this.starters = this.buildStarters();
    this.extensions = buildCarbonExtensions({ starters: this.starters });
  }

  buildStarters(): StartersConfig {
    return {
      items: STARTER_ITEMS,
      isOn: this.startersOn,
      disableDirectSend: this.args.disableDirectSend,
    };
  }

  get toggleLabel() {
    return this.startersOn
      ? 'Hide conversation starters'
      : 'Show conversation starters';
  }

  get toggleDisabled() {
    return Boolean(this.args.disabled) || this.content.length > 0;
  }

  // Extensions are compared by reference, so they're rebuilt (and memoized)
  // only when the toggle actually flips.
  toggleStarters = () => {
    this.startersOn = !this.startersOn;
    this.starters = this.buildStarters();
    this.extensions = buildCarbonExtensions({ starters: this.starters });
  };
}

/** Host state for the File uploads story. */
class UploadsComposer extends Composer {
  @tracked uploads: FileUpload[] = [];
  private nextId = 0;

  get hasUploads() {
    return this.uploads.length > 0;
  }

  override get hasValidInput() {
    return super.hasValidInput || this.uploads.some((u) => !u.isError);
  }

  attach = (event: MouseEvent) => {
    const button = event.currentTarget as HTMLElement;

    button
      .closest('.ai-chat-prompt-line-story__attach')
      ?.querySelector<HTMLInputElement>('input[type="file"]')
      ?.click();
  };

  filesSelected = (event: Event) => {
    const input = event.target as HTMLInputElement;
    const files = Array.from(input.files ?? []);

    // Reset early so re-selecting the same file fires `change` again.
    input.value = '';
    this.uploads = [
      ...this.uploads,
      ...files.map((file) => ({
        id: `file-${this.nextId++}`,
        file,
        status: FileStatusValue.EDIT,
      })),
    ];
  };

  removeFile = (detail: FileRemoveEventDetail) => {
    this.uploads = this.uploads.filter((u) => u.id !== detail.fileId);
    this.args.onFileRemove(detail);
  };
}

function mentionConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '@',
    items: (query: string) => filterItems(MENTION_ITEMS, query),
    onRemove: args.onTokenRemove,
  };
}

function commandConfig(args: StoryArgs): TriggerSuggestionConfig {
  return {
    trigger: '/',
    triggerPosition: 'start',
    items: COMMAND_ITEMS,
    onRemove: args.onTokenRemove,
  };
}

// A click handler that calls `onAction` with the action's text alone.
const act = (onAction: (text: string) => void, text: string) => () =>
  onAction(text);

const InlineActions: TOC<{
  Args: {
    actions: { text: string; icon: IconComponent }[];
    disabled?: boolean;
    onAction: (text: string) => void;
  };
}> = <template>
  <div class="ai-chat-prompt-line-story__actions">
    {{#each @actions as |action|}}
      <Button
        @kind="ghost"
        @hasIconOnly={{true}}
        @autoAlign={{true}}
        @size="sm"
        @disabled={{@disabled}}
        @iconDescription={{action.text}}
        {{on "click" (act @onAction action.text)}}
      >
        <action.icon @size={{16}} />
      </Button>
    {{/each}}
  </div>
</template>;

const SentMessages: TOC<{ Args: { messages: string[] } }> = <template>
  <ul aria-label="Sent messages" class="ai-chat-prompt-line-story__spaced">
    {{#each @messages as |message|}}
      <li>{{message}}</li>
    {{/each}}
  </ul>
</template>;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Prompt line',
  component: PromptLine,
  parameters: {
    docs: {
      description: {
        component: `\`PromptLine\` is the editing surface of the chat input stack, typically composed inside a \`PromptLineShell\`'s \`<:editor>\` block. It renders a plain \`<textarea>\` by default and never statically imports \`@tiptap/*\` — setting \`@rich\` (or calling \`ensureEditor()\` off the handle \`@onReady\` provides) dynamically loads a small Tiptap runtime chunk and upgrades the surface in place, carrying the text, caret, and focus over losslessly. Both modes share the same \`@content\`/\`@onChange\`/\`@onSendIntent\` contract.

\`@content\` is always-controlled: typing only fires \`@onChange\`, so the host keeps the text and hands it back. \`@onChange\`'s second argument is the document the text is in, a Tiptap \`JSONContent\` with its mentions and commands: \`@content\` takes it too, and \`UserMessageContent\` renders it once it's sent. Press Enter to send (Shift+Enter inserts a newline instead).

\`@extensions\` accepts plain Tiptap \`Extension\`s appended to the base Carbon bundle (schema, undo/redo, placeholder, plain-text paste, the Enter/Mod-Enter keymap) — memoize the array you pass, since a fresh one every render rebuilds the live editor (content, selection, and focus survive; undo history doesn't).

### Mention, command, autocomplete, and starter triggers

\`buildCarbonExtensions\` (and the individual \`carbonMention\`/\`carbonCommand\`/\`carbonAutocomplete\`/\`carbonStarterTrigger\` factories it wraps, all under \`carbon-components-ember/components/ai-chat/-prompt-line/tiptap/\`) build Tiptap extensions you pass through \`@extensions\` like any other — \`PromptLine\` itself has no dedicated mention/command/autocomplete/starter args, matching upstream's own \`<cds-aichat-prompt-line>\`. The extensions only dispatch a bubbling \`cds-aichat-trigger-change\` DOM event with \`{ type, query, triggerOffset }\`; **the actual popup is \`PromptLineAutocomplete\`** — pair it with a \`PromptLine\` via the imperative handle from \`@onReady\`.

A command chip (\`/summarize\`) is prefixed with its trigger character by default; a mention chip (\`Jane Smith\`) isn't — either default can be overridden per-config or per-item via \`showTriggerInChip\`.

Mention, command, autocomplete, and starter extensions each react to the *same* document changes and dispatch \`cds-aichat-trigger-change\` independently — combined on one editor, typing \`@\` after focusing an empty field can dispatch the starter list's own exit event (\`null\`) *after* the mention trigger's own opening event. A naive "last event wins" listener can momentarily see a stale \`null\` and hide its popup even though a trigger is genuinely open. \`PromptLineAutocomplete\` reconciles this (batches same-tick events by microtask, resolves to the last non-null one) — see the **All triggers** story.`,
      },
    },
  },
  argTypes: {
    rounded: { table: { category: 'Shell' } },
    expanded: { table: { category: 'Shell' } },
    hasError: { table: { category: 'Shell' } },
    errorTitle: { control: 'text', table: { category: 'Shell' } },
    errorDescription: { control: 'text', table: { category: 'Shell' } },
    errorCollapsible: { table: { category: 'Shell' } },
    errorFullscreen: { table: { category: 'Shell' } },
    isStopStreamingButtonVisible: { table: { category: 'Send control' } },
    disableSend: { table: { category: 'Send control' } },
    isStopStreamingButtonDisabled: { table: { category: 'Send control' } },
    buttonLabel: { control: 'text', table: { category: 'Send control' } },
    stopResponseLabel: {
      control: 'text',
      table: { category: 'Send control' },
    },
    disableDirectSend: { table: { category: 'Autocomplete' } },
    attached: { table: { category: 'Autocomplete' } },
  },
  args: {
    placeholder: 'Type something...',
    disabled: false,
    rounded: true,
    expanded: false,
    hasError: false,
    errorTitle: 'Something went wrong.',
    errorDescription: '',
    errorCollapsible: false,
    errorFullscreen: true,
    isStopStreamingButtonVisible: false,
    disableSend: false,
    isStopStreamingButtonDisabled: false,
    buttonLabel: 'Send',
    stopResponseLabel: 'Stop response',
    disableDirectSend: false,
    attached: false,
    onChange: spy(),
    onSendIntent: spy(),
    onSend: spy(),
    onStopStreaming: spy(),
    onAction: spy(),
    onItemSelected: spy(),
    onItemSend: spy(),
    onTokenRemove: spy(),
    onFileRemove: spy(),
  },
});

async function findRichEditor(canvasElement: HTMLElement) {
  return waitFor(
    () => {
      const editor = canvasElement.querySelector<HTMLElement>(
        '[role="textbox"][contenteditable="true"]',
      );

      if (!editor) {
        throw new Error('The rich (Tiptap) editor has not mounted yet');
      }

      return editor;
    },
    { timeout: 10_000 },
  );
}

function tiptapEditor(element: HTMLElement): Editor {
  const editor = (element as HTMLElement & { editor?: Editor }).editor;

  if (!editor) {
    throw new Error('No Tiptap editor on this element');
  }

  return editor;
}

// Default: simple textarea in the shell, inline actions only when expanded.
export const Default = meta.story({
  render: (args) => {
    const state = new Composer(args);

    return <template>
      <div class="ai-chat-prompt-line-story__wrapper">
        <SentMessages @messages={{state.sent}} />
        <PromptLineShell
          @rounded={{args.rounded}}
          @disabled={{args.disabled}}
          @hasError={{args.hasError}}
          @expanded={{args.expanded}}
        >
          <:fieldMessaging>
            {{#if args.hasError}}
              <ErrorMessage
                role="alert"
                @title={{args.errorTitle}}
                @description={{args.errorDescription}}
                @collapsible={{args.errorCollapsible}}
                @fullscreen={{args.errorFullscreen}}
              />
            {{/if}}
          </:fieldMessaging>
          <:editor>
            <PromptLine
              @content={{state.content}}
              @placeholder={{args.placeholder}}
              @disabled={{args.disabled}}
              @onChange={{state.onChange}}
              @onSendIntent={{state.onSendIntent}}
              @onReady={{state.onReady}}
            />
          </:editor>
          <:messageActions>
            {{#if args.expanded}}
              <InlineActions
                @actions={{ACTIONS}}
                @disabled={{args.disabled}}
                @onAction={{args.onAction}}
              />
            {{/if}}
          </:messageActions>
          <:sendControl>
            <InputSendControl
              @hasValidInput={{state.hasValidInput}}
              @disabled={{args.disabled}}
              @disableSend={{args.disableSend}}
              @isStopStreamingButtonVisible={{args.isStopStreamingButtonVisible}}
              @isStopStreamingButtonDisabled={{args.isStopStreamingButtonDisabled}}
              @buttonLabel={{args.buttonLabel}}
              @stopResponseLabel={{args.stopResponseLabel}}
              @onSend={{state.send}}
              @onStopStreaming={{args.onStopStreaming}}
            />
          </:sendControl>
        </PromptLineShell>
      </div>
    </template>;
  },
});

Default.test(
  'sends the typed text with the send button',
  async ({ canvas, userEvent, args }) => {
    const textbox = canvas.getByRole('textbox', { name: 'Message' });
    const send = canvas.getByRole('button', { name: 'Send' });

    await expect(send).toBeDisabled();

    await userEvent.type(textbox, 'Hello there');
    await expect(args.onChange).toHaveBeenLastCalledWith(
      'Hello there',
      expect.objectContaining({ type: 'doc' }),
    );
    await expect(send).toBeEnabled();

    await userEvent.click(send);
    await expect(args.onSend).toHaveBeenCalledWith('Hello there');
    await expect(textbox).toHaveValue('');
    await expect(
      canvas.getByRole('list', { name: 'Sent messages' }),
    ).toHaveTextContent('Hello there');
  },
);

Default.test(
  'Enter sends, Shift+Enter inserts a newline',
  async ({ canvas, userEvent, args }) => {
    const textbox = canvas.getByRole('textbox', { name: 'Message' });

    await userEvent.type(textbox, 'line one{Shift>}{Enter}{/Shift}line two');
    await expect(args.onSendIntent).not.toHaveBeenCalled();
    await expect(textbox).toHaveValue('line one\nline two');

    await userEvent.keyboard('{Enter}');
    await expect(args.onSendIntent).toHaveBeenCalledTimes(1);
    await expect(args.onSend).toHaveBeenCalledWith('line one\nline two');
    await expect(textbox).toHaveValue('');
  },
);

export const Expanded = Default.extend({
  args: {
    expanded: true,
  },
});

Expanded.test(
  'renders the inline actions beneath the editor',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Brainstorm ideas' }),
    );
    await expect(args.onAction).toHaveBeenCalledWith('Brainstorm ideas');
  },
);

export const CommandsAndMentions = meta.story({
  name: 'Commands and mentions',
  render: (args) => {
    const state = new Composer(args);
    const mention = mentionConfig(args);
    const command = commandConfig(args);
    const extensions = buildCarbonExtensions({ mention, command });

    return <template>
      <div
        class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
      >
        <p class="ai-chat-prompt-line-story__hint">
          Type
          <code>@</code>
          anywhere to mention a team member. Type
          <code>/</code>
          at the start of the line to run a command.
        </p>
        <SentMessages @messages={{state.sent}} />
        <PromptLineShell
          @rounded={{args.rounded}}
          @disabled={{args.disabled}}
          @hasError={{args.hasError}}
          @expanded={{true}}
        >
          <:fieldMessaging>
            {{#if args.hasError}}
              <ErrorMessage
                role="alert"
                @title={{args.errorTitle}}
                @description={{args.errorDescription}}
                @collapsible={{args.errorCollapsible}}
                @fullscreen={{args.errorFullscreen}}
              />
            {{/if}}
          </:fieldMessaging>
          <:autocompleteContent>
            <PromptLineAutocomplete
              @promptLine={{state.api}}
              @mention={{mention}}
              @command={{command}}
              @attached={{args.attached}}
              @onItemSelected={{args.onItemSelected}}
            />
          </:autocompleteContent>
          <:editor>
            <PromptLine
              @content={{state.content}}
              @placeholder={{args.placeholder}}
              @disabled={{args.disabled}}
              @rich={{true}}
              @extensions={{extensions}}
              @onChange={{state.onChange}}
              @onSendIntent={{state.onSendIntent}}
              @onReady={{state.onReady}}
            />
          </:editor>
          <:messageActions>
            <InlineActions
              @actions={{ACTIONS}}
              @disabled={{args.disabled}}
              @onAction={{args.onAction}}
            />
          </:messageActions>
          <:sendControl>
            <InputSendControl
              @hasValidInput={{state.hasValidInput}}
              @disabled={{args.disabled}}
              @disableSend={{args.disableSend}}
              @isStopStreamingButtonVisible={{args.isStopStreamingButtonVisible}}
              @isStopStreamingButtonDisabled={{args.isStopStreamingButtonDisabled}}
              @buttonLabel={{args.buttonLabel}}
              @stopResponseLabel={{args.stopResponseLabel}}
              @onSend={{state.send}}
              @onStopStreaming={{args.onStopStreaming}}
            />
          </:sendControl>
        </PromptLineShell>
      </div>
    </template>;
  },
});

CommandsAndMentions.test(
  'typing @ opens the mention list and picking one inserts a chip',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const editor = await findRichEditor(canvasElement);

    await userEvent.click(editor);
    await userEvent.keyboard('@ali');

    const option = await canvas.findByRole('option', { name: /Alice Park/ });

    await expect(canvas.queryByRole('option', { name: /Jane Smith/ })).toBe(
      null,
    );
    await userEvent.click(option);

    await expect(args.onItemSelected).toHaveBeenCalledWith(
      expect.objectContaining({ id: 'u3', label: 'Alice Park' }),
    );
    await waitFor(() =>
      expect(
        editor.querySelector('[data-token-type="mention"]'),
      ).toHaveTextContent('Alice Park'),
    );
    await expect(canvas.queryByRole('listbox')).toBe(null);
  },
);

CommandsAndMentions.test(
  'a command picked with the keyboard renders with its trigger',
  async ({ canvas, canvasElement, userEvent }) => {
    const editor = await findRichEditor(canvasElement);

    await userEvent.click(editor);
    await userEvent.keyboard('/tr');

    await canvas.findByRole('option', { name: /translate/ });
    await userEvent.keyboard('{ArrowDown}{Enter}');

    await waitFor(() =>
      expect(
        editor.querySelector('[data-token-type="command"]'),
      ).toHaveTextContent('/translate'),
    );
  },
);

export const ConversationStarters = meta.story({
  name: 'Conversation starters',
  render: (args) => {
    const state = new StartersComposer(args);
    const header = { showHeader: true, title: 'Prompt suggestions' };

    return <template>
      <div
        class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
      >
        <SentMessages @messages={{state.sent}} />
        <PromptLineShell
          @rounded={{args.rounded}}
          @disabled={{args.disabled}}
          @hasError={{args.hasError}}
          @expanded={{true}}
        >
          <:fieldMessaging>
            {{#if args.hasError}}
              <ErrorMessage
                role="alert"
                @title={{args.errorTitle}}
                @description={{args.errorDescription}}
                @collapsible={{args.errorCollapsible}}
                @fullscreen={{args.errorFullscreen}}
              />
            {{/if}}
          </:fieldMessaging>
          <:autocompleteContent>
            <PromptLineAutocomplete
              @promptLine={{state.api}}
              @starters={{state.starters}}
              @onItemSelected={{args.onItemSelected}}
              @onItemSend={{args.onItemSend}}
            >
              <:renderCustomList as |_list Default|>
                <Default @headerConfig={{header}} @attached={{args.attached}} />
              </:renderCustomList>
            </PromptLineAutocomplete>
          </:autocompleteContent>
          <:editor>
            <PromptLine
              @content={{state.content}}
              @placeholder={{args.placeholder}}
              @disabled={{args.disabled}}
              @rich={{true}}
              @extensions={{state.extensions}}
              @onChange={{state.onChange}}
              @onSendIntent={{state.onSendIntent}}
              @onReady={{state.onReady}}
            />
          </:editor>
          <:messageActions>
            <Button
              @kind="ghost"
              @hasIconOnly={{true}}
              @autoAlign={{true}}
              @size="sm"
              @disabled={{state.toggleDisabled}}
              @iconDescription={{state.toggleLabel}}
              {{on "click" state.toggleStarters}}
            >
              {{#if state.startersOn}}
                <ChatOff @size="16" />
              {{else}}
                <Chat @size="16" />
              {{/if}}
            </Button>
          </:messageActions>
          <:sendControl>
            <InputSendControl
              @hasValidInput={{state.hasValidInput}}
              @disabled={{args.disabled}}
              @disableSend={{args.disableSend}}
              @isStopStreamingButtonVisible={{args.isStopStreamingButtonVisible}}
              @isStopStreamingButtonDisabled={{args.isStopStreamingButtonDisabled}}
              @buttonLabel={{args.buttonLabel}}
              @stopResponseLabel={{args.stopResponseLabel}}
              @onSend={{state.send}}
              @onStopStreaming={{args.onStopStreaming}}
            />
          </:sendControl>
        </PromptLineShell>
      </div>
    </template>;
  },
});

ConversationStarters.test(
  'focusing the empty field shows starters; clicking one sends it',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const editor = await findRichEditor(canvasElement);

    await userEvent.click(editor);

    await expect(await canvas.findByText('Prompt suggestions')).toBeVisible();
    await userEvent.click(
      await canvas.findByRole('option', {
        name: /Convert my question into an SQL query/,
      }),
    );
    await expect(args.onItemSend).toHaveBeenCalledWith(
      'Convert my question into an SQL query',
    );
  },
);

ConversationStarters.test(
  'the toggle turns the starter list off',
  async ({ canvas, canvasElement, userEvent }) => {
    await findRichEditor(canvasElement);
    await userEvent.click(
      canvas.getByRole('button', { name: 'Hide conversation starters' }),
    );
    // The toggle rebuilds the editor's extensions; wait for the new one.
    const editor = await findRichEditor(canvasElement);

    await userEvent.click(editor);
    await expect(
      canvas.getByRole('button', { name: 'Show conversation starters' }),
    ).toBeInTheDocument();
    // Give a (wrongly) still-enabled starter trigger a chance to open.
    await new Promise((resolve) => requestAnimationFrame(resolve));
    await expect(canvas.queryByRole('listbox')).toBe(null);
  },
);

export const FileUploads = meta.story({
  name: 'File uploads',
  render: (args) => {
    const state = new UploadsComposer(args);

    return <template>
      <div class="ai-chat-prompt-line-story__wrapper">
        <SentMessages @messages={{state.sent}} />
        <PromptLineShell
          @rounded={{args.rounded}}
          @disabled={{args.disabled}}
          @hasError={{args.hasError}}
          @expanded={{true}}
          @hasFileUploads={{state.hasUploads}}
        >
          <:fieldMessaging>
            {{#if args.hasError}}
              <ErrorMessage
                role="alert"
                @title={{args.errorTitle}}
                @description={{args.errorDescription}}
                @collapsible={{args.errorCollapsible}}
                @fullscreen={{args.errorFullscreen}}
              />
            {{/if}}
          </:fieldMessaging>
          <:fileUploads>
            {{! Always mounted so its live regions persist after the last file is removed. }}
            <FileUploadsList
              @uploads={{state.uploads}}
              @onRemove={{state.removeFile}}
            />
          </:fileUploads>
          <:editor>
            <PromptLine
              @content={{state.content}}
              @placeholder={{args.placeholder}}
              @disabled={{args.disabled}}
              @onChange={{state.onChange}}
              @onSendIntent={{state.onSendIntent}}
              @onReady={{state.onReady}}
            />
          </:editor>
          <:messageActions>
            <div class="ai-chat-prompt-line-story__attach">
              <input
                type="file"
                multiple
                tabindex="-1"
                hidden
                aria-label="Attach file"
                {{on "change" state.filesSelected}}
              />
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @autoAlign={{true}}
                @size="sm"
                @disabled={{args.disabled}}
                @iconDescription="Attach file"
                {{on "click" state.attach}}
              >
                <AddLarge @size="16" />
              </Button>
            </div>
          </:messageActions>
          <:sendControl>
            <InputSendControl
              @hasValidInput={{state.hasValidInput}}
              @disabled={{args.disabled}}
              @disableSend={{args.disableSend}}
              @isStopStreamingButtonVisible={{args.isStopStreamingButtonVisible}}
              @isStopStreamingButtonDisabled={{args.isStopStreamingButtonDisabled}}
              @buttonLabel={{args.buttonLabel}}
              @stopResponseLabel={{args.stopResponseLabel}}
              @onSend={{state.send}}
              @onStopStreaming={{args.onStopStreaming}}
            />
          </:sendControl>
        </PromptLineShell>
      </div>
    </template>;
  },
});

FileUploads.test(
  'attached files show as chips and can be removed',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const input =
      canvasElement.querySelector<HTMLInputElement>('input[type="file"]')!;

    await userEvent.upload(
      input,
      new File(['quarterly numbers'], 'report.txt', { type: 'text/plain' }),
    );

    await expect(await canvas.findByText('report.txt')).toBeVisible();
    // A file alone is valid input.
    await expect(canvas.getByRole('button', { name: 'Send' })).toBeEnabled();

    await userEvent.click(
      canvas.getByRole('button', { name: /Remove report.txt/ }),
    );
    await expect(args.onFileRemove).toHaveBeenCalledWith({
      fileId: 'file-0',
    });
    await waitFor(() =>
      expect(canvas.queryByText('report.txt')).not.toBeInTheDocument(),
    );
  },
);

export const Typeahead = meta.story({
  render: (args) => {
    const state = new Composer(args);
    const autocomplete: AutocompleteConfig = {
      items: (query: string) => filterItems(TYPEAHEAD_ITEMS, query),
      disableDirectSend: args.disableDirectSend,
    };
    const extensions = buildCarbonExtensions({ autocomplete });

    return <template>
      <div
        class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
      >
        <SentMessages @messages={{state.sent}} />
        <PromptLineShell
          @rounded={{args.rounded}}
          @disabled={{args.disabled}}
          @hasError={{args.hasError}}
          @expanded={{true}}
        >
          <:fieldMessaging>
            {{#if args.hasError}}
              <ErrorMessage
                role="alert"
                @title={{args.errorTitle}}
                @description={{args.errorDescription}}
                @collapsible={{args.errorCollapsible}}
                @fullscreen={{args.errorFullscreen}}
              />
            {{/if}}
          </:fieldMessaging>
          <:autocompleteContent>
            <PromptLineAutocomplete
              @promptLine={{state.api}}
              @autocomplete={{autocomplete}}
              @attached={{args.attached}}
              @onItemSelected={{args.onItemSelected}}
              @onItemSend={{args.onItemSend}}
            />
          </:autocompleteContent>
          <:editor>
            <PromptLine
              @content={{state.content}}
              @placeholder={{args.placeholder}}
              @disabled={{args.disabled}}
              @rich={{true}}
              @extensions={{extensions}}
              @onChange={{state.onChange}}
              @onSendIntent={{state.onSendIntent}}
              @onReady={{state.onReady}}
            />
          </:editor>
          <:messageActions>
            <InlineActions
              @actions={{FEW_ACTIONS}}
              @disabled={{args.disabled}}
              @onAction={{args.onAction}}
            />
          </:messageActions>
          <:sendControl>
            <InputSendControl
              @hasValidInput={{state.hasValidInput}}
              @disabled={{args.disabled}}
              @disableSend={{args.disableSend}}
              @isStopStreamingButtonVisible={{args.isStopStreamingButtonVisible}}
              @isStopStreamingButtonDisabled={{args.isStopStreamingButtonDisabled}}
              @buttonLabel={{args.buttonLabel}}
              @stopResponseLabel={{args.stopResponseLabel}}
              @onSend={{state.send}}
              @onStopStreaming={{args.onStopStreaming}}
            />
          </:sendControl>
        </PromptLineShell>
      </div>
    </template>;
  },
});

Typeahead.test(
  'suggestions filter as you type and clicking one sends it directly',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const editor = await findRichEditor(canvasElement);

    await userEvent.click(editor);
    await userEvent.keyboard('eclipse');

    await waitFor(() => expect(canvas.getAllByRole('option')).toHaveLength(2));
    await userEvent.click(
      canvas.getByRole('option', { name: /next solar eclipse/ }),
    );
    await expect(args.onItemSend).toHaveBeenCalledWith(
      'When is the next solar eclipse?',
    );
    await expect(args.onItemSelected).not.toHaveBeenCalled();
  },
);

export const TypeaheadInsert = Typeahead.extend({
  name: 'Typeahead (insert into editor)',
  args: {
    disableDirectSend: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          'With `disableDirectSend: true` on the autocomplete config, picking a suggestion inserts it into the editor (`@onItemSelected`) instead of sending it (`@onItemSend`). It replaces the text after the last mention or command chip, so the chips stay.',
      },
    },
  },
});

TypeaheadInsert.test(
  'picking a suggestion inserts it into the editor',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const editor = await findRichEditor(canvasElement);

    await userEvent.click(editor);
    await userEvent.keyboard('spring');

    await userEvent.click(
      await canvas.findByRole('option', { name: /start of Spring/ }),
    );
    await expect(args.onItemSelected).toHaveBeenCalledWith(
      expect.objectContaining({ id: 'ta-4' }),
    );
    await expect(args.onItemSend).not.toHaveBeenCalled();
    await waitFor(() =>
      expect(tiptapEditor(editor).getText()).toContain(
        'When is the start of Spring?',
      ),
    );
  },
);

const CUSTOM_TOKENS_DOC: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        {
          type: 'command',
          attrs: { id: 'c1', label: 'summarize', trigger: '/' },
        },
        { type: 'text', text: ' the feedback from ' },
        { type: 'mention', attrs: { id: 'u1', label: 'Jane Smith' } },
        { type: 'text', text: ' ' },
      ],
    },
  ],
};

export const CustomTokens = meta.story({
  name: 'Custom tokens',
  parameters: {
    docs: {
      description: {
        story:
          "`<:renderCustomToken>` draws the mention and command chips in the editor. It yields the chip's item and its kind, and `<Default />` for the chips to leave as they are. `UserMessageContent`'s `<:node>` does the same for the sent message.",
      },
    },
  },
  render: (args) => {
    const state = new Composer(args);
    const mention = mentionConfig(args);
    const command = commandConfig(args);
    const extensions = buildCarbonExtensions({ mention, command });

    const onReady = (api: PromptLineApi) => {
      state.onReady(api);
      void api
        .ensureEditor()
        .then((editor) =>
          editor.commands.setContent(CUSTOM_TOKENS_DOC, { emitUpdate: true }),
        );
    };

    return <template>
      <div
        class="ai-chat-prompt-line-story__wrapper ai-chat-prompt-line-story__wrapper--autocomplete"
      >
        <PromptLineShell @rounded={{args.rounded}} @disabled={{args.disabled}}>
          <:autocompleteContent>
            <PromptLineAutocomplete
              @promptLine={{state.api}}
              @mention={{mention}}
              @command={{command}}
              @attached={{args.attached}}
              @onItemSelected={{args.onItemSelected}}
            />
          </:autocompleteContent>
          <:editor>
            <PromptLine
              @content={{state.content}}
              @placeholder={{args.placeholder}}
              @disabled={{args.disabled}}
              @rich={{true}}
              @extensions={{extensions}}
              @onChange={{state.onChange}}
              @onSendIntent={{state.onSendIntent}}
              @onReady={{onReady}}
            >
              <:renderCustomToken as |item Default type|>
                {{~#if (eq type "mention")~}}
                  <span class="ai-chat-prompt-line-story__person">
                    {{~! no whitespace around the name ~}}
                    <Person />{{item.label~}}
                  </span>
                {{~else~}}
                  <Default />
                {{~/if~}}
              </:renderCustomToken>
            </PromptLine>
          </:editor>
          <:sendControl>
            <InputSendControl
              @hasValidInput={{state.hasValidInput}}
              @disabled={{args.disabled}}
              @onSend={{state.send}}
            />
          </:sendControl>
        </PromptLineShell>
      </div>
    </template>;
  },
});

CustomTokens.test(
  'a picked mention gets the block, a command keeps its chip',
  async ({ canvas, canvasElement, userEvent }) => {
    const editor = await findRichEditor(canvasElement);

    await waitFor(() =>
      expect(
        editor.querySelectorAll('.ai-chat-prompt-line-story__person'),
      ).toHaveLength(1),
    );
    await userEvent.click(editor);
    await userEvent.keyboard('@ali');
    await userEvent.click(
      await canvas.findByRole('option', { name: /Alice Park/ }),
    );
    await waitFor(() =>
      expect(
        [...editor.querySelectorAll('.ai-chat-prompt-line-story__person')].map(
          (chip) => chip.textContent,
        ),
      ).toEqual(['Jane Smith', 'Alice Park']),
    );
    await expect(
      editor.querySelector('[data-token-type="command"]'),
    ).toHaveTextContent('/summarize');
  },
);

// docs-app's first demo: a bare PromptLine (no shell).
export const Standalone = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A bare `PromptLine`, outside any shell. Press Enter to send (Shift+Enter inserts a newline instead).',
      },
    },
  },
  render: (args) => {
    const state = new Composer(args);

    return <template>
      <p class="ai-chat-prompt-line-story__spaced">Last sent:
        {{state.lastSent}}</p>
      <PromptLine
        @content={{state.content}}
        @placeholder={{args.placeholder}}
        @disabled={{args.disabled}}
        @onChange={{state.onChange}}
        @onSendIntent={{state.onSendIntent}}
      />
    </template>;
  },
});

Standalone.test(
  'Enter reports a send intent',
  async ({ canvas, userEvent, args }) => {
    const textbox = canvas.getByRole('textbox', { name: 'Message' });

    await userEvent.type(textbox, 'Ping{Enter}');

    await expect(args.onSendIntent).toHaveBeenCalledTimes(1);
    await expect(canvas.getByText('Last sent: Ping')).toBeVisible();
    await expect(textbox).toHaveValue('');
  },
);

/** Host state for the Rich mode story. */
class RichComposer extends Composer {
  @tracked rich = false;

  enableRich = () => {
    this.rich = true;
  };

  undo = () => {
    this.api?.undo();
  };
}

// docs-app's "Rich (Tiptap) editing mode" demo.
export const RichMode = meta.story({
  name: 'Rich mode',
  parameters: {
    docs: {
      description: {
        story:
          'Setting `@rich={{true}}` upgrades the textarea to a Tiptap-backed contenteditable surface — useful when a host wants to compose its own `@extensions` (e.g. formatting marks) on top of the same Enter-to-send keymap. The upgrade is sticky and lossless (text, caret and focus carry over). `@onReady` hands back an imperative API (`getEditor`, `ensureEditor`, `undo`/`redo`, `insertContent`, …) that works the same in either mode.',
      },
    },
  },
  render: (args) => {
    const state = new RichComposer(args);

    return <template>
      <div class="ai-chat-prompt-line-story__controls">
        <Button
          @kind="secondary"
          @size="sm"
          @disabled={{state.rich}}
          {{on "click" state.enableRich}}
        >
          Switch to rich editing
        </Button>
        <Button @kind="secondary" @size="sm" {{on "click" state.undo}}>
          Undo
        </Button>
      </div>
      <PromptLine
        @content={{state.content}}
        @placeholder={{args.placeholder}}
        @disabled={{args.disabled}}
        @rich={{state.rich}}
        @onChange={{state.onChange}}
        @onSendIntent={{state.onSendIntent}}
        @onReady={{state.onReady}}
      />
    </template>;
  },
});

RichMode.test(
  'upgrades to the rich editor in place and undo works through the API',
  async ({ canvas, canvasElement, userEvent, args }) => {
    const textarea = canvas.getByRole('textbox', { name: 'Message' });

    await userEvent.type(textarea, 'kept');

    await userEvent.click(
      canvas.getByRole('button', { name: 'Switch to rich editing' }),
    );
    const editor = await findRichEditor(canvasElement);

    await expect(textarea).not.toBeInTheDocument();
    // The text typed into the textarea carried over.
    await expect(editor).toHaveTextContent('kept');

    await userEvent.click(editor);
    await userEvent.keyboard(' more');
    await waitFor(() =>
      expect(args.onChange).toHaveBeenLastCalledWith(
        'kept more',
        expect.objectContaining({ type: 'doc' }),
      ),
    );

    await userEvent.click(canvas.getByRole('button', { name: 'Undo' }));
    await waitFor(() => expect(editor).toHaveTextContent(/^kept$/));
  },
);

// docs-app's "Mention, command, autocomplete, and starter triggers" demo:
// all three trigger types on one editor.
export const AllTriggers = meta.story({
  name: 'All triggers',
  parameters: {
    docs: {
      description: {
        story:
          'Mention, command and starter extensions on one editor. Focus the field while empty to see the starter prompts, then start typing `@`/`/` to switch to mention/command — the live proof that `PromptLineAutocomplete` reconciles the extensions\u2019 concurrent trigger events.',
      },
    },
  },
  render: (args) => {
    const state = new Composer(args);
    const mention = mentionConfig(args);
    const command = commandConfig(args);
    const starters: StartersConfig = { items: STARTER_ITEMS };
    const extensions = buildCarbonExtensions({ mention, command, starters });

    return <template>
      <div>
        <PromptLine
          @content={{state.content}}
          @placeholder="Type @ to mention someone, / for a command, or focus while empty for starters..."
          @disabled={{args.disabled}}
          @rich={{true}}
          @extensions={{extensions}}
          @onChange={{state.onChange}}
          @onSendIntent={{state.onSendIntent}}
          @onReady={{state.onReady}}
        />
        <PromptLineAutocomplete
          @promptLine={{state.api}}
          @mention={{mention}}
          @command={{command}}
          @starters={{starters}}
          @onItemSelected={{args.onItemSelected}}
          @onItemSend={{args.onItemSend}}
        />
      </div>
    </template>;
  },
});

AllTriggers.test(
  'starters on focus switch to the mention list after typing @',
  async ({ canvas, canvasElement, userEvent }) => {
    const editor = await findRichEditor(canvasElement);

    await userEvent.click(editor);
    await canvas.findByRole('option', {
      name: /Generate a chart for key metrics/,
    });

    await userEvent.keyboard('@');
    await canvas.findByRole('option', { name: /Jane Smith/ });
    await expect(
      canvas.queryByRole('option', { name: /Generate a chart/ }),
    ).toBe(null);
  },
);
