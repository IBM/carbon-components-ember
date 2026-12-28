/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import captureElement from '../../modifiers/capture-element.ts';
import Button from '../button.gts';
import Add from '../icons/add.ts';

import type { ChatUploadConfig } from '../../services/ai-chat-session.ts';
import type SessionShell from './session-shell.gts';

export interface SessionShellAddFilesSignature {
  Args: {
    shell: SessionShell;
    upload: ChatUploadConfig;
  };
}

/** The button beside `SessionShell`'s input that adds files to a message. */
export default class SessionShellAddFiles extends Component<SessionShellAddFilesSignature> {
  #input?: HTMLInputElement;

  get maxFiles() {
    return this.args.upload.maxFiles ?? Infinity;
  }

  get isDisabled() {
    const { isReadonly, uploads } = this.args.shell.session;

    return isReadonly || uploads.length >= this.maxFiles;
  }

  get takesSeveral() {
    return this.maxFiles > 1;
  }

  setInput = (element: HTMLElement) => {
    this.#input = element as HTMLInputElement;
  };

  openPicker = () => {
    this.#input?.click();
  };

  addFiles = (event: Event) => {
    const input = event.target as HTMLInputElement;
    const files = [...(input.files ?? [])];

    // So the same file can be added again.
    input.value = '';

    if (files.length) {
      this.args.shell.addFiles(files, this.args.upload);
    }
  };

  // eslint-disable-next-line ember/template-require-splattributes -- only SessionShell renders it, and passes it none
  <template>
    <input
      type="file"
      hidden
      aria-label={{@shell.defaultText "add-files"}}
      accept={{@upload.accept}}
      multiple={{this.takesSeveral}}
      disabled={{this.isDisabled}}
      {{captureElement this.setInput}}
      {{on "change" this.addFiles}}
    />
    <Button
      @kind="ghost"
      @hasIconOnly={{true}}
      @autoAlign={{true}}
      @size="sm"
      @disabled={{this.isDisabled}}
      @iconDescription={{@shell.defaultText "add-files"}}
      {{on "click" this.openPicker}}
    >
      <Add @size={{16}} />
    </Button>
  </template>
}
