/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { ContextProvider } from '../../utils/context.ts';
import { StackContext, TearsheetStack } from './-tearsheet-stack.ts';

export interface StackProviderSignature {
  Args: {
    /**
     * How far each tearsheet sits behind the one in front of it: `sm`, `md`
     * or `lg`.
     * @default 'lg'
     */
    stackStepSize?: 'sm' | 'md' | 'lg';
  };
  Blocks: {
    /** The tearsheets that stack. */
    default: [];
  };
}

/**
 * Stacks the Tearsheets inside it: each one behind the last opened shrinks
 * and dims, as Carbon React's `StackProvider`.
 */
export default class StackProvider extends Component<StackProviderSignature> {
  stack = new TearsheetStack(this, () => this.args.stackStepSize ?? 'lg');
  provider = new ContextProvider(StackContext, () => this.stack);

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's, it renders no element
  <template>
    {{~this.provider.start~}}
    {{~yield~}}
    {{~this.provider.end~}}
  </template>
}
