/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { ComposedModalState } from './-private/composed-modal-state.ts';
import { ComposedModalPresenceContext, Presence } from './-private/presence.ts';
import { ContextProvider } from '../utils/context.ts';

import type { ComposedModalPresenceScope } from './-private/presence.ts';

export interface ComposedModalPresenceSignature {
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
 * Renders its block only while the `ComposedModal` in it is open, and after
 * it closes until it plays Carbon's exit animation, as Carbon React's does.
 * That modal opens with `@open`, so leave out its own, and closes when
 * `@open` turns false or it closes itself. It renders no element.
 *
 * ```gjs
 * import { ComposedModal, ComposedModalPresence } from 'carbon-components-ember/components';
 *
 * <template>
 *   <ComposedModalPresence @open={{this.open}}>
 *     <ComposedModal @onClose={{this.close}} as |ModalHeader ModalBody ModalFooter|>…</ComposedModal>
 *   </ComposedModalPresence>
 * </template>
 * ```
 */
export default class ComposedModalPresence extends Component<ComposedModalPresenceSignature> {
  // A modal with no `@onClose` closes itself, so it shares this.
  state = new ComposedModalState(() => this.args.open);

  presence = new Presence(() => this.state.isOpen);

  provider = new ContextProvider(
    ComposedModalPresenceContext,
    (): ComposedModalPresenceScope => ({
      presence: this.presence,
      state: this.state,
      autoEnable: true,
    }),
  );

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's, it renders no element
  <template>
    {{~#if this.presence.isPresent~}}
      {{~this.provider.start~}}
      {{~yield~}}
      {{~this.provider.end~}}
    {{~/if~}}
  </template>
}
