/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { getOwner } from '@ember/owner';
import { initialScope } from '../services/feature-flags.ts';
import { Context, ContextConsumer } from './context.ts';

import type {
  FeatureFlagName,
  FeatureFlagScope,
} from '../services/feature-flags.ts';

/** The flags a `FeatureFlags` gives its block, as Carbon React's `FeatureFlagContext`. */
export const FeatureFlagsContext = new Context<FeatureFlagScope>(
  'FeatureFlags',
);

// For an app that doesn't register the service: Carbon React's flags.
let defaultScope: FeatureFlagScope | undefined;

/**
 * Carbon's feature flags where a component renders, as Carbon React's
 * `useFeatureFlag()` reads them: the nearest `FeatureFlags`' around it, else
 * the app's, from the `carbon.feature-flags` service. Render `marker` before
 * anything whose render reads a flag.
 */
export class ScopedFeatureFlags {
  readonly #component: object;
  readonly #consumer = new ContextConsumer(FeatureFlagsContext);

  constructor(component: object) {
    this.#component = component;
  }

  get marker() {
    return this.#consumer.marker;
  }

  get scope(): FeatureFlagScope {
    return (
      this.#consumer.value ??
      this.#service?.scope ??
      (defaultScope ??= initialScope())
    );
  }

  enabled(name: FeatureFlagName): boolean {
    return this.scope.enabled(name);
  }

  get #service() {
    return getOwner(this.#component)?.lookup('service:carbon.feature-flags');
  }
}
