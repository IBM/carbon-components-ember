import { nonce } from './csp.ts';

import type { TOC } from '@ember/component/template-only';

export interface FloatingLayoutSignature {
  Args: {
    /**
     * `clipped` puts what it yields below the bottom of a box that clips it,
     * so `hide()` hides what floats from it (`overflow: clip`, as focus would
     * scroll `hidden`). `bottom` pins it near the bottom of the test
     * container, where there's little room below.
     */
    layout: 'clipped' | 'bottom';
  };
  Blocks: {
    default: [];
  };
}

/** Lays out what a floating test positions something next to. */
export const FloatingLayout: TOC<FloatingLayoutSignature> = <template>
  <style nonce={{nonce}}>
    .floating-layout-test--clipped {
      overflow: clip;
      block-size: 2rem;
    }

    .floating-layout-test--clipped::before {
      display: block;
      block-size: 4rem;
      content: "";
    }

    .floating-layout-test--bottom {
      position: fixed;
      inset-inline: 0;
      inset-block-end: 2rem;
    }
  </style>
  <div class="floating-layout-test--{{@layout}}">
    {{yield}}
  </div>
</template>;
