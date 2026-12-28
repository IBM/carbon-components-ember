import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  click,
  find,
  focus,
  render,
  settled,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import FileUploads from '#src/components/ai-chat/file-uploads.gts';
import PromptLine from '#src/components/ai-chat/prompt-line.gts';
import PromptLineShell from '#src/components/ai-chat/prompt-line-shell.gts';

import type { FileUpload } from '#src/components/ai-chat/file-uploads.gts';
import type { PromptLineApi } from '#src/components/ai-chat/prompt-line.gts';

module('Integration | Component | ai-chat/PromptLineShell', (hooks) => {
  setupRenderingTest(hooks);

  test('it renders each named block in its own region', async function (assert) {
    await render(
      <template>
        <PromptLineShell>
          <:editor><textarea class="my-editor"></textarea></:editor>
          <:messageActions><button
              type="button"
              class="my-action"
            >Action</button></:messageActions>
          <:sendControl><button
              type="button"
              class="my-send"
            >Send</button></:sendControl>
        </PromptLineShell>
      </template>,
    );

    assert.dom('.cds-aichat-prompt-line-shell__text-area .my-editor').exists();
    assert
      .dom('.cds-aichat-prompt-line-shell__message-actions .my-action')
      .exists();
    assert.dom('.cds-aichat-prompt-line-shell__send-control .my-send').exists();
  });

  test('the --has-message-actions modifier only applies when the block is actually passed', async function (assert) {
    await render(<template><PromptLineShell /></template>);
    assert
      .dom('.cds-aichat-prompt-line-shell__input-container')
      .doesNotHaveClass(
        'cds-aichat-prompt-line-shell__input-container--has-message-actions',
      );
  });

  test('@expanded puts the actions after the editor, for Tab too', async function (assert) {
    await render(
      <template>
        <PromptLineShell @expanded={{true}}>
          <:editor><span class="marker">editor</span></:editor>
          <:messageActions><span class="marker">actions</span></:messageActions>
        </PromptLineShell>
      </template>,
    );

    const markers = document.querySelectorAll(
      '.cds-aichat-prompt-line-shell__text-and-actions .marker',
    );

    assert.strictEqual(markers[0]?.textContent, 'editor');
    assert.strictEqual(markers[1]?.textContent, 'actions');
    assert
      .dom('.cds-aichat-prompt-line-shell__input-container')
      .hasClass('cds-aichat-prompt-line-shell__input-container--expanded');
  });

  test('toggling @expanded keeps the editor, the actions and their focus', async function (assert) {
    class State {
      @tracked expanded = false;
    }
    const state = new State();

    class Host extends Component {
      state = state;
      <template>
        <PromptLineShell @expanded={{this.state.expanded}}>
          <:editor><textarea class="my-editor"></textarea></:editor>
          <:messageActions><button
              type="button"
              class="my-action"
            >Action</button></:messageActions>
        </PromptLineShell>
      </template>
    }

    await render(<template><Host /></template>);

    const editorBefore = document.querySelector('.my-editor');
    const actionBefore = document.querySelector('.my-action');

    assert.ok(editorBefore, 'precondition: editor rendered');

    await focus('.my-action');

    const blurred = () => assert.step('blur');

    if ('moveBefore' in document.body) {
      actionBefore?.addEventListener('blur', blurred);
    }

    for (const expanded of [true, false, true]) {
      state.expanded = expanded;
      await settled();

      assert.strictEqual(
        document.querySelector('.my-editor'),
        editorBefore,
        'the same editor DOM node survives an @expanded toggle',
      );
      assert.strictEqual(
        document.querySelector('.my-action'),
        actionBefore,
        'the same message-actions DOM node survives an @expanded toggle',
      );
      assert.dom('.my-action').isFocused();
      assert
        .dom(
          expanded
            ? '.cds-aichat-prompt-line-shell__message-actions'
            : '.cds-aichat-prompt-line-shell__text-area',
        )
        .matchesSelector(':last-child');
    }

    actionBefore?.removeEventListener('blur', blurred);
    assert.verifySteps([], 'moving them never blurs what has focus');

    assert
      .dom('.cds-aichat-prompt-line-shell__input-container')
      .hasClass('cds-aichat-prompt-line-shell__input-container--expanded');
  });

  test('@rounded, @hasError, and @disabled reflect to modifier classes', async function (assert) {
    await render(
      <template>
        <PromptLineShell
          @rounded={{true}}
          @hasError={{true}}
          @disabled={{true}}
        />
      </template>,
    );

    assert
      .dom('.cds-aichat-prompt-line-shell')
      .hasClass('cds-aichat-prompt-line-shell--rounded');
    assert
      .dom('.cds-aichat-prompt-line-shell')
      .hasClass('cds-aichat-prompt-line-shell--has-error');
    assert
      .dom('.cds-aichat-prompt-line-shell')
      .hasClass('cds-aichat-prompt-line-shell--disabled');
  });

  test('the expanded text area shows a ring for a keyboard focus of the editor only', async function (assert) {
    const disabled = tracked(false);
    const rich = tracked(false);
    let api!: PromptLineApi;
    const onReady = (value: PromptLineApi) => (api = value);

    await render(
      <template>
        <PromptLineShell @expanded={{true}}>
          <:editor>
            <PromptLine
              @disabled={{disabled.value}}
              @rich={{rich.value}}
              @onReady={{onReady}}
            />
          </:editor>
        </PromptLineShell>
        <button type="button" data-test-other>Other</button>
      </template>,
    );

    const field = () =>
      find(
        '.cds-aichat-prompt-line [role="textbox"], .cds-aichat-prompt-line textarea',
      )!;
    const hasRing = () =>
      getComputedStyle(find('.cds-aichat-prompt-line-shell__text-area')!)
        .outlineColor === 'rgb(15, 98, 254)';

    await focus(field());
    assert.true(hasRing(), 'focused from the keyboard');

    disabled.value = true;
    await settled();
    assert.false(hasRing(), 'disabled, so without focus');

    disabled.value = false;
    await settled();
    assert.true(hasRing(), 'given back the focus it had');

    rich.value = true;
    await settled();
    await waitUntil(() => api.getEditor() && api.hasFocus());
    await settled();
    assert.true(hasRing(), 'kept through the upgrade to the rich editor');

    await focus('[data-test-other]');
    assert.false(hasRing(), 'without focus');

    await click(field());
    assert.dom(field()).isFocused();
    assert.false(hasRing(), 'focused with the pointer');

    await click(field());
    await focus('[data-test-other]');
    await focus(field());
    assert.true(hasRing(), 'focused from the keyboard, after a second click');

    await focus('[data-test-other]');
    disabled.value = true;
    await settled();
    await click(field());
    disabled.value = false;
    await settled();
    await focus(field());
    assert.true(hasRing(), 'focused from the keyboard, after a disabled click');

    await focus('[data-test-other]');
    api.focus();
    await waitUntil(() => api.hasFocus());
    assert.false(hasRing(), 'focused by the app');

    await focus('[data-test-other]');
    await focus(field());
    assert.true(hasRing(), 'focused from the keyboard again');
  });

  test('files have room around them, which they need no argument for', async function (assert) {
    const uploads = tracked<FileUpload[]>([]);

    await render(
      <template>
        <PromptLineShell>
          <:fileUploads><FileUploads
              @uploads={{uploads.value}}
            /></:fileUploads>
        </PromptLineShell>
      </template>,
    );
    assert
      .dom('.cds-aichat-prompt-line-shell__file-uploads')
      .hasStyle({ marginTop: '0px' });

    uploads.value = [{ id: '1', file: new File([], 'a.log'), status: 'edit' }];
    await settled();
    assert
      .dom('.cds-aichat-prompt-line-shell__file-uploads')
      .hasStyle({ marginTop: '8px', maxHeight: '200px' });
  });
});
