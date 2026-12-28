import type { SharedArgs } from './-shared.d.ts';

export interface OnlyEmberSignature {
  Args: SharedArgs & {
    value?: string;
    /** @default 'md' */
    size?: 'sm' | 'md';
    align?: string;
    /** @default false */
    label?: string;
    /** @default 'xl' */
    width?: 'sm' | 'lg';
    /** @default 'Any' */
    title?: string | object;
    /** @default true */
    open?: boolean;
    disabled?: boolean;
  };
}
export default class OnlyEmber {}
