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

export interface DialogTitleSignature {
  Element: TextSignature['Element'];
  Args: {
    /** @internal The dialog, bound by `Dialog`, which the title names. */
    dialog?: Dialog;
    /** Specify an optional id for the title element */
    id?: string;
  };
  Blocks: {
    /** The title. */
    default: [];
  };
}

/**
 * A `Dialog`'s title. It names the dialog, unless the dialog has an
 * `aria-label` or `aria-labelledby` of its own.
 */
export default class DialogTitle extends Component<DialogTitleSignature> {
  guid = guidFor(this);

  get id() {
    return (
      this.args.id ??
      `cds--dialog-header__heading--${this.args.dialog?.guid ?? this.guid}`
    );
  }

  // The dialog points to the title from its `aria-labelledby`.
  register = modifier((_heading: HTMLElement, [id]: [string]) =>
    this.args.dialog?.registerTitle(id),
  );

  <template>
    <Text
      @as="h2"
      id={{this.id}}
      class="cds--dialog-header__heading"
      ...attributes
      {{this.register this.id}}
    >{{yield}}</Text>
  </template>
}
