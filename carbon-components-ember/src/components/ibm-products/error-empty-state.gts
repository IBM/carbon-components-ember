/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import EmptyStateContent from './-empty-state-content.gts';
import EmptyStateIllustration from './-empty-state-illustration.gts';
import './empty-state.scss';

import type { TOC } from '@ember/component/template-only';
import type { EmptyStateIllustrationSignature } from './-empty-state-illustration.gts';
import type { EmptyStateSignature } from './empty-state.gts';

export interface ErrorEmptyStateSignature {
  Element: HTMLDivElement;
  Args: Omit<EmptyStateSignature['Args'], 'illustration'> & {
    /**
     * The page's theme, for the illustration's colors: `light` or `dark`.
     * @default 'light'
     */
    illustrationTheme?: EmptyStateIllustrationSignature['Args']['theme'];
  };
  Blocks: EmptyStateSignature['Blocks'];
}

/**
 * An `EmptyState` with Carbon for IBM Products' error illustration, for
 * when something went wrong.
 */
const ErrorEmptyState: TOC<ErrorEmptyStateSignature> = <template>
  <div
    class="c4p--empty-state c4p--empty-state-position--{{or
        @illustrationPosition
        'top'
      }}
      c4p--empty-state-type--error"
    ...attributes
  >
    <EmptyStateIllustration
      @kind="error"
      @theme={{@illustrationTheme}}
      @size={{or @size "lg"}}
      @alt={{or @illustrationDescription @title}}
    />
    <EmptyStateContent
      @action={{@action}}
      @link={{@link}}
      @size={{or @size "lg"}}
      @headingAs={{@headingAs}}
      @subtitle={{@subtitle}}
      @title={{@title}}
      @hasSubtitleBlock={{has-block "subtitle"}}
    >
      <:subtitle>{{yield to="subtitle"}}</:subtitle>
    </EmptyStateContent>
  </div>
</template>;

export default ErrorEmptyState;
