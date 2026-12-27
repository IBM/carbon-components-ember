import { module, test } from 'qunit';
import { tracked } from '@glimmer/tracking';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  fillIn,
  find,
  focus,
  render,
  settled,
  triggerKeyEvent,
} from '@ember/test-helpers';
import TextArea from '#src/components/text-area.gts';
import { waitForAnnouncement } from '../helpers';
import TextAreaSkeleton from '#src/components/text-area-skeleton.gts';

module('Integration | Component | TextArea', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a labelled textarea', async function (assert) {
    await render(<template><TextArea @labelText="Comments" /></template>);

    assert.dom('.cds--form-item').exists();
    assert.dom('textarea.cds--text-area').exists();
    assert.dom('label.cds--label').hasText('Comments');
  });

  test('passes placeholder, cols, disabled and readonly attributes to the textarea', async function (assert) {
    await render(
      <template>
        <TextArea
          @labelText="Comments"
          placeholder="Say more"
          cols="20"
          disabled
          readonly
        />
      </template>,
    );

    assert
      .dom('textarea.cds--text-area')
      .hasAttribute('placeholder', 'Say more')
      .hasAttribute('cols', '20')
      .hasAttribute('readonly')
      .isDisabled();
  });

  test('should hide the label visually when hideLabel is set', async function (assert) {
    await render(
      <template><TextArea @labelText="Hidden" @hideLabel={{true}} /></template>,
    );

    assert.dom('label.cds--label').hasClass('cds--visually-hidden');
  });

  test('should render the defaultValue', async function (assert) {
    await render(<template><TextArea @defaultValue="Hello world" /></template>);

    assert.dom('textarea.cds--text-area').hasValue('Hello world');
  });

  test('should respect the disabled and readOnly arguments', async function (assert) {
    await render(
      <template><TextArea @disabled={{true}} @readOnly={{true}} /></template>,
    );

    // Disabled wins, as in Carbon React.
    assert.dom('textarea.cds--text-area').isDisabled();
    assert.dom('textarea.cds--text-area').doesNotHaveAttribute('readonly');
    assert.dom('textarea.cds--text-area').doesNotHaveAttribute('aria-readonly');
    assert
      .dom('.cds--text-area__wrapper')
      .doesNotHaveClass('cds--text-area__wrapper--readonly');
  });

  test('takes a rows attribute over its default, and @cols', async function (assert) {
    await render(<template><TextArea rows={{8}} @cols={{50}} /></template>);

    assert.dom('textarea.cds--text-area').hasAttribute('rows', '8');
    assert
      .dom('textarea.cds--text-area')
      .hasAttribute('cols', '50')
      .hasStyle({ resize: 'none' }, "can't be resized, as in Carbon React");
  });

  test('with @cols, its texts wrap at the width of the field', async function (assert) {
    const text = 'An error message that is longer than its narrow field';

    await render(
      <template>
        <TextArea
          @labelText="Notes"
          @cols={{20}}
          @invalid={{true}}
          @invalidText={{text}}
        />
      </template>,
    );

    const width = (selector: string) =>
      Math.round(find(selector)!.getBoundingClientRect().width);

    assert.strictEqual(
      width('.cds--form-requirement'),
      width('textarea'),
      'the message is as wide as the field',
    );
    assert.strictEqual(
      width('.cds--form-item'),
      width('textarea'),
      'and does not widen the form item',
    );
  });

  test('with @cols, the helper text breaks a word wider than the field', async function (assert) {
    const text = 'unbreakable'.repeat(5);

    await render(
      <template>
        <TextArea @labelText="Notes" @cols={{20}} @helperText={{text}} />
      </template>,
    );

    const helper = find('.cds--form__helper-text')!;

    assert.strictEqual(helper.scrollWidth, helper.clientWidth);
  });

  test('should default to 4 rows', async function (assert) {
    await render(<template><TextArea /></template>);

    assert.dom('textarea.cds--text-area').hasAttribute('rows', '4');
  });

  test('an input handler hears the input event when typed into', async function (assert) {
    let received: Event | undefined;
    const handleInput = (event: Event) => (received = event);

    await render(<template><TextArea {{on "input" handleInput}} /></template>);

    await fillIn('textarea.cds--text-area', 'new value');

    assert.strictEqual(received?.type, 'input');
    assert.strictEqual(
      (received?.target as HTMLTextAreaElement).value,
      'new value',
    );
  });

  test('should show the invalid state and message', async function (assert) {
    await render(
      <template>
        <TextArea @invalid={{true}} @invalidText="This field is required" />
      </template>,
    );
    assert.dom('textarea.cds--text-area').hasClass('cds--text-area--invalid');
    assert.dom('.cds--text-area__invalid-icon').exists();
    assert.dom('.cds--form-requirement').hasText('This field is required');
  });

  test('should show the warn state and message when not invalid', async function (assert) {
    await render(
      <template>
        <TextArea @warn={{true}} @warnText="Careful with this" />
      </template>,
    );

    assert.dom('textarea.cds--text-area').hasClass('cds--text-area--warn');
    assert.dom('.cds--form-requirement').hasText('Careful with this');
  });

  test('should prioritize the invalid state over the warn state', async function (assert) {
    await render(
      <template>
        <TextArea
          @invalid={{true}}
          @invalidText="Invalid"
          @warn={{true}}
          @warnText="Warn"
        />
      </template>,
    );

    assert.dom('.cds--form-requirement').hasText('Invalid');
  });

  test('a read-only or disabled textarea is neither invalid nor warning', async function (assert) {
    await render(
      <template>
        <div id="read-only">
          <TextArea
            @readOnly={{true}}
            @invalid={{true}}
            @invalidText="Invalid"
            @helperText="Helper"
          />
        </div>
        <div id="disabled">
          <TextArea
            @disabled={{true}}
            @warn={{true}}
            @warnText="Warn"
            @helperText="Helper"
          />
        </div>
      </template>,
    );

    for (const id of ['read-only', 'disabled']) {
      assert
        .dom(`#${id} textarea`)
        .doesNotHaveClass('cds--text-area--invalid')
        .doesNotHaveClass('cds--text-area--warn')
        .hasAttribute('aria-invalid', 'false');
      assert.dom(`#${id} .cds--text-area__invalid-icon`).doesNotExist();
      assert.dom(`#${id} .cds--form-requirement`).doesNotExist();
      assert.dom(`#${id} .cds--form__helper-text`).hasText('Helper');
    }
  });

  test('should show the helper text when not invalid or warn', async function (assert) {
    await render(
      <template><TextArea @helperText="Optional field" /></template>,
    );

    assert.dom('.cds--form__helper-text').hasText('Optional field');
  });

  test('should show a character counter when enableCounter and maxCount are set', async function (assert) {
    await render(
      <template>
        <TextArea
          @defaultValue="hello"
          @enableCounter={{true}}
          @maxCount={{10}}
        />
      </template>,
    );

    assert.dom('.cds--text-area__label-counter').hasText('5/10');
  });

  test('should limit typed characters to maxCount in character counter mode', async function (assert) {
    await render(
      <template><TextArea @enableCounter={{true}} @maxCount={{5}} /></template>,
    );

    assert.dom('textarea.cds--text-area').hasAttribute('maxlength', '5');
  });

  test('should not limit the textarea maxlength in word counter mode', async function (assert) {
    await render(
      <template>
        <TextArea @enableCounter={{true}} @maxCount={{5}} @counterMode="word" />
      </template>,
    );

    assert.dom('textarea.cds--text-area').doesNotHaveAttribute('maxlength');
  });

  test('keeps a maxlength attribute when the counter sets none', async function (assert) {
    await render(
      <template><TextArea @labelText="Notes" maxlength="20" /></template>,
    );

    assert.dom('textarea.cds--text-area').hasAttribute('maxlength', '20');
  });

  test('should count words when counterMode is word', async function (assert) {
    await render(
      <template>
        <TextArea
          @defaultValue="hello there friend"
          @enableCounter={{true}}
          @maxCount={{5}}
          @counterMode="word"
        />
      </template>,
    );

    assert.dom('.cds--text-area__label-counter').hasText('3/5');
  });

  test('a word is a run of letters, as in Carbon React', async function (assert) {
    await render(
      <template>
        <TextArea
          @defaultValue="a, b: 1 2 3 – été"
          @enableCounter={{true}}
          @maxCount={{5}}
          @counterMode="word"
        />
      </template>,
    );

    assert.dom('.cds--text-area__label-counter').hasText('3/5');
  });

  test('Space and Enter stop at the word limit', async function (assert) {
    const prevented: string[] = [];

    const track = (event: KeyboardEvent) => {
      if (event.defaultPrevented) {
        prevented.push(event.key);
      }
    };

    await render(
      <template>
        {{! eslint-disable-next-line ember/template-no-invalid-interactive }}
        <div {{on "keydown" track}}>
          <TextArea
            @defaultValue="one"
            @enableCounter={{true}}
            @maxCount={{2}}
            @counterMode="word"
          />
        </div>
      </template>,
    );

    await triggerKeyEvent('textarea', 'keydown', ' ');
    await triggerKeyEvent('textarea', 'keydown', 'Enter');
    assert.deepEqual(prevented, [], 'below the limit');

    await fillIn('textarea', 'one two');
    await triggerKeyEvent('textarea', 'keydown', ' ');
    await triggerKeyEvent('textarea', 'keydown', 'Enter');
    await triggerKeyEvent('textarea', 'keydown', 'S');
    assert.deepEqual(prevented, [' ', 'Enter'], 'at the limit');
  });

  const paste = async (text: string, start: number, end = start) => {
    const textarea = find('textarea') as HTMLTextAreaElement;
    const clipboardData = new DataTransfer();

    clipboardData.setData('text', text);
    textarea.focus();
    textarea.setSelectionRange(start, end);
    const event = new ClipboardEvent('paste', {
      bubbles: true,
      cancelable: true,
      clipboardData,
    });

    textarea.dispatchEvent(event);
    await settled();

    return event.defaultPrevented;
  };

  test('a paste is cut to the word limit, and keeps the text around it', async function (assert) {
    const values: string[] = [];
    const track = (event: Event) =>
      values.push((event.target as HTMLTextAreaElement).value);

    await render(
      <template>
        <TextArea
          @defaultValue="One, two. Five!"
          @enableCounter={{true}}
          @maxCount={{5}}
          @counterMode="word"
          {{on "input" track}}
        />
      </template>,
    );

    assert.false(await paste('three ', 10), 'one that fits is left alone');
    assert.true(await paste('Three, four, and more. ', 10));
    assert.dom('textarea').hasValue('One, two. Three, four, Five!');
    assert.deepEqual(values, ['One, two. Three, four, Five!']);
  });

  test('a paste over the word limit replaces the selection, or nothing at the limit', async function (assert) {
    await render(
      <template>
        <TextArea
          @defaultValue="one two three"
          @enableCounter={{true}}
          @maxCount={{3}}
          @counterMode="word"
        />
      </template>,
    );

    assert.true(await paste(' four', 13));
    assert.dom('textarea').hasValue('one two three');

    assert.true(await paste('2 deux trois', 4, 7));
    assert.dom('textarea').hasValue('one 2 deux three');
    assert.dom('.cds--text-area__label-counter').hasText('3/3');

    await fillIn('textarea', 'one');
    assert.true(await paste(' two, three. four', 3));
    assert.dom('textarea').hasValue('one two, three');

    await fillIn('textarea', 'one');
    assert.true(await paste('two three four five', 3));
    assert
      .dom('textarea')
      .hasValue('onetwo three four', 'the word it joins counts once');
  });

  test('a cut paste is an edit the user can undo, and sends change', async function (assert) {
    const events: string[] = [];
    const track = (event: Event) => events.push(event.type);

    await render(
      <template>
        <TextArea
          @defaultValue="one"
          @enableCounter={{true}}
          @maxCount={{2}}
          @counterMode="word"
          {{on "input" track}}
          {{on "change" track}}
        />
      </template>,
    );

    await paste(' two three', 3);
    assert.dom('textarea').hasValue('one two');
    await blur('textarea');
    assert.deepEqual(events, ['input', 'change']);

    await focus('textarea');
    document.execCommand('undo');
    assert.dom('textarea').hasValue('one');
  });

  test('a paste over the word limit leaves a @value or a read-only field alone', async function (assert) {
    const value = tracked<string | undefined>('one');
    const readOnly = tracked(false);
    let inputs = 0;
    const countInput = () => inputs++;

    await render(
      <template>
        <TextArea
          @value={{value.value}}
          @defaultValue="one"
          @readOnly={{readOnly.value}}
          @enableCounter={{true}}
          @maxCount={{2}}
          @counterMode="word"
          {{on "input" countInput}}
        />
      </template>,
    );

    assert.true(await paste(' two three', 3));
    assert.dom('textarea').hasValue('one');

    value.value = undefined;
    readOnly.value = true;
    await settled();
    await paste(' two three', 3);
    assert.dom('textarea').hasValue('one');
    assert.strictEqual(inputs, 0);
  });

  test('a click handler goes on the textarea', async function (assert) {
    let clicked = false;
    const handleClick = () => (clicked = true);

    await render(<template><TextArea {{on "click" handleClick}} /></template>);

    await click('textarea.cds--text-area');

    assert.true(clicked);
  });

  test('{{on "keydown"}} reaches the textarea', async function (assert) {
    let received;
    const handleKeyDown = (event: KeyboardEvent) => (received = event.key);

    await render(
      <template><TextArea {{on "keydown" handleKeyDown}} /></template>,
    );

    await triggerKeyEvent('textarea.cds--text-area', 'keydown', 'A');

    assert.strictEqual(received, 'A');
  });

  test('renders an AI label in its decorator block with the decorator wrapper classes', async function (assert) {
    await render(
      <template>
        <TextArea>
          <:decorator as |AILabel|><AILabel /></:decorator>
        </TextArea>
      </template>,
    );

    assert
      .dom('.cds--text-area__wrapper')
      .hasClass('cds--text-area__wrapper--decorator');
    assert
      .dom(
        '.cds--text-area__inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists('the yielded AI label is mini, as in Carbon React');
  });

  test('attributes and {{on "click"}} go on the <textarea>, @className on the wrapper', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <TextArea
          @labelText="Notes"
          @className="my-field"
          class="my-input"
          data-test-notes
          {{on "click" onClick}}
        />
      </template>,
    );

    assert.dom('.cds--form-item').hasClass('my-field');
    assert
      .dom('textarea.cds--text-area')
      .hasClass('my-input')
      .hasAttribute('data-test-notes');
    await click('textarea.cds--text-area');
    assert.strictEqual(clicks, 1);
  });

  test('links its texts by id and announces them, as Carbon React does', async function (assert) {
    await render(
      <template>
        <TextArea
          @labelText="Notes"
          @readOnly={{true}}
          @helperText="Optional"
        />
      </template>,
    );
    assert
      .dom('textarea')
      .hasAttribute('aria-invalid', 'false')
      .hasAttribute('aria-readonly', 'true')
      .hasAttribute('aria-describedby', find('.cds--form__helper-text')!.id);

    await render(
      <template>
        <TextArea
          @labelText="Notes"
          @invalid={{true}}
          @invalidText="Too long"
        />
      </template>,
    );
    const error = find('.cds--form-requirement')!;

    assert.dom(error).hasAttribute('role', 'alert');
    assert
      .dom('textarea')
      .hasAttribute('aria-invalid', 'true')
      .hasAttribute('aria-errormessage', error.id)
      .doesNotHaveAttribute('aria-describedby');
  });
  test('describes the textarea with its limit, as Carbon React does', async function (assert) {
    await render(
      <template>
        <TextArea
          @id="notes"
          @labelText="Notes"
          @helperText="A few words"
          @enableCounter={{true}}
          @maxCount={{10}}
        />
      </template>,
    );

    assert.dom('#notes-counter-desc').hasClass('cds--visually-hidden');
    assert.dom('#notes-counter-desc').hasText('Character limit 10');
    assert
      .dom('textarea')
      .hasAttribute('aria-describedby', 'notes-helper-text notes-counter-desc');
    assert
      .dom('.cds--text-area__label-counter')
      .hasTagName('div')
      .hasAttribute('aria-hidden', 'true');
  });

  test('announces how many words are left, then that the limit is reached', async function (assert) {
    await render(
      <template>
        <TextArea
          @id="notes"
          @labelText="Notes"
          @enableCounter={{true}}
          @maxCount={{3}}
          @counterMode="word"
        />
      </template>,
    );
    const alert = '.cds--text-area__counter-alert';

    assert.dom('#notes-counter-desc').hasText('Word limit 3');
    // Two seconds in word mode, as in Carbon React.
    const left = await waitForAnnouncement(alert);

    assert.strictEqual(left.text, '3 words left.');
    assert.true(left.elapsed > 1900, `announced after ${left.elapsed}ms`);

    await fillIn('textarea', 'one two');
    assert.dom(alert).hasNoText();
    assert.strictEqual((await waitForAnnouncement(alert)).text, '1 word left.');

    await fillIn('textarea', 'one two three');
    assert.strictEqual(
      (await waitForAnnouncement(alert)).text,
      'Maximum words reached.',
    );
  });

  test('@translateWithId gives the counter its messages', async function (assert) {
    const translate = (
      id: string,
      args?: { count: number; maxCount: number },
    ) => `${id} ${args?.count}/${args?.maxCount}`;

    await render(
      <template>
        <TextArea
          @id="notes"
          @labelText="Notes"
          @defaultValue="abc"
          @enableCounter={{true}}
          @maxCount={{5}}
          @translateWithId={{translate}}
        />
      </template>,
    );

    assert
      .dom('#notes-counter-desc')
      .hasText('carbon.text-area.counter.characters.limit 5/5');
    assert.strictEqual(
      (await waitForAnnouncement('.cds--text-area__counter-alert')).text,
      'carbon.text-area.counter.characters.remaining 2/5',
    );
  });

  test('renders an empty placeholder, which a placeholder attribute overrides', async function (assert) {
    await render(<template><TextArea @labelText="Notes" /></template>);

    assert.dom('textarea').hasAttribute('placeholder', '');

    await render(
      <template>
        <TextArea @labelText="Notes" placeholder="Type here" />
      </template>,
    );

    assert.dom('textarea').hasAttribute('placeholder', 'Type here');
  });

  test('puts data-invalid on the wrapper only', async function (assert) {
    await render(
      <template>
        <TextArea @labelText="Notes" @invalid={{true}} @invalidText="Bad" />
      </template>,
    );

    assert.dom('.cds--text-area__wrapper').hasAttribute('data-invalid', 'true');
    assert.dom('textarea').doesNotHaveAttribute('data-invalid');
  });
});

module('Integration | Component | TextAreaSkeleton', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a skeleton text area with a label', async function (assert) {
    await render(<template><TextAreaSkeleton /></template>);

    assert.dom('.cds--form-item').exists();
    assert.dom('.cds--label.cds--skeleton').exists();
    assert.dom('.cds--skeleton.cds--text-area').exists();
  });

  test('@hideLabel hides the label', async function (assert) {
    await render(<template><TextAreaSkeleton @hideLabel={{true}} /></template>);

    assert.dom('.cds--label').doesNotExist();
    assert.dom('.cds--skeleton.cds--text-area').exists();
  });
});
