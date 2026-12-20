import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render, fillIn, find, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { rawTimeout } from 'ember-concurrency';
import TextInput from '#src/components/text-input.gts';
import { waitForAnnouncement } from '../helpers';

module('Integration | Component | TextInput', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a labelled input', async function (assert) {
    await render(<template><TextInput @labelText="Name" /></template>);

    assert.dom('.cds--form-item').exists();
    assert.dom('input.cds--text-input').exists();
    assert.dom('label.cds--label').hasText('Name');
  });

  test('passes placeholder, disabled and readonly attributes to the input', async function (assert) {
    await render(
      <template>
        <TextInput @labelText="Name" placeholder="Search" disabled readonly />
      </template>,
    );

    assert
      .dom('input.cds--text-input')
      .hasAttribute('placeholder', 'Search')
      .hasAttribute('readonly')
      .isDisabled();
  });

  test('should hide the label visually when hideLabel is set', async function (assert) {
    await render(
      <template>
        <TextInput @labelText="Hidden" @hideLabel={{true}} />
      </template>,
    );

    assert.dom('label.cds--label').hasClass('cds--visually-hidden');
  });

  test('should render the defaultValue', async function (assert) {
    await render(
      <template><TextInput @defaultValue="Hello world" /></template>,
    );

    assert.dom('input.cds--text-input').hasValue('Hello world');
  });

  test('should default to type text', async function (assert) {
    await render(<template><TextInput /></template>);

    assert.dom('input.cds--text-input').hasAttribute('type', 'text');
  });

  test('takes a type attribute over its default', async function (assert) {
    await render(<template><TextInput type="password" /></template>);

    assert.dom('input.cds--text-input').hasAttribute('type', 'password');
  });

  test('should apply the size class', async function (assert) {
    await render(<template><TextInput @size="sm" /></template>);

    assert.dom('input.cds--text-input').hasClass('cds--text-input--sm');
  });

  test('should respect the disabled and readOnly arguments', async function (assert) {
    await render(<template><TextInput @disabled={{true}} /></template>);
    assert.dom('input.cds--text-input').isDisabled();

    // Disabled wins, as in Carbon React.
    await render(
      <template>
        <TextInput @labelText="Name" @disabled={{true}} @readOnly={{true}} />
      </template>,
    );
    assert.dom('input.cds--text-input').isDisabled();
    assert.dom('input.cds--text-input').doesNotHaveAttribute('readonly');
    assert
      .dom('.cds--text-input-wrapper')
      .doesNotHaveClass('cds--text-input-wrapper--readonly');
    assert
      .dom('.cds--label')
      .hasClass('cds--label--disabled')
      .doesNotHaveClass('cds--label--readonly');
  });

  test('an input handler hears the input event when typed into', async function (assert) {
    let received: Event | undefined;
    const handleInput = (event: Event) => (received = event);

    await render(<template><TextInput {{on "input" handleInput}} /></template>);

    await fillIn('input.cds--text-input', 'new value');

    assert.strictEqual(received?.type, 'input');
    assert.strictEqual(
      (received?.target as HTMLInputElement).value,
      'new value',
    );
  });

  test('a controlled @value follows an input handler', async function (assert) {
    const value = tracked('');
    const update = (event: Event) =>
      (value.value = (event.target as HTMLInputElement).value);

    await render(
      <template>
        <TextInput
          @id="name"
          @labelText="Name"
          @value={{value.value}}
          {{on "input" update}}
        />
      </template>,
    );

    await fillIn('#name', 'typed');
    assert.strictEqual(value.value, 'typed');
    assert.dom('#name').hasValue('typed');

    value.value = 'set from outside';
    await settled();
    assert.dom('#name').hasValue('set from outside');
  });

  test('should show the invalid state and message', async function (assert) {
    await render(
      <template>
        <TextInput @invalid={{true}} @invalidText="This field is required" />
      </template>,
    );
    assert.dom('input.cds--text-input').hasClass('cds--text-input--invalid');
    assert.dom('.cds--text-input__invalid-icon').exists();
    assert.dom('.cds--form-requirement').hasText('This field is required');
  });

  test('should show the warn state and message when not invalid', async function (assert) {
    await render(
      <template>
        <TextInput @warn={{true}} @warnText="Careful with this" />
      </template>,
    );

    assert.dom('input.cds--text-input').hasClass('cds--text-input--warning');
    assert.dom('.cds--form-requirement').hasText('Careful with this');
  });

  test('should prioritize the invalid state over the warn state', async function (assert) {
    await render(
      <template>
        <TextInput
          @invalid={{true}}
          @invalidText="Invalid"
          @warn={{true}}
          @warnText="Warn"
        />
      </template>,
    );

    assert.dom('.cds--form-requirement').hasText('Invalid');
  });

  test('should show the helper text when not invalid or warn', async function (assert) {
    await render(
      <template><TextInput @helperText="Optional field" /></template>,
    );

    assert.dom('.cds--form__helper-text').hasText('Optional field');
  });

  test('should show a character counter when enableCounter and maxCount are set', async function (assert) {
    await render(
      <template>
        <TextInput
          @defaultValue="hello"
          @enableCounter={{true}}
          @maxCount={{10}}
        />
      </template>,
    );

    assert.dom('.cds--text-input__label-counter').hasText('5/10');
  });

  test('renders an AI label in its decorator block with the decorator wrapper classes', async function (assert) {
    await render(
      <template>
        <TextInput @labelText="Name">
          <:decorator as |AILabel|><AILabel /></:decorator>
        </TextInput>
      </template>,
    );

    assert
      .dom('.cds--text-input__field-wrapper')
      .hasClass('cds--text-input__field-wrapper--decorator');
    assert
      .dom(
        '.cds--text-input__field-inner-wrapper--decorator .cds--ai-label__button--mini',
      )
      .exists('the yielded AI label is mini, as in Carbon React');
  });

  test('moves the invalid icon clear of an AI label', async function (assert) {
    await render(
      <template>
        <TextInput @labelText="Name" @invalid={{true}} @invalidText="Required">
          <:decorator as |AILabel|><AILabel /></:decorator>
        </TextInput>
      </template>,
    );
    assert.strictEqual(
      getComputedStyle(find('.cds--text-input__invalid-icon')!).insetInlineEnd,
      '40px',
      "Carbon's decorator offset applies, as the icon follows the input",
    );
  });

  test('attributes and {{on "click"}} go on the <input>, @className on the wrapper', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <TextInput
          @labelText="Email"
          @className="my-field"
          class="my-input"
          name="email"
          {{on "click" onClick}}
        />
      </template>,
    );

    assert.dom('.cds--text-input-wrapper').hasClass('my-field');
    assert
      .dom('input.cds--text-input')
      .hasClass('my-input')
      .hasAttribute('name');
    await click('input.cds--text-input');
    assert.strictEqual(clicks, 1);
  });

  test('links its invalid, warning and helper texts by id', async function (assert) {
    const input = 'input.cds--text-input';

    await render(
      <template>
        <TextInput
          @labelText="Name"
          @invalid={{true}}
          @invalidText="Required"
        />
      </template>,
    );
    const error = find('.cds--form-requirement')!;

    assert.dom(error).hasText('Required').hasAttribute('dir', 'auto');
    assert.dom(input).hasAttribute('aria-errormessage', error.id);
    assert.dom(input).hasAttribute('aria-describedby', error.id);

    await render(
      <template>
        <TextInput
          @labelText="Name"
          @warn={{true}}
          @warnText="Too short"
          @helperText="Your name"
        />
      </template>,
    );
    assert
      .dom(input)
      .hasAttribute('aria-describedby', find('.cds--form-requirement')!.id)
      .doesNotHaveAttribute('aria-errormessage');

    await render(
      <template>
        <TextInput @labelText="Name" @helperText="Your name" />
      </template>,
    );
    assert
      .dom(input)
      .hasAttribute('aria-describedby', find('.cds--form__helper-text')!.id);
  });

  test('a disabled or read-only input is neither invalid nor warning', async function (assert) {
    await render(
      <template>
        <TextInput
          @disabled={{true}}
          @invalid={{true}}
          @invalidText="Required"
        />
      </template>,
    );
    assert.dom('.cds--form-requirement').doesNotExist();
    assert.dom('input').doesNotHaveAttribute('aria-invalid');

    await render(
      <template>
        <TextInput @readOnly={{true}} @warn={{true}} @warnText="Too short" />
      </template>,
    );
    assert.dom('.cds--form-requirement').doesNotExist();
  });
  test('announces how many characters are left, then that the limit is reached, as Carbon React does', async function (assert) {
    await render(
      <template>
        <TextInput @labelText="Name" @enableCounter={{true}} @maxCount={{15}} />
      </template>,
    );
    const alert = '.cds--text-input__counter-alert';

    assert.dom('input').hasAttribute('maxlength', '15');
    assert.dom(alert).hasNoText();

    await fillIn('input', 'hello');
    // Emptied first and announced a second later, so screen readers read it.
    assert.dom(alert).hasNoText();
    const left = await waitForAnnouncement(alert);

    assert.strictEqual(left.text, '10 characters left.');
    assert.true(left.elapsed > 900, `announced after ${left.elapsed}ms`);

    await fillIn('input', 'hello world!!!');
    assert.strictEqual(
      (await waitForAnnouncement(alert)).text,
      '1 character left.',
    );

    await fillIn('input', 'hello world!!!!');
    assert.strictEqual(
      (await waitForAnnouncement(alert)).text,
      'Maximum characters reached.',
    );

    await fillIn('input', 'hi');
    assert.dom(alert).hasNoText();
  });

  test('drops an announcement the count leaves behind before it is made', async function (assert) {
    await render(
      <template><TextInput @labelText="Name" @maxCount={{15}} /></template>,
    );
    const alert = '.cds--text-input__counter-alert';

    await fillIn('input', 'hello');
    await fillIn('input', 'hi');
    await rawTimeout(1200);
    assert.dom(alert).hasNoText();
  });

  test('@translateWithId gives the counter its messages', async function (assert) {
    const translate = (
      id: string,
      args?: { count: number; maxCount: number },
    ) => `${id} ${args?.count}/${args?.maxCount}`;

    await render(
      <template>
        <TextInput
          @labelText="Name"
          @defaultValue="abc"
          @maxCount={{5}}
          @translateWithId={{translate}}
        />
      </template>,
    );

    assert.strictEqual(
      (await waitForAnnouncement('.cds--text-input__counter-alert')).text,
      'carbon.text-input.counter.characters.remaining 2/5',
    );
    assert.dom('input').doesNotHaveAttribute('maxlength');
  });

  test('@inline puts the label and the helper text in wrappers, as Carbon React', async function (assert) {
    await render(
      <template>
        <TextInput
          @labelText="Name"
          @helperText="Helper"
          @inline={{true}}
          @size="sm"
        />
      </template>,
    );

    assert
      .dom('.cds--text-input-wrapper')
      .hasClass('cds--text-input-wrapper--inline');
    assert
      .dom('label')
      .hasClass('cds--label--inline')
      .hasClass('cds--label--inline--sm');
    assert
      .dom('.cds--text-input__field-outer-wrapper')
      .hasClass('cds--text-input__field-outer-wrapper--inline');
    assert
      .dom('.cds--text-input-wrapper > .cds--text-input__label-helper-wrapper')
      .exists({ count: 2 });
    assert
      .dom(
        '.cds--text-input-wrapper > .cds--text-input__label-helper-wrapper:first-child > .cds--text-input__label-wrapper',
      )
      .exists();
    assert
      .dom(
        '.cds--text-input__label-helper-wrapper:last-child > .cds--form__helper-text',
      )
      .hasClass('cds--form__helper-text--inline')
      .hasText('Helper');
    assert
      .dom('.cds--text-input__field-outer-wrapper .cds--form__helper-text')
      .doesNotExist();
  });

  test('an invalid @inline field has the invalid text after the field, in the wrapper', async function (assert) {
    await render(
      <template>
        <TextInput
          @labelText="Name"
          @inline={{true}}
          @invalid={{true}}
          @invalidText="Too short"
        />
      </template>,
    );

    assert
      .dom('.cds--text-input-wrapper')
      .hasClass('cds--text-input-wrapper--inline--invalid');
    assert
      .dom(
        '.cds--text-input__label-helper-wrapper:last-child > .cds--form-requirement',
      )
      .hasText('Too short');
    assert
      .dom('.cds--text-input__field-outer-wrapper .cds--form-requirement')
      .doesNotExist();
  });

  test('a field that is not inline has no label-helper wrapper', async function (assert) {
    await render(
      <template><TextInput @labelText="Name" @helperText="Helper" /></template>,
    );

    assert.dom('.cds--text-input__label-helper-wrapper').doesNotExist();
    assert
      .dom('.cds--form__helper-text')
      .doesNotHaveClass('cds--form__helper-text--inline');
  });

  test('@size="xs" sets the size classes', async function (assert) {
    await render(
      <template><TextInput @labelText="Name" @size="xs" /></template>,
    );

    assert
      .dom('input')
      .hasClass('cds--text-input--xs')
      .hasClass('cds--layout--size-xs');
  });
});
