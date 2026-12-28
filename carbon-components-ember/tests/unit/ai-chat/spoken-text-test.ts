import { module, test } from 'qunit';
import { spokenText } from '#src/components/ai-chat/-spoken-text.ts';

module('Unit | ai-chat/spoken-text', function () {
  test("reads an element's text, leaving out what a screen reader mustn't", function (assert) {
    const element = document.createElement('div');

    element.innerHTML = `
      <div class="cds-aichat-message-byline">Assistant</div>
      <p>One
        <b>two</b></p><p>three</p>
      <button>Copy</button><span role="button">Show</span>
      <span aria-hidden="true">|</span><span hidden>secret</span>
      <img alt="a chart" src="data:,"><input value="four"><input placeholder="five">
      <input type="checkbox" value="on"><textarea>six</textarea>
      <section aria-label="Sources"><a href="#x">seven</a></section>`;
    document.querySelector('#ember-testing')!.append(element);

    assert.strictEqual(
      spokenText(element),
      'One two three a chart four five six Sources seven',
    );

    element.remove();
  });
});
