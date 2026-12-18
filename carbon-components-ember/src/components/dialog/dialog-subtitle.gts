/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import Text from '../text.gts';

import type Dialog from '../dialog.gts';
import type { TextSignature } from '../text.gts';

export interface DialogSubtitleSignature {
  Element: TextSignature['Element'];
  Args: {
    /** @internal The dialog, bound by `Dialog`, whose body the subtitle names. */
    dialog?: Dialog;
    /** Specify an optional id for the subtitle element */
    id?: string;
  };
  Blocks: {
    /** The subtitle. */
    default: [];
  };
}

/**
 * A `Dialog`'s subtitle, shown above its title. It names the dialog's body
 * when that scrolls, in place of the title.
 */
export default class DialogSubtitle extends Component<DialogSubtitleSignature> {
  guid = guidFor(this);

  get id() {
    return (
      this.args.id ??
      `cds--dialog-header__label--${this.args.dialog?.guid ?? this.guid}`
    );
  }

  register = modifier((_label: HTMLElement, [id]: [string]) =>
    this.args.dialog?.registerSubtitle(id),
  );

  <template>
    <Text
      @as="h2"
      class="cds--dialog-header__label"
      ...attributes
      id={{this.id}}
      {{this.register this.id}}
    >{{yield}}</Text>
  </template>
}
