/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';
import IconButton from '../icon-button.gts';
import Close from '../icons/close.ts';

import type FeatureFlagsService from '../../services/feature-flags.ts';

export interface ModalCloseButtonSignature {
  Element: HTMLDivElement;
  Args: {
    label: string;
    onClick: (event: MouseEvent) => void;
    /** A class for the button. */
    className?: string;
    /** A class for its icon. */
    iconClassName?: string;
  };
}

// A modal header's close button, as Carbon React's Modal and ModalHeader
// render it.
export default class ModalCloseButton extends Component<ModalCloseButtonSignature> {
  @service('carbon.feature-flags') declare featureFlags: FeatureFlagsService;

  get size() {
    return this.featureFlags.enabled('enable-v12-release') ? 'md' : undefined;
  }

  <template>
    <div class="cds--modal-close-button" ...attributes>
      <IconButton
        class="cds--modal-close {{@className}}"
        aria-label={{@label}}
        @label={{@label}}
        @align="left"
        @size={{this.size}}
        {{on "click" @onClick}}
      >
        <Close
          @size="20"
          @svgClass="cds--modal-close__icon {{@iconClassName}}"
        />
      </IconButton>
    </div>
  </template>
}
