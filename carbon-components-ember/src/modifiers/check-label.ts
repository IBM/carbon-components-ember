/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Modifier from 'ember-modifier';
import { warn } from '@ember/debug';
import { getOwner } from '@ember/owner';
import { readContext } from '../utils/context.ts';
import { FeatureFlagsContext } from '../utils/feature-flags.ts';

function isInteractive(node: Element): boolean {
  if (
    !(node instanceof HTMLElement) ||
    node.tabIndex < 0 ||
    node.matches(':disabled')
  ) {
    return false;
  }

  if (node instanceof HTMLAnchorElement) {
    return Boolean(node.href) && node.rel !== 'ignore';
  }

  return !(node instanceof HTMLInputElement && node.type === 'hidden');
}

// The modifier needs an owner for the app's flags even on template-only
// components such as FormGroup.
export default class CheckLabel extends Modifier<{
  Element: HTMLElement;
  Args: { Positional: [string] };
}> {
  override modify(element: HTMLElement, [component]: [string]) {
    if (!Array.from(element.querySelectorAll('*')).some(isInteractive)) {
      return;
    }

    const flags =
      readContext(FeatureFlagsContext, element) ??
      getOwner(this)!.lookup('service:carbon.feature-flags');
    const message = `${component} labels must not contain interactive content. Render it beside the label or in the decorator block when available.`;

    if (flags.enabled('enable-v12-release')) {
      throw new Error(message);
    }

    warn(message, false, { id: 'carbon.interactive-label' });
  }
}
