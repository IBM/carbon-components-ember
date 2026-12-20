import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, fillIn, find, render } from '@ember/test-helpers';
import PasswordInput from '#src/components/password-input.gts';

module('Integration | Component | PasswordInput', (hooks) => {
  setupRenderingTest(hooks);

  test('should render a labelled input of type password', async function (assert) {
    await render(<template><PasswordInput @labelText="Password" /></template>);

    assert.dom('.cds--form-item').exists();
    assert.dom('input.cds--text-input.cds--password-input').exists();
    assert.dom('input.cds--text-input').hasAttribute('type', 'password');
    assert.dom('label.cds--label').hasText('Password');
  });

  test('should hide the label visually when hideLabel is set', async function (assert) {
    await render(
      <template>
        <PasswordInput @labelText="Hidden" @hideLabel={{true}} />
      </template>,
    );

    assert.dom('label.cds--label').hasClass('cds--visually-hidden');
  });

  test('should render the defaultValue', async function (assert) {
    await render(<template><PasswordInput @defaultValue="secret" /></template>);

    assert.dom('input.cds--text-input').hasValue('secret');
  });

  test('should apply the layout size class to the field wrapper', async function (assert) {
    await render(<template><PasswordInput @size="sm" /></template>);

    assert
      .dom('.cds--text-input__field-wrapper')
      .hasClass('cds--layout--size-sm');
    assert
      .dom('.cds--password-input-wrapper')
      .doesNotHaveClass('cds--layout--size-sm');
  });

  test('should support the xs layout size', async function (assert) {
    await render(<template><PasswordInput @size="xs" /></template>);

    assert
      .dom('.cds--text-input__field-wrapper')
      .hasClass('cds--layout--size-xs');
  });

  test('should respect the disabled and readOnly arguments', async function (assert) {
    await render(
      <template>
        <PasswordInput @disabled={{true}} @readOnly={{true}} />
      </template>,
    );

    // Disabled wins, as in Carbon React.
    assert.dom('input.cds--text-input').isDisabled();
    assert.dom('input.cds--text-input').doesNotHaveAttribute('readonly');
    assert
      .dom('.cds--text-input-wrapper')
      .doesNotHaveClass('cds--text-input-wrapper--readonly');
    assert
      .dom('button.cds--text-input--password__visibility__toggle')
      .isDisabled();
  });

  test('an input handler hears the input event when typed into', async function (assert) {
    let received: Event | undefined;
    const handleInput = (event: Event) => (received = event);

    await render(
      <template><PasswordInput {{on "input" handleInput}} /></template>,
    );

    await fillIn('input.cds--text-input', 'new value');

    assert.strictEqual(received?.type, 'input');
    assert.strictEqual(
      (received?.target as HTMLInputElement).value,
      'new value',
    );
  });

  test('should show the invalid state and message', async function (assert) {
    await render(
      <template>
        <PasswordInput
          @invalid={{true}}
          @invalidText="This field is required"
        />
      </template>,
    );
    assert.dom('input.cds--text-input').hasClass('cds--text-input--invalid');
    assert.dom('.cds--text-input__invalid-icon').exists();
    assert.dom('.cds--form-requirement').hasText('This field is required');
  });

  test('should show the warn state and message when not invalid', async function (assert) {
    await render(
      <template>
        <PasswordInput @warn={{true}} @warnText="Careful with this" />
      </template>,
    );

    assert.dom('input.cds--text-input').hasClass('cds--text-input--warning');
    assert.dom('.cds--form-requirement').hasText('Careful with this');
  });

  test('should show the helper text when not invalid or warn', async function (assert) {
    await render(
      <template><PasswordInput @helperText="Optional field" /></template>,
    );

    assert.dom('.cds--form__helper-text').hasText('Optional field');
  });

  test('should toggle the input type when the visibility button is clicked', async function (assert) {
    await render(<template><PasswordInput @labelText="Password" /></template>);
    assert
      .dom('button.cds--text-input--password__visibility__toggle svg')
      .exists();

    assert.dom('input.cds--text-input').hasAttribute('type', 'password');

    await click('button.cds--text-input--password__visibility__toggle');

    assert.dom('input.cds--text-input').hasAttribute('type', 'text');

    await click('button.cds--text-input--password__visibility__toggle');

    assert.dom('input.cds--text-input').hasAttribute('type', 'password');
  });

  test('should call onTogglePasswordVisibility when the toggle button is clicked', async function (assert) {
    let calls = 0;
    const handleToggle = () => calls++;

    await render(
      <template>
        <PasswordInput
          @labelText="Password"
          @onTogglePasswordVisibility={{handleToggle}}
        />
      </template>,
    );
    assert
      .dom('button.cds--text-input--password__visibility__toggle svg')
      .exists();
    await click('button.cds--text-input--password__visibility__toggle');

    assert.strictEqual(calls, 1);
  });

  test('should default to type text when the type argument is text', async function (assert) {
    await render(<template><PasswordInput @type="text" /></template>);

    assert.dom('input.cds--text-input').hasAttribute('type', 'text');
  });

  test('class, attributes and {{on "click"}} go on the <input>, where Carbon React puts className', async function (assert) {
    let clicks = 0;
    const onClick = () => clicks++;

    await render(
      <template>
        <PasswordInput
          @labelText="Password"
          class="my-input"
          autocomplete="current-password"
          {{on "click" onClick}}
        />
      </template>,
    );

    assert
      .dom('input.cds--password-input')
      .hasClass('my-input')
      .hasAttribute('autocomplete');
    await click('input.cds--password-input');
    assert.strictEqual(clicks, 1);
  });

  test('links its invalid, warning and helper texts by id', async function (assert) {
    const input = 'input.cds--password-input';

    await render(
      <template>
        <PasswordInput @labelText="Password" @helperText="8 characters" />
      </template>,
    );
    const helper = find('.cds--form__helper-text')!;

    assert.dom(helper).doesNotHaveAttribute('dir');
    assert.dom(input).hasAttribute('aria-describedby', helper.id);

    await render(
      <template>
        <PasswordInput
          @labelText="Password"
          @inline={{true}}
          @helperText="8 characters"
          @invalid={{true}}
          @invalidText="Too short"
        />
      </template>,
    );
    const error = find('.cds--form-requirement')!;

    assert
      .dom(input)
      .hasAttribute('aria-errormessage', error.id)
      .hasAttribute('aria-describedby', error.id);
  });

  test('passes placeholder, disabled and readonly attributes to the input', async function (assert) {
    await render(
      <template>
        <PasswordInput
          @labelText="Password"
          placeholder="Your password"
          disabled
          readonly
        />
      </template>,
    );

    assert
      .dom('input.cds--password-input')
      .hasAttribute('placeholder', 'Your password')
      .hasAttribute('readonly')
      .isDisabled();
  });

  test('an inline PasswordInput without a label leaves its label wrapper empty, as Carbon React', async function (assert) {
    await render(<template><PasswordInput @inline={{true}} /></template>);

    assert.true(
      find('.cds--text-input__label-helper-wrapper')?.matches(':empty'),
    );
  });

  test('@inline wraps the label and the helper text, as Carbon React', async function (assert) {
    await render(
      <template>
        <PasswordInput
          @labelText="Password"
          @helperText="Helper"
          @inline={{true}}
          @size="sm"
        />
      </template>,
    );

    assert
      .dom(
        '.cds--password-input-wrapper > .cds--text-input__label-helper-wrapper',
      )
      .exists({ count: 2 });
    assert
      .dom(
        '.cds--text-input__label-helper-wrapper:first-child > label.cds--label--inline.cds--label--inline--sm',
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
});
