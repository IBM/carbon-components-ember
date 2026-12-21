/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { ModalPresenceContext, Presence } from './-private/presence.ts';
import { ContextProvider } from '../utils/context.ts';

import type { PresenceScope } from './-private/presence.ts';

export interface ModalPresenceSignature {
  Args: {
    /**
     * Specify whether the Modal is currently open
     */
    open: boolean;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Renders its block only while `@open` is true, and after it turns false
 * until the `Modal` in it plays Carbon's exit animation, as Carbon React's
 * does. That modal opens and closes with it, so leave out its own `@open`. It
 * renders no element.
 *
 * ```gjs
 * import { Modal, ModalPresence } from 'carbon-components-ember/components';
 *
 * <template>
 *   <ModalPresence @open={{this.open}}>
 *     <Modal @modalHeading="Add a custom domain" @onRequestClose={{this.close}}>…</Modal>
 *   </ModalPresence>
 * </template>
 * ```
 */
export default class ModalPresence extends Component<ModalPresenceSignature> {
  presence = new Presence(() => this.args.open);

  provider = new ContextProvider(ModalPresenceContext, (): PresenceScope => ({
    presence: this.presence,
    autoEnable: true,
  }));

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's, it renders no element
  <template>
    {{~#if this.presence.isPresent~}}
      {{~this.provider.start~}}
      {{~yield~}}
      {{~this.provider.end~}}
    {{~/if~}}
  </template>
}
