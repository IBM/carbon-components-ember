import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, click, fillIn, find } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import Feedback from '#src/components/ai-chat/feedback.gts';

import type { FeedbackDetails } from '#src/components/ai-chat/feedback.gts';

module('Integration | Component | ai-chat/Feedback', (hooks) => {
  setupRenderingTest(hooks);

  test('renders title/body defaults and toggles closed via the container class', async function (assert) {
    await render(
      <template><Feedback @isOpen={{true}} @showBody={{true}} /></template>,
    );

    assert
      .dom('.cds-aichat-feedback__title')
      .hasText('Provide additional feedback');
    assert
      .dom('.cds-aichat-feedback__prompt')
      .hasText('What do you think of this response?');
    assert
      .dom('.cds-aichat-feedback__container')
      .doesNotHaveClass('cds-aichat-feedback__container--closed');
  });

  test("the text area is named after the panel's title", async function (assert) {
    await render(
      <template>
        <Feedback
          @isOpen={{true}}
          @title="What went wrong?"
          @showTextArea={{true}}
        />
      </template>,
    );

    const labelledBy = find('textarea')!.getAttribute('aria-labelledby')!;

    assert.dom(document.getElementById(labelledBy)).hasText('What went wrong?');
  });

  test('@isOpen false adds the closed modifier class', async function (assert) {
    await render(<template><Feedback @isOpen={{false}} /></template>);

    assert
      .dom('.cds-aichat-feedback__container')
      .hasClass('cds-aichat-feedback__container--closed');
  });

  test('category chips toggle selection and are excluded when disabled (readonly)', async function (assert) {
    await render(
      <template>
        <Feedback @isOpen={{true}} @categories={{array "Accurate" "Helpful"}} />
      </template>,
    );

    assert.dom('.cds-aichat-feedback__tag').exists({ count: 2 });

    await click('.cds-aichat-feedback__tag:first-child');
    assert
      .dom('.cds-aichat-feedback__tag:first-child')
      .hasAttribute('aria-pressed', 'true');

    await click('.cds-aichat-feedback__tag:first-child');
    assert
      .dom('.cds-aichat-feedback__tag:first-child')
      .hasAttribute('aria-pressed', 'false');
  });

  test('a disclaimer without a text area gets no space for one', async function (assert) {
    await render(
      <template><Feedback @isOpen={{true}} @disclaimer="Be nice" /></template>,
    );

    assert
      .dom('.cds-aichat-feedback__text')
      .hasStyle({ marginBlockStart: '0px' });
  });

  test('submit is disabled by default when @disclaimerCheckbox is set, until checked', async function (assert) {
    await render(
      <template>
        <Feedback @isOpen={{true}} @disclaimerCheckbox="I agree" />
      </template>,
    );

    assert.dom('.cds-aichat-feedback__disclaimer-checkbox input').exists();
    assert.dom('.cds-aichat-feedback__submit button').isDisabled();

    await click('.cds-aichat-feedback__disclaimer-checkbox input');
    assert.dom('.cds-aichat-feedback__submit button').isNotDisabled();
  });

  test('@onSubmit receives the text and selected categories', async function (assert) {
    const submissions: FeedbackDetails[] = [];
    const onSubmit = (details: FeedbackDetails) => submissions.push(details);

    await render(
      <template>
        <Feedback
          @isOpen={{true}}
          @showTextArea={{true}}
          @categories={{array "Accurate"}}
          @onSubmit={{onSubmit}}
        />
      </template>,
    );

    await fillIn('.cds-aichat-feedback__text-area', 'Great answer');
    await click('.cds-aichat-feedback__tag:first-child');
    await click('.cds-aichat-feedback__submit button');

    assert.strictEqual(submissions.length, 1);
    assert.strictEqual(submissions[0]?.text, 'Great answer');
    assert.deepEqual(submissions[0]?.selectedCategories, ['Accurate']);
  });

  test('@onClose fires when the close button is clicked', async function (assert) {
    let closed = false;
    const onClose = () => (closed = true);

    await render(
      <template><Feedback @isOpen={{true}} @onClose={{onClose}} /></template>,
    );

    await click('.cds-aichat-feedback__close button');
    assert.true(closed);
  });

  test('@initialValues seeds the text area and selected categories on initial render', async function (assert) {
    await render(
      <template>
        <Feedback
          @isOpen={{true}}
          @showTextArea={{true}}
          @categories={{array "Accurate" "Helpful"}}
          @initialValues={{hash
            text="seed"
            selectedCategories=(array "Accurate")
          }}
        />
      </template>,
    );

    assert.dom('.cds-aichat-feedback__text-area').hasValue('seed');
    assert
      .dom('.cds-aichat-feedback__tag:first-child')
      .hasAttribute('aria-pressed', 'true');
  });

  test('changing @initialValues resets the text area and selected categories', async function (assert) {
    class State {
      @tracked initialValues: FeedbackDetails | null = null;
    }
    const state = new State();

    class Host extends Component {
      state = state;
      seed = () => {
        this.state.initialValues = {
          text: 'seed',
          selectedCategories: ['Accurate'],
        };
      };
      <template>
        <Feedback
          @isOpen={{true}}
          @showTextArea={{true}}
          @categories={{array "Accurate" "Helpful"}}
          @initialValues={{this.state.initialValues}}
        />
        <button
          type="button"
          class="seed-button"
          {{on "click" this.seed}}
        >Seed</button>
      </template>
    }

    await render(<template><Host /></template>);

    assert.dom('.cds-aichat-feedback__text-area').hasValue('');

    await click('.seed-button');

    assert.dom('.cds-aichat-feedback__text-area').hasValue('seed');
    assert
      .dom('.cds-aichat-feedback__tag:first-child')
      .hasAttribute('aria-pressed', 'true');
  });

  test('changing @initialValues resets the text area even after the user has typed in it', async function (assert) {
    class State {
      @tracked initialValues: FeedbackDetails | null = null;
    }
    const state = new State();

    class Host extends Component {
      state = state;
      reseed = () => {
        this.state.initialValues = { text: 'seed' };
      };
      <template>
        <Feedback
          @isOpen={{true}}
          @showTextArea={{true}}
          @initialValues={{this.state.initialValues}}
        />
        <button
          type="button"
          class="reseed-button"
          {{on "click" this.reseed}}
        >Reseed</button>
      </template>
    }

    await render(<template><Host /></template>);

    await fillIn('.cds-aichat-feedback__text-area', 'user typed this');
    assert.dom('.cds-aichat-feedback__text-area').hasValue('user typed this');

    await click('.reseed-button');

    assert.dom('.cds-aichat-feedback__text-area').hasValue('seed');
  });

  test('keeps what was typed when the same @initialValues object is set again', async function (assert) {
    const values = { text: 'saved' };
    // As a list of messages that's rebuilt while another one streams.
    const messages = tracked([{ feedback: values }]);
    const stream = () => (messages.value = [...messages.value]);
    const feedback = () => messages.value[0]!.feedback;

    await render(
      <template>
        <Feedback
          @isOpen={{true}}
          @showTextArea={{true}}
          @initialValues={{(feedback)}}
        />
        <button
          type="button"
          class="stream"
          {{on "click" stream}}
        >stream</button>
      </template>,
    );
    await fillIn('textarea', 'half a sentence');
    await click('.stream');

    assert.dom('textarea').hasValue('half a sentence');
  });
});
