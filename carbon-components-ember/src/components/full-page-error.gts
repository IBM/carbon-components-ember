/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Grid from './grid.gts';
import FullPageErrorIllustration from './-private/full-page-error-illustration.gts';

import type { TOC } from '@ember/component/template-only';

export interface FullPageErrorSignature {
  Element: HTMLDivElement;
  Args: {
    /** What went wrong, under the title. */
    description: string;
    /**
     * Picks the illustration.
     * @default 'custom'
     */
    kind?: 'custom' | '403' | '404';
    /** The error, above the title, such as `Error 404`. */
    label: string;
    /** The page's heading, such as `Page not found`. */
    title: string;
  };
  Blocks: {
    /** Content under the description, such as links back into the app. */
    default: [];
  };
}

/**
 * A whole page telling people the page they asked for isn't available, as
 * Carbon React's, which it exports from v12: usually a wrong URL (`404`) or
 * missing permissions (`403`).
 */
const FullPageError: TOC<FullPageErrorSignature> = <template>
  <div
    class="cds--full-page-error"
    ...attributes
    data-component-name="FullPageError"
    role="main"
  >
    <div class="cds--full-page-error__container">
      <Grid class="cds--full-page-error__grid" as |grid|>
        <grid.Column
          @sm={{4}}
          @md={{3}}
          @lg={{6}}
          class="cds--full-page-error__column"
        >
          <h1 class="cds--full-page-error__title">
            <span class="cds--full-page-error__label">
              <span aria-hidden="true">↳ </span>
              {{~@label~}}
            </span>
            <span>{{@title}}</span>
          </h1>
          <p class="cds--full-page-error__description">{{@description}}</p>
          <div class="cds--full-page-error__body">{{yield}}</div>
        </grid.Column>
        <grid.Column @sm={{4}} @md={{5}} @lg={{10}}>
          <div class="cds--full-page-error__svg-container">
            <FullPageErrorIllustration
              @kind={{@kind}}
              class="cds--full-page-error__svg cds--full-page-error__{{or
                  @kind
                  'custom'
                }}"
            />
          </div>
        </grid.Column>
      </Grid>
    </div>
  </div>
</template>;

export default FullPageError;
