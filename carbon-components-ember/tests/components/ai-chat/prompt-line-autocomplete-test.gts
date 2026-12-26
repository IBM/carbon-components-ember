import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  render,
  click,
  triggerKeyEvent,
  settled,
  find,
  findAll,
} from '@ember/test-helpers';
import PromptLine from '#src/components/ai-chat/prompt-line.gts';
import PromptLineAutocomplete from '#src/components/ai-chat/prompt-line-autocomplete.gts';
import PromptLineShell from '#src/components/ai-chat/prompt-line-shell.gts';
import { resetRichRuntimeForTests } from '#src/components/ai-chat/-prompt-line/rich-loader.ts';
import { buildCarbonExtensions } from '#src/ai-chat/prompt-line.ts';
import { waitForAnimationFrame } from '../../helpers';
import { tracked } from '@glimmer/tracking';

import type { PromptLineApi } from '#src/components/ai-chat/prompt-line.gts';
import type {
  SuggestionItem,
  TriggerChangeEventDetail,
} from '#src/ai-chat/prompt-line.ts';

module('Integration | Component | ai-chat/PromptLineAutocomplete', (hooks) => {
  setupRenderingTest(hooks);

  hooks.afterEach(() => {
    resetRichRuntimeForTests();
  });

  const PEOPLE: SuggestionItem[] = [
    { id: '1', label: 'Alice' },
    { id: '2', label: 'Bob' },
  ];

  function fakeApi(overrides: Partial<PromptLineApi> = {}): PromptLineApi {
    return {
      getEditor: () => null,
      ensureEditor: () => Promise.reject(new Error('not used in this fake')),
      getValue: () => '',
      focus: () => undefined,
      blur: () => undefined,
      hasFocus: () => false,
      clearContent: () => undefined,
      insertContent: () => undefined,
      setTextSelection: () => undefined,
      selectAll: () => undefined,
      resetHistory: () => undefined,
      undo: () => false,
      redo: () => false,
      selectSuggestion: () => false,
      dismissSuggestion: () => false,
      ...overrides,
    };
  }

  /**
   * `PromptLineAutocomplete`'s `@promptLine` is a real Ember arg, re-read on
   * every render - a bare outer-scope `let api!; const onReady = (fn) => (api = fn)`
   * (the pattern `prompt-line-mention-test.gts` uses for tests that only
   * ever read `api` from *test code*) doesn't work here, since reassigning
   * a plain untracked variable never schedules a rerender, so `{{api}}}`
   * passed as an arg stays frozen at its initial (`undefined`) value
   * forever. `tracked()` gives `onReady` a real tracked target instead.
   */
  function apiHandle() {
    const handle = tracked<PromptLineApi | undefined>(undefined);
    const onReady = (fn: PromptLineApi) => (handle.value = fn);

    return { handle, onReady };
  }

  // -----------------------------------------------------------------------
  // Reconciliation of a same-tick batch of raw `cds-aichat-trigger-change`
  // events - the load-bearing part of this component, with no upstream
  // reference (see class doc). Driven via raw event dispatch on the
  // `.cds-aichat-prompt-line-shell` container so each case is deterministic,
  // independent of real Tiptap extension timing.
  function dispatch(detail: TriggerChangeEventDetail | null) {
    const container = find('[data-test-container]')!;

    container.dispatchEvent(
      new CustomEvent<TriggerChangeEventDetail | null>(
        'cds-aichat-trigger-change',
        {
          detail,
          bubbles: true,
          composed: true,
        },
      ),
    );
  }

  // -----------------------------------------------------------------------
  module('same-tick batch reconciliation', () => {
    const api = fakeApi();
    const mentionConfig = { trigger: '@', items: PEOPLE };
    const autocompleteConfig = { items: [{ id: 'w1', label: 'widget' }] };
    const startersConfig = { items: [{ id: 's1', label: 'Get started' }] };

    async function renderWithContainer() {
      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell" data-test-container>
            <PromptLineAutocomplete
              @promptLine={{api}}
              @mention={{mentionConfig}}
              @autocomplete={{autocompleteConfig}}
              @starters={{startersConfig}}
            />
          </div>
        </template>,
      );
    }

    test('[starter, mention, null] resolves to mention (the documented race)', async function (assert) {
      await renderWithContainer();

      dispatch({ type: 'starter', query: '', triggerOffset: 0 });
      dispatch({ type: 'mention', query: '', triggerOffset: 0 });
      dispatch(null);
      await settled();

      assert
        .dom('.cds-aichat-autocomplete-item')
        .exists({ count: 2 }, 'mention items (Alice, Bob) are showing');
      assert.dom(findAll('.cds-aichat-autocomplete-item')[0]).hasText('Alice');
    });

    test('[null] resolves to closed', async function (assert) {
      await renderWithContainer();

      dispatch({ type: 'mention', query: '', triggerOffset: 0 });
      await settled();
      assert
        .dom('.cds-aichat-autocomplete')
        .exists('a mention trigger opened first');

      dispatch(null);
      await settled();

      assert.dom('.cds-aichat-autocomplete').doesNotExist();
    });

    test('[null(mention exit), starter] resolves to starters', async function (assert) {
      await renderWithContainer();

      dispatch(null);
      dispatch({ type: 'starter', query: '', triggerOffset: 0 });
      await settled();

      assert.dom('.cds-aichat-autocomplete-item').exists({ count: 1 });
      assert.dom('.cds-aichat-autocomplete-item').hasText('Get started');
    });

    test('[null(starter exit), autocomplete] resolves to autocomplete', async function (assert) {
      await renderWithContainer();

      dispatch(null);
      dispatch({ type: 'autocomplete', query: 'wid', triggerOffset: 0 });
      await settled();

      assert.dom('.cds-aichat-autocomplete-item').exists({ count: 1 });
      assert.dom('.cds-aichat-autocomplete-item').hasText('widget');
    });

    test('an explicit cancel (Escape) immediately closes and drops a stale queued event', async function (assert) {
      await renderWithContainer();

      dispatch({ type: 'mention', query: '', triggerOffset: 0 });
      await settled();
      assert.dom('.cds-aichat-autocomplete').exists();

      // Queue a stale re-affirmation of the same trigger, then synchronously
      // cancel before the microtask flush runs.
      dispatch({ type: 'mention', query: '', triggerOffset: 0 });
      await triggerKeyEvent('[data-test-container]', 'keydown', 'Escape');
      assert
        .dom('.cds-aichat-autocomplete')
        .doesNotExist('closes immediately, synchronously with the keydown');

      await settled();
      assert
        .dom('.cds-aichat-autocomplete')
        .doesNotExist('the stale queued event does not reopen it');
    });

    test('hovering leaves no option active and does not re-render the list', async function (assert) {
      await renderWithContainer();

      dispatch({ type: 'mention', query: '', triggerOffset: 0 });
      await settled();
      const [alice, bob] = findAll('.cds-aichat-autocomplete-item');

      assert
        .dom(alice)
        .hasAttribute(
          'aria-selected',
          'false',
          'nothing is active until the user navigates',
        );

      bob!.dispatchEvent(new MouseEvent('mouseenter'));
      await settled();

      const [aliceAfter, bobAfter] = findAll('.cds-aichat-autocomplete-item');

      assert.strictEqual(aliceAfter, alice, 'keeps the first option node');
      assert.strictEqual(bobAfter, bob, 'keeps the second option node');
      assert.dom(alice).hasAttribute('aria-selected', 'false');
      assert.dom(bob).hasAttribute('aria-selected', 'false');
    });
  });

  // -----------------------------------------------------------------------
  // Real end-to-end behavior against a live `PromptLine` + Tiptap extensions.
  // -----------------------------------------------------------------------

  module('config args', () => {
    test('a trigger resolves its items once', async function (assert) {
      const queries: string[] = [];
      const mentionConfig = {
        trigger: '@',
        items: (query: string) => {
          queries.push(query);

          return PEOPLE;
        },
      };

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell" data-test-container>
            <PromptLineAutocomplete
              @promptLine={{(fakeApi)}}
              @mention={{mentionConfig}}
            />
          </div>
        </template>,
      );
      dispatch({ type: 'mention', query: 'a', triggerOffset: 0 });
      await settled();

      assert.dom('.cds-aichat-autocomplete-item').exists({ count: 2 });
      assert.deepEqual(queries, ['a']);
    });

    test('a new config re-resolves the open list', async function (assert) {
      const mention = tracked({ trigger: '@', items: PEOPLE });

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell" data-test-container>
            <PromptLineAutocomplete
              @promptLine={{(fakeApi)}}
              @mention={{mention.value}}
            />
          </div>
        </template>,
      );
      dispatch({ type: 'mention', query: '', triggerOffset: 0 });
      await settled();
      assert.dom('.cds-aichat-autocomplete-item').exists({ count: 2 });

      mention.value = { trigger: '@', items: [{ id: '3', label: 'Carol' }] };
      await settled();

      assert.dom('.cds-aichat-autocomplete-item').exists({ count: 1 });
      assert.dom('.cds-aichat-autocomplete-item').hasText('Carol');
    });
  });

  test('the list rounds its bottom corners only when @attached is false', async function (assert) {
    const attached = tracked<boolean | undefined>(undefined);
    const mentionConfig = { trigger: '@', items: PEOPLE };

    const bottomCorners = (selector: string) => {
      const style = getComputedStyle(find(selector)!);

      return [style.borderEndStartRadius, style.borderEndEndRadius];
    };

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell" data-test-container>
          <PromptLineAutocomplete
            @promptLine={{(fakeApi)}}
            @mention={{mentionConfig}}
            @attached={{attached.value}}
          />
        </div>
      </template>,
    );
    dispatch({ type: 'mention', query: '', triggerOffset: 0 });
    await settled();

    assert.deepEqual(bottomCorners('.cds-aichat-autocomplete'), ['0px', '0px']);
    assert.deepEqual(
      bottomCorners('.cds-aichat-autocomplete-item--last'),
      ['0px', '0px'],
      'the last item follows the list',
    );

    attached.value = false;
    await settled();

    assert.deepEqual(bottomCorners('.cds-aichat-autocomplete'), ['8px', '8px']);
    assert.deepEqual(bottomCorners('.cds-aichat-autocomplete-item--last'), [
      '8px',
      '8px',
    ]);

    attached.value = true;
    await settled();

    assert.deepEqual(bottomCorners('.cds-aichat-autocomplete'), ['0px', '0px']);
  });

  test('live repro: focusing empty (starters) then typing "@" (mention) ends up showing mention, not closed', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const mentionConfig = { trigger: '@', items: PEOPLE };
    const startersConfig = { items: [{ id: 's1', label: 'Get started' }] };
    const extensions = buildCarbonExtensions({
      mention: mentionConfig,
      starters: startersConfig,
    });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @mention={{mentionConfig}}
            @starters={{startersConfig}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();
    api.value!.focus();
    await waitForAnimationFrame();
    assert
      .dom('.cds-aichat-autocomplete-item')
      .hasText('Get started', 'starters showed first');

    api.value!.getEditor()!.commands.insertContent('@');
    await settled();

    assert
      .dom('.cds-aichat-autocomplete-item')
      .exists({ count: 2 }, 'mention items are showing, not closed');
    assert.dom(findAll('.cds-aichat-autocomplete-item')[0]).hasText('Alice');
  });

  test('clicking a mention item inserts a chip and fires onItemSelected (mention/command always insert, never send-direct)', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const selected: SuggestionItem[] = [];
    const onItemSelected = (item: SuggestionItem) => selected.push(item);
    const mentionConfig = { trigger: '@', items: PEOPLE };
    const extensions = buildCarbonExtensions({ mention: mentionConfig });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @mention={{mentionConfig}}
            @onItemSelected={{onItemSelected}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('@');
    await settled();
    await click('.cds-aichat-autocomplete-item');

    assert
      .dom('.cds-aichat--token[data-token-type="mention"]')
      .hasText('Alice');
    assert
      .dom('.cds-aichat-autocomplete')
      .doesNotExist('the popup closed after selection');
    assert.deepEqual(
      selected.map((i) => i.id),
      ['1'],
    );
  });

  test('items are looked up once per query, by the list', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const lookups: string[] = [];

    const lookup = (kind: string) => (query: string) => {
      lookups.push(`${kind} ${query}`);

      return PEOPLE;
    };

    const mention = { trigger: '@', items: lookup('mention') };
    const autocomplete = { items: lookup('autocomplete') };
    const extensions = buildCarbonExtensions({ mention, autocomplete });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @mention={{mention}}
            @autocomplete={{autocomplete}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('al');
    await settled();
    assert.deepEqual(lookups, ['autocomplete al']);

    api.value!.getEditor()!.commands.insertContent(' @b');
    await settled();
    assert.deepEqual(lookups, ['autocomplete al', 'mention b']);
  });

  test('autocomplete gets a chip as its text in the query', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const queries: string[] = [];
    // A chip's text is its value, as the prompt sends it.
    const mentionConfig = {
      trigger: '@',
      items: [{ id: '1', label: 'Alice', value: 'alice' }],
    };
    const autocompleteConfig = {
      items: (query: string) => {
        queries.push(query);

        return [];
      },
    };
    const extensions = buildCarbonExtensions({
      mention: mentionConfig,
      autocomplete: autocompleteConfig,
    });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @mention={{mentionConfig}}
            @autocomplete={{autocompleteConfig}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();
    api.value!.getEditor()!.commands.insertContent('@');
    await settled();
    await click('.cds-aichat-autocomplete-item');
    // The chip comes with a space after it.
    api.value!.getEditor()!.commands.insertContent('wid');
    await settled();

    assert.strictEqual(queries.at(-1), 'alice wid');
  });

  // `@` picks the mention, which comes with a space after it.
  for (const { typed, suggestion, expected, when, chip = 'alice' } of [
    {
      when: 'for the text after them',
      typed: ['Ask ', '@', 'wid'],
      suggestion: 'widget',
      expected: ['Ask ', '<alice>', ' widget'],
    },
    {
      when: 'repeating their text, in any case',
      typed: ['Ask ', '@', 'wid'],
      suggestion: 'ask ALICE widget',
      expected: ['Ask ', '<alice>', ' widget'],
    },
    {
      when: 'after the last of two',
      typed: ['@', 'and ', '@', 'wid'],
      suggestion: 'widget',
      expected: ['<alice>', ' and ', '<alice>', ' widget'],
    },
    {
      when: 'after a hard break',
      typed: ['@', '\n', ' wid'],
      suggestion: 'widget',
      expected: ['<alice>', ' ', '<>', ' widget'],
    },
    {
      // Lowercased, `İ` is two characters, so this isn't the chip's text.
      when: 'whose lowercase changes length',
      chip: 'İpek',
      typed: ['@', 'wid'],
      suggestion: 'i\u0307pek widget',
      expected: ['<İpek>', ' i\u0307pek widget'],
    },
    {
      when: 'that is only their text',
      typed: ['@', 'wid'],
      suggestion: 'alice',
      expected: ['<alice>'],
    },
  ]) {
    test(`picking a suggestion keeps the chips before it, ${when}`, async function (assert) {
      const { handle: api, onReady } = apiHandle();
      const mentionConfig = {
        trigger: '@',
        items: [{ id: '1', label: chip, value: chip }],
      };
      const autocompleteConfig = {
        items: () => [{ id: 'w', label: suggestion }],
        disableDirectSend: true,
      };
      const extensions = buildCarbonExtensions({
        mention: mentionConfig,
        autocomplete: autocompleteConfig,
      });

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell">
            <PromptLine
              @rich={{true}}
              @extensions={{extensions}}
              @onReady={{onReady}}
            />
            <PromptLineAutocomplete
              @promptLine={{api.value}}
              @mention={{mentionConfig}}
              @autocomplete={{autocompleteConfig}}
            />
          </div>
        </template>,
      );
      await api.value!.ensureEditor();
      const editor = api.value!.getEditor()!;

      for (const text of typed) {
        if (text === '\n') {
          editor.commands.setHardBreak();
        } else {
          editor.commands.insertContent(text);
        }

        await settled();

        if (text === '@') {
          await click('.cds-aichat-autocomplete-item');
        }
      }

      // Tiptap warns, and falls back, on content ProseMirror rejects.
      const warnings: unknown[] = [];
      const { warn } = console;

      console.warn = (...args: unknown[]) => warnings.push(args);

      try {
        await click('.cds-aichat-autocomplete-item');
      } finally {
        console.warn = warn;
      }

      assert.deepEqual(warnings, [], 'no warnings');

      const parts: string[] = [];

      editor.state.doc.firstChild?.forEach((node) => {
        const { value = '' } = node.attrs as { value?: string };

        parts.push(node.isText ? (node.text ?? '') : `<${value}>`);
      });
      assert.deepEqual(parts, expected);
    });
  }

  test('clicking an autocomplete item (default disableDirectSend: false) fires onItemSend and never touches the editor', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const sent: string[] = [];
    const onItemSend = (text: string) => sent.push(text);
    const item = { id: 'w1', label: 'widget', value: 'widget-value' };
    const autocompleteConfig = { items: [item] };
    const extensions = buildCarbonExtensions({
      autocomplete: autocompleteConfig,
    });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @autocomplete={{autocompleteConfig}}
            @onItemSend={{onItemSend}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('wid');
    await settled();
    await click('.cds-aichat-autocomplete-item');

    assert.deepEqual(sent, ['widget-value']);
    assert.strictEqual(
      api.value!.getValue(),
      'wid',
      'the editor content is untouched by the direct-send path',
    );
  });

  test('@isSendDisabled makes the direct-send click path a no-op (no dismiss, no callback)', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const sent: string[] = [];
    const onItemSend = (text: string) => sent.push(text);
    const item = { id: 'w1', label: 'widget' };
    const autocompleteConfig = { items: [item] };
    const extensions = buildCarbonExtensions({
      autocomplete: autocompleteConfig,
    });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @autocomplete={{autocompleteConfig}}
            @isSendDisabled={{true}}
            @onItemSend={{onItemSend}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('wid');
    await settled();
    await click('.cds-aichat-autocomplete-item');

    assert.strictEqual(sent.length, 0);
    assert
      .dom('.cds-aichat-autocomplete')
      .exists('stays open - nothing happened');
  });

  test('autocomplete with disableDirectSend: true inserts text and fires onItemSelected instead of sending', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const selected: SuggestionItem[] = [];
    const onItemSelected = (item: SuggestionItem) => selected.push(item);
    const item = { id: 'w1', label: 'widget', value: 'widget-value' };
    const autocompleteConfig = { items: [item], disableDirectSend: true };
    const extensions = buildCarbonExtensions({
      autocomplete: autocompleteConfig,
    });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @autocomplete={{autocompleteConfig}}
            @onItemSelected={{onItemSelected}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('wid');
    await settled();
    await click('.cds-aichat-autocomplete-item');

    assert.strictEqual(api.value!.getValue(), 'widget-value');
    assert.deepEqual(
      selected.map((i) => i.id),
      ['w1'],
    );
  });

  test('a starter (default disableDirectSend: false) sends its text without touching the editor', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const sent: string[] = [];
    const onItemSend = (text: string) => sent.push(text);
    const startersConfig = { items: [{ id: 's1', label: 'Get started' }] };
    const extensions = buildCarbonExtensions({ starters: startersConfig });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @starters={{startersConfig}}
            @onItemSend={{onItemSend}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();
    api.value!.focus();
    await waitForAnimationFrame();

    await click('.cds-aichat-autocomplete-item');

    assert.deepEqual(sent, ['Get started']);
    assert.strictEqual(api.value!.getValue(), '');
  });

  test('a starter with disableDirectSend: true inserts its text and fires onStarterSelected with the full value', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const starterTexts: string[] = [];
    const onStarterSelected = (text: string) => starterTexts.push(text);
    const startersConfig = {
      items: [{ id: 's1', label: 'Get started' }],
      disableDirectSend: true,
    };
    const extensions = buildCarbonExtensions({ starters: startersConfig });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @starters={{startersConfig}}
            @onStarterSelected={{onStarterSelected}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();
    api.value!.focus();
    await waitForAnimationFrame();

    await click('.cds-aichat-autocomplete-item');

    assert.strictEqual(api.value!.getValue(), 'Get started');
    assert.deepEqual(starterTexts, ['Get started']);
  });

  test('keyboard: ArrowDown/ArrowUp move the active item, skipping disabled ones, and Enter selects', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const items = [
      { id: '1', label: 'Alice' },
      { id: '2', label: 'Bob', disabled: true },
      { id: '3', label: 'Carol' },
    ];
    const mentionConfig = { trigger: '@', items };
    const extensions = buildCarbonExtensions({ mention: mentionConfig });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @mention={{mentionConfig}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('@');
    await settled();

    const pmContent = '.cds-aichat-prompt-line__pm-content';

    assert
      .dom('.cds-aichat-autocomplete-item--active')
      .doesNotExist('nothing is active until the user navigates');

    await triggerKeyEvent(pmContent, 'keydown', 'ArrowDown');
    assert
      .dom(findAll('.cds-aichat-autocomplete-item')[0])
      .hasClass('cds-aichat-autocomplete-item--active');
    assert
      .dom(findAll('.cds-aichat-autocomplete-item')[0])
      .hasAttribute('aria-selected', 'true');

    await triggerKeyEvent(pmContent, 'keydown', 'ArrowDown');
    // Bob is disabled - Carol (index 2) should become active, not Bob.
    assert
      .dom(findAll('.cds-aichat-autocomplete-item')[2])
      .hasClass('cds-aichat-autocomplete-item--active');
    assert
      .dom(findAll('.cds-aichat-autocomplete-item')[2])
      .hasAttribute('aria-selected', 'true');
    assert
      .dom(findAll('.cds-aichat-autocomplete-item')[0])
      .hasAttribute('aria-selected', 'false');

    await triggerKeyEvent(pmContent, 'keydown', 'Enter');
    assert
      .dom('.cds-aichat--token[data-token-type="mention"]')
      .hasText('Carol');
  });

  test('Escape calls dismissSuggestion() and closes the list without inserting', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const mentionConfig = { trigger: '@', items: PEOPLE };
    const extensions = buildCarbonExtensions({ mention: mentionConfig });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @mention={{mentionConfig}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('@');
    await settled();
    assert.dom('.cds-aichat-autocomplete').exists();

    await triggerKeyEvent(
      '.cds-aichat-prompt-line__pm-content',
      'keydown',
      'Escape',
    );

    assert.dom('.cds-aichat-autocomplete').doesNotExist();
    assert.dom('.cds-aichat--token').doesNotExist();
    assert.strictEqual(api.value!.getValue(), '@');

    // A real assertion that dismissSuggestion() actually closed the
    // Suggestion plugin's own match-tracking state, not just this
    // component's local UI - typing another character within the same
    // still-open match range must NOT reopen it.
    api.value!.getEditor()!.commands.insertContent('l');
    await settled();
    assert
      .dom('.cds-aichat-autocomplete')
      .doesNotExist('typing more does not reopen the dismissed trigger');
  });

  module('keys and focus', () => {
    const pm = () => find('.cds-aichat-prompt-line__pm-content') as HTMLElement;
    const WIDGETS: SuggestionItem[] = [{ id: 'w', label: 'widget report' }];
    const isMac = /Mac|iP(hone|[oa]d)/.test(navigator.platform);
    const mod = isMac ? { metaKey: true } : { ctrlKey: true };

    async function setup(
      configs: Parameters<typeof buildCarbonExtensions>[0],
      state: { disabled?: boolean; open?: boolean; key?: unknown } = {},
    ) {
      const { handle: api, onReady } = apiHandle();
      const sends: string[] = [];
      const itemSends: string[] = [];
      const onSendIntent = () => sends.push(api.value!.getValue());
      const onItemSend = (text: string) => itemSends.push(text);
      const view = tracked({
        disabled: false,
        open: true,
        extensions: buildCarbonExtensions(configs),
        ...state,
      });

      await render(
        <template>
          {{#if view.value.open}}
            <PromptLineShell>
              <:autocompleteContent>
                <PromptLineAutocomplete
                  @promptLine={{api.value}}
                  @mention={{configs.mention}}
                  @autocomplete={{configs.autocomplete}}
                  @starters={{configs.starters}}
                  @onItemSend={{onItemSend}}
                />
              </:autocompleteContent>
              <:editor>
                <PromptLine
                  @rich={{true}}
                  @extensions={{view.value.extensions}}
                  @disabled={{view.value.disabled}}
                  @onReady={{onReady}}
                  @onSendIntent={{onSendIntent}}
                />
              </:editor>
            </PromptLineShell>
          {{/if}}
        </template>,
      );
      await api.value!.ensureEditor();
      api.value!.focus();
      await waitForAnimationFrame();
      await settled();

      const type = async (text: string) => {
        api.value!.getEditor()!.commands.insertContent(text);
        await settled();
      };

      const change = async (next: Partial<typeof view.value>) => {
        view.value = { ...view.value, ...next };
        await settled();
      };

      return { api, sends, itemSends, type, change };
    }

    const mention = { trigger: '@', items: PEOPLE };
    const starters = { items: [{ id: 's', label: 'Get started' }] };

    for (const [name, modifiers] of [
      ['Enter', {}],
      ['Mod-Enter', mod],
    ] as const) {
      test(`${name} sends after a mention query that matches nobody`, async function (assert) {
        const { sends, type } = await setup({ mention });

        await type('ping @zed');
        await triggerKeyEvent(pm(), 'keydown', 'Enter', modifiers);

        assert.deepEqual(sends, ['ping @zed']);
      });
    }

    test('Enter sends while the query is under minQueryLength', async function (assert) {
      const { sends, type } = await setup({
        autocomplete: { items: WIDGETS, minQueryLength: 3 },
      });

      await type('hi');
      await triggerKeyEvent(pm(), 'keydown', 'Enter');

      assert.deepEqual(sends, ['hi']);
    });

    test('Enter sends the text a suggestion inserted', async function (assert) {
      const { sends, type } = await setup({
        autocomplete: { items: WIDGETS, disableDirectSend: true },
      });

      await type('wid');
      await triggerKeyEvent(pm(), 'keydown', 'ArrowDown');
      await triggerKeyEvent(pm(), 'keydown', 'Enter');
      await triggerKeyEvent(pm(), 'keydown', 'Enter');

      assert.deepEqual(sends, ['widget report']);
    });

    test('Enter sends the draft after a suggestion was sent directly', async function (assert) {
      const { sends, itemSends, type } = await setup({
        autocomplete: { items: WIDGETS },
      });

      await type('wid');
      await click('.cds-aichat-autocomplete-item');
      await triggerKeyEvent(pm(), 'keydown', 'Enter');

      assert.deepEqual(itemSends, ['widget report']);
      assert.deepEqual(sends, ['wid']);
    });

    test('the keys of an IME composition are left to the IME', async function (assert) {
      const { itemSends, type } = await setup({
        autocomplete: { items: WIDGETS },
      });

      await type('wid');

      const press = async (key: string, init: KeyboardEventInit) => {
        const event = new KeyboardEvent('keydown', {
          key,
          bubbles: true,
          cancelable: true,
          ...init,
        });

        pm().dispatchEvent(event);
        await settled();

        return event.defaultPrevented;
      };

      assert.false(await press('ArrowDown', { isComposing: true }));
      assert.false(await press('Escape', { isComposing: true }));
      // Safari's keydown after compositionend has only the key code.
      assert.false(await press('ArrowDown', { keyCode: 229 }));
      assert.dom('.cds-aichat-autocomplete-item').exists('the list stays');
      assert.dom('.cds-aichat-autocomplete-item--active').doesNotExist();
      assert.deepEqual(itemSends, []);
    });

    test('Shift+Tab closes the list and is left to move focus back', async function (assert) {
      await setup({ starters });
      assert.dom('.cds-aichat-autocomplete-item').exists('starters show');

      const event = new KeyboardEvent('keydown', {
        key: 'Tab',
        shiftKey: true,
        bubbles: true,
        cancelable: true,
      });

      pm().dispatchEvent(event);

      // Before the list is gone, or the browser would focus it.
      assert.dom('.cds-aichat-autocomplete').matchesSelector('[inert]');
      assert.false(event.defaultPrevented);

      await settled();

      assert.dom('.cds-aichat-autocomplete').doesNotExist();
    });

    test('disabling the input closes an open list', async function (assert) {
      const { change } = await setup({ starters });

      assert.dom('.cds-aichat-autocomplete-item').exists('starters show');

      await change({ disabled: true });

      assert.dom('.cds-aichat-autocomplete-item').doesNotExist();
    });

    test('new @extensions close an open list', async function (assert) {
      const { api, type, change } = await setup({ mention });

      await type('@');
      await change({ extensions: buildCarbonExtensions({ mention }) });
      await waitForAnimationFrame();
      await settled();

      assert.dom('.cds-aichat-autocomplete-item').doesNotExist();
      assert.strictEqual(api.value!.getValue(), '@');
    });

    test('the editor can be removed while the list is open', async function (assert) {
      const { type, change } = await setup({ mention });

      await type('@');
      await change({ open: false });

      assert.dom('.cds-aichat-prompt-line-shell').doesNotExist();
    });

    test('a group whose id has a space is named by its title', async function (assert) {
      const { type } = await setup({
        mention: {
          trigger: '@',
          items: [
            {
              id: '1',
              label: 'Alice',
              groupId: 'design team',
              groupTitle: 'Design team',
            },
          ],
        },
      });

      await type('@');

      const group = find('[role="group"]') as HTMLElement;
      const title = document.getElementById(
        group.getAttribute('aria-labelledby')!,
      );

      assert.dom(title).hasText('Design team');
    });
  });

  module('renderCustomList', () => {
    const pmContent = '.cds-aichat-prompt-line__pm-content';
    const mentionConfig = { trigger: '@', items: PEOPLE };
    const header = { showHeader: true, title: 'Prompt suggestions' };

    test('it replaces the list, which the arrow keys and Enter still drive', async function (assert) {
      const { handle: api, onReady } = apiHandle();
      const extensions = buildCarbonExtensions({ mention: mentionConfig });

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell">
            <PromptLine
              @rich={{true}}
              @extensions={{extensions}}
              @onReady={{onReady}}
            />
            <PromptLineAutocomplete
              @promptLine={{api.value}}
              @mention={{mentionConfig}}
            >
              <:renderCustomList as |list|>
                <p data-test-about>{{list.type}}: {{list.query}}</p>
                {{#each list.items key="id" as |item|}}
                  <button
                    type="button"
                    data-test-item
                    aria-current={{if (eq item list.activeItem) "true"}}
                    {{on "click" (fn list.onSelect item)}}
                  >{{item.label}}</button>
                {{/each}}
                <button
                  type="button"
                  data-test-close
                  {{on "click" list.onDismiss}}
                >Close</button>
              </:renderCustomList>
            </PromptLineAutocomplete>
          </div>
        </template>,
      );
      const editor = await api.value!.ensureEditor();

      assert.dom('[data-test-about]').doesNotExist('nothing to suggest yet');

      editor.commands.insertContent('@b');
      await settled();
      assert.dom('.cds-aichat-autocomplete').doesNotExist();
      assert.dom('[data-test-about]').hasText('mention: b');
      assert.dom('[data-test-item]').exists({ count: 1 }).hasText('Bob');
      assert.dom('[aria-current]').doesNotExist();

      await triggerKeyEvent(pmContent, 'keydown', 'ArrowDown');
      assert.dom('[aria-current]').hasText('Bob');

      await triggerKeyEvent(pmContent, 'keydown', 'Enter');
      assert.dom('.cds-aichat--token').hasText('Bob');
      assert.dom('[data-test-about]').doesNotExist('picking closes it');

      editor.commands.insertContent('@');
      await settled();
      await click('[data-test-item]');
      assert.dom('.cds-aichat--token').exists({ count: 2 });

      editor.commands.insertContent('@');
      await settled();
      await click('[data-test-close]');
      assert.dom('[data-test-about]').doesNotExist();
      assert.dom('.cds-aichat--token').exists({ count: 2 });
    });

    test('onSend sends without the editor, unless @isSendDisabled', async function (assert) {
      const { handle: api, onReady } = apiHandle();
      const isSendDisabled = tracked(true);
      const sent: string[] = [];
      const onItemSend = (text: string) => sent.push(text);
      const startersConfig = { items: [{ id: 's1', label: 'Get started' }] };
      const extensions = buildCarbonExtensions({ starters: startersConfig });

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell">
            <PromptLine
              @rich={{true}}
              @extensions={{extensions}}
              @onReady={{onReady}}
            />
            <PromptLineAutocomplete
              @promptLine={{api.value}}
              @starters={{startersConfig}}
              @isSendDisabled={{isSendDisabled.value}}
              @onItemSend={{onItemSend}}
            >
              <:renderCustomList as |list|>
                <button
                  type="button"
                  data-test-send
                  {{on "click" (fn list.onSend "Hello")}}
                >Say hello</button>
              </:renderCustomList>
            </PromptLineAutocomplete>
          </div>
        </template>,
      );
      await api.value!.ensureEditor();
      api.value!.focus();
      await waitForAnimationFrame();

      await click('[data-test-send]');
      assert.deepEqual(sent, []);
      assert.dom('[data-test-send]').exists('it stays open');
      assert
        .dom('.cds-aichat-autocomplete-controller')
        .doesNotIncludeText('Hello sent.');

      isSendDisabled.value = false;
      await settled();
      await click('[data-test-send]');
      assert.deepEqual(sent, ['Hello']);
      assert.dom('[data-test-send]').doesNotExist();
      assert.dom('.cds-aichat-autocomplete-controller').hasText('Hello sent.');
      assert.strictEqual(api.value!.getValue(), '');
    });

    test('Default is the list, with a header of its own', async function (assert) {
      const { handle: api, onReady } = apiHandle();
      const startersConfig = { items: [{ id: 's1', label: 'Get started' }] };
      const extensions = buildCarbonExtensions({
        mention: mentionConfig,
        starters: startersConfig,
      });

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell">
            <PromptLine
              @rich={{true}}
              @extensions={{extensions}}
              @onReady={{onReady}}
            />
            <PromptLineAutocomplete
              @promptLine={{api.value}}
              @mention={{mentionConfig}}
              @starters={{startersConfig}}
            >
              <:renderCustomList as |list Default|>
                {{#if (eq list.type "starter")}}
                  <Default @headerConfig={{header}} @attached={{false}} />
                {{else}}
                  <Default />
                {{/if}}
              </:renderCustomList>
            </PromptLineAutocomplete>
          </div>
        </template>,
      );
      const editor = await api.value!.ensureEditor();

      api.value!.focus();
      await waitForAnimationFrame();
      assert
        .dom('.cds-aichat-autocomplete__title')
        .hasText('Prompt suggestions');
      assert
        .dom('.cds-aichat-autocomplete')
        .doesNotHaveClass('cds-aichat-autocomplete--attached');
      assert
        .dom('.cds-aichat-autocomplete-item')
        .doesNotHaveClass('cds-aichat-autocomplete-item--first');

      editor.commands.insertContent('@');
      await settled();
      assert.dom('.cds-aichat-autocomplete__title').doesNotExist();
      assert
        .dom('.cds-aichat-autocomplete')
        .hasClass('cds-aichat-autocomplete--attached');
      assert
        .dom('.cds-aichat-autocomplete-item')
        .hasClass('cds-aichat-autocomplete-item--first');

      await triggerKeyEvent(pmContent, 'keydown', 'End');
      assert.dom('[aria-selected="true"]').hasText('Bob');
      await click('.cds-aichat-autocomplete-item');
      assert.dom('.cds-aichat--token').hasText('Alice');
    });

    test('type and query stay those of the items while others load', async function (assert) {
      const load: ((items: SuggestionItem[]) => void)[] = [];
      const api = fakeApi();
      const items = () =>
        new Promise<SuggestionItem[]>((resolve) => load.push(resolve));
      const mention = { trigger: '@', items };
      const command = { trigger: '/', items };

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell" data-test-container>
            <PromptLineAutocomplete
              @promptLine={{api}}
              @mention={{mention}}
              @command={{command}}
            >
              <:renderCustomList as |list|>
                <p data-test-about>
                  {{list.query}}:
                  {{#each list.items as |item|}}{{item.label}}{{/each}}
                </p>
              </:renderCustomList>
            </PromptLineAutocomplete>
          </div>
        </template>,
      );

      dispatch({ type: 'mention', query: 'a', triggerOffset: 1 });
      await settled();
      load[0]!([PEOPLE[0]!]);
      await settled();
      assert.dom('[data-test-about]').hasText('a: Alice');

      dispatch({ type: 'mention', query: 'b', triggerOffset: 1 });
      await settled();
      assert.dom('[data-test-about]').hasText('a: Alice');

      load[1]!([PEOPLE[1]!]);
      await settled();
      assert.dom('[data-test-about]').hasText('b: Bob');

      dispatch({ type: 'command', query: '', triggerOffset: 1 });
      await settled();
      assert
        .dom('[data-test-about]')
        .doesNotExist("a mention can't complete a command");
    });

    test('an item that takes no focus can be clicked', async function (assert) {
      const { handle: api, onReady } = apiHandle();
      const extensions = buildCarbonExtensions({ mention: mentionConfig });

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell">
            <PromptLine
              @rich={{true}}
              @extensions={{extensions}}
              @onReady={{onReady}}
            />
            <PromptLineAutocomplete
              @promptLine={{api.value}}
              @mention={{mentionConfig}}
            >
              <:renderCustomList as |list|>
                <ul role="listbox" aria-label="People">
                  {{#each list.items key="id" as |item|}}
                    <li
                      role="option"
                      aria-selected="false"
                      data-test-item
                      {{on "click" (fn list.onSelect item)}}
                    >{{item.label}}</li>
                  {{/each}}
                </ul>
              </:renderCustomList>
            </PromptLineAutocomplete>
          </div>
        </template>,
      );
      const editor = await api.value!.ensureEditor();

      api.value!.focus();
      await waitForAnimationFrame();
      editor.commands.insertContent('@');
      await settled();
      await click('[data-test-item]');
      assert.dom('.cds-aichat--token').hasText('Alice');
      assert.dom(pmContent).isFocused();
    });
  });

  test('clicking outside dismisses the list', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const mentionConfig = { trigger: '@', items: PEOPLE };
    const extensions = buildCarbonExtensions({ mention: mentionConfig });

    await render(
      <template>
        <div>
          <div class="cds-aichat-prompt-line-shell">
            <PromptLine
              @rich={{true}}
              @extensions={{extensions}}
              @onReady={{onReady}}
            />
            <PromptLineAutocomplete
              @promptLine={{api.value}}
              @mention={{mentionConfig}}
            />
          </div>
          <button type="button" data-test-outside>Outside</button>
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('@');
    await settled();
    assert.dom('.cds-aichat-autocomplete').exists();

    await click('[data-test-outside]');

    assert.dom('.cds-aichat-autocomplete').doesNotExist();
  });

  test('groupId/groupTitle render items under group headings, with ungrouped items first', async function (assert) {
    const { handle: api, onReady } = apiHandle();
    const items = [
      { id: '1', label: 'Alice', groupId: 'people', groupTitle: 'People' },
      { id: '2', label: 'widget', groupId: 'items', groupTitle: 'Items' },
      { id: '3', label: 'Bare' },
    ];
    const mentionConfig = { trigger: '@', items };
    const extensions = buildCarbonExtensions({ mention: mentionConfig });

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell">
          <PromptLine
            @rich={{true}}
            @extensions={{extensions}}
            @onReady={{onReady}}
          />
          <PromptLineAutocomplete
            @promptLine={{api.value}}
            @mention={{mentionConfig}}
          />
        </div>
      </template>,
    );
    await api.value!.ensureEditor();

    api.value!.getEditor()!.commands.insertContent('@');
    await settled();

    const groupTitles = findAll(
      '.cds-aichat-autocomplete-item-group__title',
    ).map((el) => el.textContent?.trim());

    assert.deepEqual(groupTitles, ['People', 'Items']);
    const itemLabels = findAll('.cds-aichat-autocomplete-item').map((el) =>
      el.textContent?.trim(),
    );

    assert.deepEqual(
      itemLabels,
      ['Bare', 'Alice', 'widget'],
      'ungrouped items render first, then groups in first-occurrence order',
    );
    assert
      .dom('.cds-aichat-autocomplete-item--first')
      .exists({ count: 1 })
      .hasText('Bare', "it's at the top of the list");

    api.value!.getEditor()!.commands.insertContent('ali');
    await settled();
    assert.dom('.cds-aichat-autocomplete-item').hasText('Alice');
    assert
      .dom('.cds-aichat-autocomplete-item--first')
      .doesNotExist("the group's title is at the top");
  });

  module('keyboard navigation', () => {
    const items = [
      { id: '1', label: 'Alice' },
      { id: '2', label: 'Bob', disabled: true },
      { id: '3', label: 'Carol' },
    ];
    const pmContent = '.cds-aichat-prompt-line__pm-content';

    let sends = 0;
    const onSendIntent = () => sends++;

    async function openList(query = '@') {
      sends = 0;
      const { handle: api, onReady } = apiHandle();
      const mentionConfig = { trigger: '@', items };
      const extensions = buildCarbonExtensions({ mention: mentionConfig });

      await render(
        <template>
          <div class="cds-aichat-prompt-line-shell" data-test-shell>
            <PromptLine
              @rich={{true}}
              @extensions={{extensions}}
              @onSendIntent={{onSendIntent}}
              @onReady={{onReady}}
            />
            <PromptLineAutocomplete
              @promptLine={{api.value}}
              @mention={{mentionConfig}}
            />
          </div>
        </template>,
      );
      await api.value!.ensureEditor();
      api.value!.getEditor()!.commands.insertContent(query);
      await settled();

      return api;
    }

    const activeLabel = () =>
      find('.cds-aichat-autocomplete-item--active')?.textContent?.trim();

    test('Tab, Home and End start from nothing active', async function (assert) {
      await openList();
      await triggerKeyEvent(pmContent, 'keydown', 'Tab');
      assert.strictEqual(activeLabel(), 'Alice', 'Tab goes to the first');

      await openList();
      await triggerKeyEvent(pmContent, 'keydown', 'End');
      assert.strictEqual(
        activeLabel(),
        'Carol',
        'End skips to the last enabled',
      );
      await triggerKeyEvent(pmContent, 'keydown', 'Home');
      assert.strictEqual(activeLabel(), 'Alice', 'Home goes back to the first');
    });

    test('Enter before navigating picks nothing and closes the list', async function (assert) {
      const api = await openList();

      assert.dom('.cds-aichat-autocomplete-item--active').doesNotExist();

      await triggerKeyEvent(pmContent, 'keydown', 'Enter');

      assert.dom('.cds-aichat-autocomplete').doesNotExist();
      assert
        .dom('.cds-aichat--token[data-token-type="mention"]')
        .doesNotExist();
      assert.strictEqual(api.value!.getEditor()!.getText(), '@');
      assert.strictEqual(sends, 1, 'the typed text is sent');
    });

    test('navigating fires cds-aichat-autocomplete-navigated', async function (assert) {
      await openList();
      const seen: boolean[] = [];

      find('[data-test-shell]')!.addEventListener(
        'cds-aichat-autocomplete-navigated',
        (event) =>
          seen.push(
            (event as CustomEvent<{ navigated: boolean }>).detail.navigated,
          ),
      );

      await triggerKeyEvent(pmContent, 'keydown', 'ArrowDown');
      await triggerKeyEvent(pmContent, 'keydown', 'Escape');

      assert.deepEqual(seen, [true, false]);
    });

    test('a changed result count is announced after a pause, not per key', async function (assert) {
      const api = await openList();
      const announced = () =>
        findAll('.cds-aichat-autocomplete__live-region')
          .map((region) => region.textContent?.trim())
          .join(' ');

      assert.true(announced().includes('3 suggestions'), 'the opening count');

      api.value!.getEditor()!.commands.insertContent('Al');
      assert.false(
        announced().includes('1 '),
        'nothing is announced while typing',
      );
      await settled();

      assert.true(
        /\b1\b/.test(announced()),
        `the new count is announced: ${announced()}`,
      );
    });
  });
});
