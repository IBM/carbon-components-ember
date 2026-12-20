/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type { TOC } from '@ember/component/template-only';

export interface SliderHandleSignature {
  Element: SVGSVGElement;
}

export const LowerHandle: TOC<SliderHandleSignature> = <template>
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="0 0 16 24"
    class="cds--slider__thumb-icon cds--slider__thumb-icon--lower"
    ...attributes
  >
    <path
      d="M15.08 6.46H16v11.08h-.92zM4.46 17.54c-.25 0-.46-.21-.46-.46V6.92a.465.465 0 0 1 .69-.4l8.77 5.08a.46.46 0 0 1 0 .8l-8.77 5.08c-.07.04-.15.06-.23.06Z"
    />
    <path fill="none" d="M-4 0h24v24H-4z" />
  </svg>
</template>;

export const LowerHandleFocus: TOC<SliderHandleSignature> = <template>
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="0 0 16 24"
    class="cds--slider__thumb-icon cds--slider__thumb-icon--lower cds--slider__thumb-icon--focus"
    ...attributes
  >
    <path
      d="M15.08 6.46H16v11.08h-.92zM4.46 17.54c-.25 0-.46-.21-.46-.46V6.92a.465.465 0 0 1 .69-.4l8.77 5.08a.46.46 0 0 1 0 .8l-8.77 5.08c-.07.04-.15.06-.23.06Z"
    />
    <path fill="none" d="M-4 0h24v24H-4z" />
    <path d="M15.08 0H16v6.46h-.92z" />
    <path d="M0 0h.92v24H0zM15.08 0H16v24h-.92z" />
    <path d="M0 .92V0h16v.92zM0 24v-.92h16V24z" />
  </svg>
</template>;

export const UpperHandle: TOC<SliderHandleSignature> = <template>
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="0 0 16 24"
    class="cds--slider__thumb-icon cds--slider__thumb-icon--upper"
    ...attributes
  >
    <path
      d="M0 6.46h.92v11.08H0zM11.54 6.46c.25 0 .46.21.46.46v10.15a.465.465 0 0 1-.69.4L2.54 12.4a.46.46 0 0 1 0-.8l8.77-5.08c.07-.04.15-.06.23-.06Z"
    />
    <path fill="none" d="M-4 0h24v24H-4z" />
  </svg>
</template>;

export const UpperHandleFocus: TOC<SliderHandleSignature> = <template>
  <svg
    xmlns="http://www.w3.org/2000/svg"
    viewBox="0 0 16 24"
    class="cds--slider__thumb-icon cds--slider__thumb-icon--upper cds--slider__thumb-icon--focus"
    ...attributes
  >
    <path
      d="M0 6.46h.92v11.08H0zM11.54 6.46c.25 0 .46.21.46.46v10.15a.465.465 0 0 1-.69.4L2.54 12.4a.46.46 0 0 1 0-.8l8.77-5.08c.07-.04.15-.06.23-.06Z"
    />
    <path fill="none" d="M-4 0h24v24H-4z" />
    <path d="M.92 24H0v-6.46h.92z" />
    <path d="M16 24h-.92V0H16zM.92 24H0V0h.92z" />
    <path d="M16 23.08V24H0v-.92zM16 0v.92H0V0z" />
  </svg>
</template>;
