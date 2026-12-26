import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  fillIn,
  find,
  findAll,
  render,
  settled,
  triggerKeyEvent,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import PromptLine from '#src/components/ai-chat/prompt-line.gts';
import { resetRichRuntimeForTests } from '#src/components/ai-chat/-prompt-line/rich-loader.ts';
import {
  buildCarbonExtensions,
  carbonAutocomplete,
  carbonCommand,
  carbonMention,
  carbonStarterTrigger,
  isHostOrigin,
  setHostOriginMeta,
} from '#src/ai-chat/prompt-line.ts';
import { closeHistory } from '@tiptap/pm/history';
import { Plugin } from '@tiptap/pm/state';
import { Extension } from '@tiptap/core';
import { waitForAnimationFrame } from '../../helpers';

import type { JSONContent } from '@tiptap/core';
import type { PromptLineApi } from '#src/components/ai-chat/prompt-line.gts';
import type {
  SuggestionItem,
  TriggerChangeEventDetail,
} from '#src/ai-chat/prompt-line.ts';

module(
  'Integration | Component | ai-chat/PromptLine mention/autocomplete/starter extensions',
  (hooks) => {
    setupRenderingTest(hooks);

    hooks.afterEach(() => {
      resetRichRuntimeForTests();
    });

    const PEOPLE: SuggestionItem[] = [
      { id: '1', label: 'Alice' },
      { id: '2', label: 'Bob' },
    ];

    test('smoke: build-extensions.ts assembles exactly the requested extensions', function (assert) {
      assert.strictEqual(buildCarbonExtensions({}).length, 0);
      assert.strictEqual(
        buildCarbonExtensions({ mention: { trigger: '@', items: PEOPLE } })
          .length,
        1,
      );
      assert.strictEqual(
        buildCarbonExtensions({
          mention: { trigger: '@', items: PEOPLE },
          command: { trigger: '/', items: PEOPLE },
          autocomplete: { items: PEOPLE },
          starters: { items: PEOPLE },
        }).length,
        4,
      );
    });

    test('typing "@" opens a mention trigger and dispatches cds-aichat-trigger-change', async function (assert) {
      const events: (TriggerChangeEventDetail | null)[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const onTriggerChange = (event: Event) =>
        events.push(
          (event as CustomEvent<TriggerChangeEventDetail | null>).detail,
        );
      const extensions = buildCarbonExtensions({
        mention: { trigger: '@', items: PEOPLE },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            {{on "cds-aichat-trigger-change" onTriggerChange}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();

      assert.strictEqual(events.length, 1);
      assert.strictEqual(events[0]?.type, 'mention');
      assert.strictEqual(events[0]?.query, '');
    });

    test('api.selectSuggestion() inserts a mention chip (no trigger prefix) and calls onSelect', async function (assert) {
      const selected: SuggestionItem[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        mention: {
          trigger: '@',
          items: PEOPLE,
          onSelect: (item) => selected.push(item),
        },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();

      assert.true(api.selectSuggestion(PEOPLE[0]!));
      await settled();

      assert
        .dom('.cds-aichat--token[data-token-type="mention"]')
        .hasText('Alice')
        .hasAttribute('data-token-context', 'composer')
        .hasAttribute('contenteditable', 'false');
      assert.deepEqual(
        selected.map((item) => item.id),
        ['1'],
      );
    });

    test('a command chip is prefixed with its trigger by default; a mention chip is not', async function (assert) {
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        mention: { trigger: '@', items: PEOPLE },
        command: { trigger: '/', items: [{ id: 'c1', label: 'summarize' }] },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();
      api.selectSuggestion(PEOPLE[0]!);
      await settled();
      assert
        .dom('.cds-aichat--token[data-token-type="mention"]')
        .hasText('Alice');

      api.getEditor()!.commands.insertContent(' /');
      await settled();
      api.selectSuggestion({ id: 'c1', label: 'summarize' });
      await settled();
      assert
        .dom('.cds-aichat--token[data-token-type="command"]')
        .hasText('/summarize');
    });

    module('the document', () => {
      const mention = { trigger: '@', items: PEOPLE };
      const MESSAGE: JSONContent = {
        type: 'doc',
        content: [
          {
            type: 'paragraph',
            content: [
              { type: 'text', text: 'Ask ' },
              { type: 'mention', attrs: { id: '1', label: 'Alice' } },
              { type: 'text', text: ' today' },
            ],
          },
        ],
      };

      class State {
        @tracked content: string | JSONContent | undefined;
        @tracked extensions = buildCarbonExtensions({ mention });
        @tracked placeholder = 'Message';
        changes: [string, JSONContent][] = [];
        api!: PromptLineApi;
        onReady = (api: PromptLineApi) => (this.api = api);
        onChange = (value: string, document: JSONContent) => {
          this.changes.push([value, document]);
          this.content = document;
        };
      }

      async function renderPromptLine(state: State) {
        await render(
          <template>
            <PromptLine
              @rich={{true}}
              @content={{state.content}}
              @placeholder={{state.placeholder}}
              @extensions={{state.extensions}}
              @onChange={{state.onChange}}
              @onReady={{state.onReady}}
            />
          </template>,
        );
        await state.api.ensureEditor();
        await settled();
      }

      test('@onChange reports the document, with its chips', async function (assert) {
        const state = new State();

        await renderPromptLine(state);
        state.api.getEditor()!.commands.insertContent('Ask @');
        await settled();
        state.api.selectSuggestion(PEOPLE[0]!);
        await settled();

        const [value, document] = state.changes.at(-1)!;

        assert.true(value.startsWith('Ask Alice'));
        assert.deepEqual(
          document.content?.[0]?.content?.map(({ type }) => type).slice(0, 2),
          ['text', 'mention'],
        );
        assert
          .dom('.cds-aichat-prompt-line .cds-aichat--token')
          .exists({ count: 1 }, 'handing it back as @content keeps the chip');
      });

      test('a textarea reports a document too', async function (assert) {
        const state = new State();

        await render(
          <template><PromptLine @onChange={{state.onChange}} /></template>,
        );
        await fillIn('textarea', 'one\ntwo');

        assert.deepEqual(state.changes, [
          [
            'one\ntwo',
            {
              type: 'doc',
              content: [
                { type: 'paragraph', content: [{ type: 'text', text: 'one' }] },
                { type: 'paragraph', content: [{ type: 'text', text: 'two' }] },
              ],
            },
          ],
        ]);
      });

      test('@content takes a document, at first and when it changes', async function (assert) {
        const state = new State();

        state.content = MESSAGE;
        await renderPromptLine(state);

        assert.strictEqual(state.api.getValue(), 'Ask Alice today');
        assert.dom('.cds-aichat--token').hasText('Alice');

        state.content = 'Plain';
        await settled();

        assert.strictEqual(state.api.getValue(), 'Plain');
        assert.dom('.cds-aichat--token').doesNotExist();

        state.content = MESSAGE;
        await settled();

        assert.dom('.cds-aichat--token').hasText('Alice');
        assert.deepEqual(state.changes, [], '@onChange is for typing');
      });

      test('a document the editor already holds leaves the caret alone', async function (assert) {
        const state = new State();

        state.content = MESSAGE;
        await renderPromptLine(state);
        state.api.setTextSelection(3);
        state.content = structuredClone(MESSAGE);
        state.placeholder = 'Another placeholder';
        await settled();

        assert.strictEqual(state.api.getEditor()!.state.selection.from, 3);
      });

      test('the caret stays where it is as the editor turns rich', async function (assert) {
        const state = new State();

        // An app without types may have null here.
        state.content = null as unknown as undefined;

        await render(
          <template>
            <PromptLine
              @content={{state.content}}
              @extensions={{state.extensions}}
              @onChange={{state.onChange}}
              @onReady={{state.onReady}}
            />
          </template>,
        );
        await fillIn('textarea', 'one\ntwo three');
        (find('textarea') as HTMLTextAreaElement).setSelectionRange(5, 7);
        await state.api.ensureEditor();

        const { doc, selection } = state.api.getEditor()!.state;

        assert.strictEqual(doc.textBetween(selection.from, selection.to), 'wo');
      });

      test('the caret goes after a chip it was inside as text', async function (assert) {
        const state = new State();

        state.content = MESSAGE;

        await render(
          <template>
            <PromptLine
              @content={{state.content}}
              @extensions={{state.extensions}}
              @onReady={{state.onReady}}
            />
          </template>,
        );
        assert.dom('textarea').hasValue('Ask Alice today');

        (find('textarea') as HTMLTextAreaElement).setSelectionRange(6, 6);
        await state.api.ensureEditor();

        assert.dom('.cds-aichat--token').hasText('Alice');
        assert.strictEqual(state.api.getEditor()!.state.selection.from, 6);
      });

      test('a new @extensions keeps the chips, or their text when it has no mentions', async function (assert) {
        const state = new State();

        state.content = MESSAGE;
        await renderPromptLine(state);
        const editor = state.api.getEditor();

        state.extensions = buildCarbonExtensions({ mention });
        await settled();

        assert.notStrictEqual(state.api.getEditor(), editor);
        assert.dom('.cds-aichat--token').exists({ count: 1 }).hasText('Alice');

        // After "to", in " today".
        state.api.setTextSelection(9);
        state.extensions = [];
        await settled();

        assert.dom('.cds-aichat--token').doesNotExist();
        assert.strictEqual(state.api.getValue(), 'Ask Alice today');
        assert.strictEqual(
          state.api.getEditor()!.state.selection.from,
          13,
          'the caret is still after "to"',
        );
      });

      test('a new @extensions without commands keeps the mentions', async function (assert) {
        const state = new State();

        state.extensions = buildCarbonExtensions({
          mention,
          command: { trigger: '/', items: PEOPLE },
        });
        state.content = {
          type: 'doc',
          content: [
            {
              type: 'paragraph',
              content: [
                { type: 'command', attrs: { id: '2', label: 'ask' } },
                { type: 'text', text: ' ' },
                { type: 'mention', attrs: { id: '1', label: 'Alice' } },
              ],
            },
          ],
        };
        await renderPromptLine(state);
        assert.dom('.cds-aichat--token').exists({ count: 2 });

        state.extensions = buildCarbonExtensions({ mention });
        await settled();

        assert.dom('.cds-aichat--token').exists({ count: 1 }).hasText('Alice');
        assert.strictEqual(state.api.getValue(), 'ask Alice');
      });

      test('api.insertContent() takes nodes', async function (assert) {
        const state = new State();

        await renderPromptLine(state);
        state.api.insertContent({
          type: 'mention',
          attrs: { id: '2', label: 'Bob' },
        });
        await settled();

        assert.dom('.cds-aichat--token').hasText('Bob');

        state.api.clearContent();
        state.extensions = [];
        await settled();
        state.api.insertContent('one two');
        state.api.setTextSelection({ from: 1, to: 4 });
        state.api.insertContent({
          type: 'mention',
          attrs: { id: '2', label: 'Bob' },
        });

        assert.strictEqual(
          state.api.getValue(),
          'Bob two',
          'its text, when the editor has no mentions',
        );
      });
    });

    test('api.dismissSuggestion() closes the trigger without inserting anything', async function (assert) {
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        mention: { trigger: '@', items: PEOPLE },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();

      assert.true(api.dismissSuggestion());
      await settled();

      assert.dom('.cds-aichat--token').doesNotExist();
      // Nothing is active anymore, so a second dismiss/select is a no-op.
      assert.false(api.dismissSuggestion());
      assert.false(api.selectSuggestion(PEOPLE[0]!));
    });

    test('plain Enter alone does not send, and does not corrupt/exit an active mention trigger', async function (assert) {
      let sent = 0;
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const onSendIntent = () => sent++;
      const extensions = buildCarbonExtensions({
        mention: { trigger: '@', items: PEOPLE },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            @onSendIntent={{onSendIntent}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();

      await triggerKeyEvent(
        '.cds-aichat-prompt-line__pm-content',
        'keydown',
        'Enter',
      );

      assert.strictEqual(
        sent,
        0,
        'Enter is withheld from sending while a trigger is open',
      );
      assert.strictEqual(
        api.getValue(),
        '@',
        'the untrapped Enter did not fall through to a default paragraph split/newline',
      );
      assert.true(
        api.selectSuggestion(PEOPLE[0]!),
        'the trigger is still active after Enter — selecting an item still completes it',
      );
    });

    test('Mod-Enter alone does not send, and does not corrupt/exit an active mention trigger', async function (assert) {
      let sent = 0;
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const onSendIntent = () => sent++;
      const extensions = buildCarbonExtensions({
        mention: { trigger: '@', items: PEOPLE },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            @onSendIntent={{onSendIntent}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();

      // `Mod-Enter` resolves via prosemirror-keymap's own platform detection to
      // exactly `Meta` on Mac and `Ctrl` elsewhere - an exact modifier-set match
      // is required, so the "other" modifier alone would never fire the binding.
      const isMac = /Mac|iP(hone|[oa]d)/.test(navigator.platform);

      await triggerKeyEvent(
        '.cds-aichat-prompt-line__pm-content',
        'keydown',
        'Enter',
        isMac ? { metaKey: true } : { ctrlKey: true },
      );

      assert.strictEqual(
        sent,
        0,
        'Mod-Enter is withheld from sending while a trigger is open',
      );
      assert.strictEqual(
        api.getValue(),
        '@',
        "the untrapped Mod-Enter did not fall through to HardBreakNode's own Mod-Enter -> setHardBreak() binding",
      );
      assert.true(
        api.selectSuggestion(PEOPLE[0]!),
        'the trigger is still active after Mod-Enter — selecting an item still completes it',
      );
    });

    test('Backspace on a command chip gives its own trigger back', async function (assert) {
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        command: { trigger: '/', items: [{ id: 'sum', label: 'summarize' }] },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      const editor = await api.ensureEditor();

      editor.commands.insertContent('/');
      await settled();
      api.selectSuggestion({ id: 'sum', label: 'summarize' });
      await settled();

      // Remove the space after the chip, then Backspace into the chip.
      const end = editor.state.selection.from;

      editor.commands.deleteRange({ from: end - 1, to: end });
      await settled();
      await triggerKeyEvent(
        '.cds-aichat-prompt-line__pm-content',
        'keydown',
        'Backspace',
      );

      assert.strictEqual(api.getValue(), '/');
    });

    test('plain Enter sends while only autocomplete is active', async function (assert) {
      const sends: string[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const onSendIntent = () => sends.push(api.getValue());
      const extensions = buildCarbonExtensions({
        autocomplete: { items: [] },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            @onSendIntent={{onSendIntent}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('hello');
      await settled();
      await triggerKeyEvent(
        '.cds-aichat-prompt-line__pm-content',
        'keydown',
        'Enter',
      );

      assert.deepEqual(sends, ['hello']);
    });

    test('deleting an inserted mention chip via a user edit fires onRemove; clearContent()/a controlled @content change do not', async function (assert) {
      const removed: SuggestionItem[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        mention: {
          trigger: '@',
          items: PEOPLE,
          onRemove: (item) => removed.push(item),
        },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();
      api.selectSuggestion(PEOPLE[0]!);
      await settled();
      assert.dom('.cds-aichat--token').exists({ count: 1 });

      // A real user-edit deletion (a plain command chain, no host-origin tag).
      const editor = api.getEditor()!;

      editor.chain().focus().deleteRange({ from: 1, to: 2 }).run();
      await settled();

      assert.dom('.cds-aichat--token').doesNotExist();
      assert.deepEqual(
        removed.map((item) => item.id),
        ['1'],
        'a real user deletion fires onRemove',
      );
    });

    test('a host-driven clearContent() removes a chip without firing onRemove', async function (assert) {
      const removed: SuggestionItem[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        mention: {
          trigger: '@',
          items: PEOPLE,
          onRemove: (item) => removed.push(item),
        },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();
      api.selectSuggestion(PEOPLE[0]!);
      await settled();

      api.clearContent();
      await settled();

      assert.dom('.cds-aichat--token').doesNotExist();
      assert.strictEqual(
        removed.length,
        0,
        'a host-driven clearContent() is host-origin, not a user edit',
      );
    });

    test('undo brings back a deleted chip and fires onSelect with the item rebuilt from it; redo removes it again', async function (assert) {
      const events: string[] = [];
      const selected: SuggestionItem[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const alice = {
        id: '1',
        label: 'Alice',
        description: 'Admin',
        role: 'a',
      };
      const extensions = buildCarbonExtensions({
        mention: {
          trigger: '@',
          items: [alice],
          onSelect: (item) => {
            events.push(`select ${item.id}`);
            selected.push(item);
          },
          onRemove: (item) => events.push(`remove ${item.id}`),
        },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      const editor = api.getEditor()!;

      editor.commands.insertContent('@');
      await settled();
      api.selectSuggestion(alice);
      await settled();
      // The pick and the delete are separate undo steps, as a user's are.
      editor.view.dispatch(closeHistory(editor.state.tr));
      editor.chain().focus().deleteRange({ from: 1, to: 2 }).run();
      await settled();
      editor.commands.undo();
      await settled();

      const rebuilt = { id: '1', label: 'Alice', value: 'Alice', role: 'a' };

      assert.dom('.cds-aichat--token').exists({ count: 1 });
      assert.deepEqual(events, ['select 1', 'remove 1', 'select 1']);
      assert.deepEqual(
        selected[0] as unknown,
        rebuilt,
        'a pick gets the item rebuilt from the chip, without the presentation-only fields',
      );
      assert.deepEqual(selected[1] as unknown, rebuilt);

      editor.commands.redo();
      await settled();
      assert.dom('.cds-aichat--token').doesNotExist();
      assert.deepEqual(events, [
        'select 1',
        'remove 1',
        'select 1',
        'remove 1',
      ]);
    });

    test('a chip with the id of another is its own, and replacing one with new data fires onRemove, then onSelect', async function (assert) {
      const events: string[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const version = (item: SuggestionItem) =>
        String((item as unknown as { version: number }).version);
      const extensions = buildCarbonExtensions({
        mention: {
          trigger: '@',
          items: PEOPLE,
          onSelect: (item) => events.push(`select ${version(item)}`),
          onRemove: (item) => events.push(`remove ${version(item)}`),
        },
      });
      const chip = (n: number) => ({
        type: 'mention',
        attrs: {
          id: '1',
          label: 'Alice',
          value: 'Alice',
          data: { version: n },
        },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      const editor = api.getEditor()!;

      editor.commands.insertContent(chip(1));
      editor.commands.insertContentAt(1, chip(2));
      await settled();
      assert.deepEqual(events, ['select 1', 'select 2']);

      editor.commands.insertContentAt({ from: 1, to: 2 }, chip(3));
      await settled();
      assert.dom('.cds-aichat--token').exists({ count: 2 });
      assert.deepEqual(events, [
        'select 1',
        'select 2',
        'remove 2',
        'select 3',
      ]);
    });

    test('a chip a host-origin transaction inserts does not fire onSelect', async function (assert) {
      const selected: SuggestionItem[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        mention: {
          trigger: '@',
          items: PEOPLE,
          onSelect: (item) => selected.push(item),
        },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      const editor = api.getEditor()!;
      const node = editor.schema.nodes['mention']!.create({
        id: '1',
        label: 'Alice',
        value: 'Alice',
      });

      editor.view.dispatch(setHostOriginMeta(editor.state.tr.insert(1, node)));
      await settled();

      assert.dom('.cds-aichat--token').exists({ count: 1 });
      assert.strictEqual(selected.length, 0);
    });

    test('what another plugin appends to a host-origin change is host-origin too', async function (assert) {
      const removed: SuggestionItem[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      // Types an "x" after each host-origin change, as an extension that
      // appends to a change (TrailingNode, a character limit) might.
      const appender = Extension.create({
        name: 'appender',
        addProseMirrorPlugins() {
          return [
            new Plugin({
              appendTransaction: (transactions, _old, state) =>
                transactions.some(isHostOrigin)
                  ? state.tr.insertText('x', 1)
                  : null,
            }),
          ];
        },
      });
      const extensions = [
        ...buildCarbonExtensions({
          mention: {
            trigger: '@',
            items: PEOPLE,
            onRemove: (item) => removed.push(item),
          },
        }),
        appender,
      ];

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('@');
      await settled();
      api.selectSuggestion(PEOPLE[0]!);
      await settled();
      api.clearContent();
      await settled();

      assert.strictEqual(api.getEditor()!.getText(), 'x');
      assert.strictEqual(removed.length, 0);
    });

    test('typing plain text opens autocomplete, which stands down while a mention trigger is active', async function (assert) {
      const events: (TriggerChangeEventDetail | null)[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const onTriggerChange = (event: Event) =>
        events.push(
          (event as CustomEvent<TriggerChangeEventDetail | null>).detail,
        );
      const extensions = buildCarbonExtensions({
        mention: { trigger: '@', items: PEOPLE },
        autocomplete: { items: [{ id: 'w1', label: 'widget' }] },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            {{on "cds-aichat-trigger-change" onTriggerChange}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('wid');
      await settled();
      assert.strictEqual(events.at(-1)?.type, 'autocomplete');

      api.getEditor()!.commands.insertContent(' @');
      await settled();
      // Mention's and autocomplete's Suggestion plugins are independent and
      // both react to the same transaction — per trigger-utils.ts's own
      // "concurrent transitions" doc comment, a consumer sees a sequence of
      // detail values (autocomplete's own exit dispatches `null` after
      // finding its own match now excluded), not necessarily 'mention' as the
      // literal last one. What actually matters for "stands down" is that
      // autocomplete never reports its own match for the `@`-prefixed word.
      assert.true(
        events.some((detail) => detail?.type === 'mention'),
        'the mention trigger opened',
      );
      assert.false(
        events.some(
          (detail) =>
            detail?.type === 'autocomplete' && detail.query.startsWith('@'),
        ),
        'autocomplete never reports a match once the query starts with the excluded mention trigger char',
      );
    });

    test('carbonAutocomplete takes the triggers to stand down for, as upstream', async function (assert) {
      const queries: string[] = [];
      const picked: SuggestionItem[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);

      const onTriggerChange = (event: Event) => {
        const { detail } =
          event as CustomEvent<TriggerChangeEventDetail | null>;

        if (detail) {
          queries.push(detail.query);
        }
      };

      const extensions = [
        carbonAutocomplete([{ char: '#', position: 'anywhere' }], {
          onSelect: (item) => picked.push(item),
        }),
      ];

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            {{on "cds-aichat-trigger-change" onTriggerChange}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('#wid');
      await settled();
      assert.deepEqual(queries, []);

      api.clearContent();
      api.getEditor()!.commands.insertContent('wid');
      await settled();
      assert.deepEqual(queries, ['wid']);

      api.selectSuggestion({ id: 'w1', label: 'widget' });
      await settled();
      assert.strictEqual(api.getValue(), 'widget');
      assert.deepEqual(
        picked.map(({ id }) => id),
        ['w1'],
      );
    });

    test('carbonAutocomplete selection inserts plain text, not a token chip', async function (assert) {
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        autocomplete: {
          items: [{ id: 'w1', label: 'widget', value: 'widget-value' }],
        },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      await api.ensureEditor();

      api.getEditor()!.commands.insertContent('wid');
      await settled();
      api.selectSuggestion({
        id: 'w1',
        label: 'widget',
        value: 'widget-value',
      });
      await settled();

      assert.dom('.cds-aichat--token').doesNotExist();
      assert.strictEqual(api.getValue(), 'widget-value');
    });

    test('carbonStarterTrigger emits type "starter" only while the editor is empty and focused', async function (assert) {
      const events: (TriggerChangeEventDetail | null)[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const onTriggerChange = (event: Event) =>
        events.push(
          (event as CustomEvent<TriggerChangeEventDetail | null>).detail,
        );
      const extensions = buildCarbonExtensions({
        starters: { items: [{ id: 's1', label: 'Get started' }] },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            {{on "cds-aichat-trigger-change" onTriggerChange}}
          />
        </template>,
      );
      await api.ensureEditor();
      // Tiptap's focus() command defers the real DOM focus() call to a
      // requestAnimationFrame callback, and carbonStarterTrigger's onFocus
      // hook only runs once that real DOM focus event actually fires.
      api.focus();
      await waitForAnimationFrame();

      assert.strictEqual(events.at(-1)?.type, 'starter');

      api.getEditor()!.commands.insertContent('hello');
      await settled();

      assert.strictEqual(
        events.at(-1),
        null,
        'typing dismisses the starter list',
      );
    });

    test('an empty starters config never emits a starter trigger', async function (assert) {
      const events: (TriggerChangeEventDetail | null)[] = [];
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const onTriggerChange = (event: Event) =>
        events.push(
          (event as CustomEvent<TriggerChangeEventDetail | null>).detail,
        );
      const extensions = buildCarbonExtensions({ starters: { items: [] } });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
            {{on "cds-aichat-trigger-change" onTriggerChange}}
          />
        </template>,
      );
      await api.ensureEditor();
      api.focus();
      await waitForAnimationFrame();

      assert.strictEqual(events.length, 0);
    });

    test('renderCustomToken draws the chips, as long as they are in the editor', async function (assert) {
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const status = tracked('away');
      const shown = tracked(true);

      interface Person extends SuggestionItem {
        team: string;
      }

      const describe = (item: SuggestionItem, now: string) =>
        `${item.label} of ${(item as Person).team}, ${now}`;
      const configs = {
        mention: { trigger: '@', items: PEOPLE },
        command: { trigger: '/', items: [{ id: 'sum', label: 'summarize' }] },
      };
      const extensions = tracked(buildCarbonExtensions(configs));

      await render(
        <template>
          {{#if shown.value}}
            <PromptLine
              @rich={{true}}
              @extensions={{extensions.value}}
              @onReady={{onReady}}
            >
              <:renderCustomToken as |item Default type|>
                {{~#if (eq type "mention")~}}
                  <b data-test-person>{{describe item status.value}}</b>
                {{~else~}}
                  <Default />
                {{~/if~}}
              </:renderCustomToken>
            </PromptLine>
          {{/if}}
        </template>,
      );
      const editor = await api.ensureEditor();

      const insert = async (trigger: string, item: SuggestionItem) => {
        editor.commands.insertContent(trigger);
        await settled();
        api.selectSuggestion(item);
        await settled();
      };

      const ann: Person = {
        id: '3',
        label: 'Ann',
        value: 'ann@example.com',
        description: 'Only in the list',
        team: 'Design',
      };

      await insert('@', ann);
      await insert('/', { id: 'sum', label: 'summarize' });

      const chips = () => findAll('.cds-aichat--token');

      assert.deepEqual(
        chips().map((chip) => chip.textContent),
        ['Ann of Design, away', '/summarize'],
      );
      assert.dom('b', chips()[0]).exists('the block renders inside the chip');
      assert.strictEqual(
        api.getValue(),
        'ann@example.com summarize ',
        "the text stays the chips' own",
      );

      status.value = 'online';
      await settled();
      assert.dom('[data-test-person]').hasText('Ann of Design, online');
      assert.strictEqual(chips().length, 2, 'the editor leaves it alone');

      editor.commands.deleteRange({ from: 1, to: 2 });
      await settled();
      assert.dom('[data-test-person]').doesNotExist();
      assert.deepEqual(
        chips().map((chip) => chip.textContent),
        ['/summarize'],
      );

      api.undo();
      await settled();
      assert.dom('[data-test-person]').hasText('Ann of Design, online');

      extensions.value = buildCarbonExtensions(configs);
      await settled();
      assert
        .dom('[data-test-person]')
        .exists({ count: 1 }, 'a rebuilt editor draws the chips it keeps')
        .hasText('Ann of Design, online');

      api.clearContent();
      await settled();
      assert.dom('[data-test-person]').doesNotExist();

      const rebuilt = await api.ensureEditor();

      rebuilt.commands.focus('end');
      rebuilt.commands.insertContent('@');
      await settled();
      api.selectSuggestion(ann);
      await settled();
      assert.dom('[data-test-person]').exists();

      shown.value = false;
      await settled();
      assert.dom('[data-test-person]').doesNotExist();
    });

    test('without renderCustomToken, a chip shows its text', async function (assert) {
      let api!: PromptLineApi;
      const onReady = (fn: PromptLineApi) => (api = fn);
      const extensions = buildCarbonExtensions({
        mention: { trigger: '@', items: PEOPLE, showTriggerInChip: true },
      });

      await render(
        <template>
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
        </template>,
      );
      const editor = await api.ensureEditor();

      editor.commands.insertContent('@');
      await settled();
      api.selectSuggestion(PEOPLE[0]!);
      await settled();

      assert.strictEqual(find('.cds-aichat--token')!.textContent, '@Alice');
    });

    test('carbonMention and carbonCommand are exported and usable directly, not just via buildCarbonExtensions', function (assert) {
      assert.ok(carbonMention({ trigger: '@', items: PEOPLE }));
      assert.ok(carbonCommand({ trigger: '/', items: PEOPLE }));
      assert.ok(carbonAutocomplete());
      assert.ok(carbonStarterTrigger(PEOPLE));
    });
  },
);
