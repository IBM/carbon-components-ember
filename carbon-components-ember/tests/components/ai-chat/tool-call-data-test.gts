import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render } from '@ember/test-helpers';
import ToolCallData from '#src/components/ai-chat/tool-call-data.gts';

module('Integration | Component | ai-chat/ToolCallData', (hooks) => {
  setupRenderingTest(hooks);

  test('it labels the tool, its input and its output', async function (assert) {
    await render(
      <template>
        <ToolCallData @toolName="kb_search" data-test-data>
          <:description>Searches the knowledge base.</:description>
          <:input>query</:input>
          <:output>result</:output>
        </ToolCallData>
      </template>,
    );

    assert.dom('[data-test-data]').hasClass('cds-aichat-tool-call-data');
    assert
      .dom('.cds-aichat-tool-call-data__description')
      .hasText('Searches the knowledge base.')
      .isVisible();
    assert
      .dom('.cds-aichat-tool-call-data__tool-name')
      .hasText('Toolkb_search');
    assert.dom('.cds-aichat-tool-call-data__input').hasText('Inputquery');
    assert.dom('.cds-aichat-tool-call-data__output').hasText('Outputresult');
    assert.dom('.cds-aichat-tool-call-data__label').exists({ count: 3 });
  });

  test('the label arguments replace the English', async function (assert) {
    await render(
      <template>
        <ToolCallData
          @toolName="kb_search"
          @toolLabelText="Outil"
          @inputLabelText="Entrée"
          @outputLabelText="Sortie"
        >
          <:input>query</:input>
          <:output>result</:output>
        </ToolCallData>
      </template>,
    );

    assert
      .dom(
        '.cds-aichat-tool-call-data__tool-name .cds-aichat-tool-call-data__label',
      )
      .hasText('Outil');
    assert
      .dom(
        '.cds-aichat-tool-call-data__input .cds-aichat-tool-call-data__label',
      )
      .hasText('Entrée');
    assert
      .dom(
        '.cds-aichat-tool-call-data__output .cds-aichat-tool-call-data__label',
      )
      .hasText('Sortie');
  });

  test('it hides the sections it has no content for', async function (assert) {
    await render(
      <template>
        <ToolCallData>
          <:output>result</:output>
        </ToolCallData>
      </template>,
    );

    assert.dom('.cds-aichat-tool-call-data__description').isNotVisible();
    assert.dom('.cds-aichat-tool-call-data__tool-name').doesNotExist();
    assert.dom('.cds-aichat-tool-call-data__input').isNotVisible();
    assert.dom('.cds-aichat-tool-call-data__output').isVisible();
  });

  test('it renders nothing inside without any content', async function (assert) {
    await render(<template><ToolCallData data-test-data /></template>);

    assert.dom('[data-test-data]').exists();
    assert.strictEqual(
      document.querySelector('[data-test-data]')?.childElementCount,
      0,
    );
  });

  test("the last section has no space below it, as upstream's", async function (assert) {
    await render(
      <template>
        <ToolCallData @toolName="kb_search">
          <:input>query</:input>
          <:output>result</:output>
        </ToolCallData>
      </template>,
    );

    const padding = (selector: string) =>
      getComputedStyle(document.querySelector(selector)!).paddingBlockEnd;

    assert.strictEqual(padding('.cds-aichat-tool-call-data__input'), '16px');
    assert.strictEqual(padding('.cds-aichat-tool-call-data__output'), '0px');
  });
});
