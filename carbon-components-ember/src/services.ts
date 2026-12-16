/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

const services = import.meta.glob<{ default: unknown }>('./services/*.ts', {
  eager: true,
});

const name = (path: string) => path.slice('./services/'.length, -'.ts'.length);

/**
 * Every service the components look up, keyed as `App#modules` takes them, for
 * an app whose resolver sees only `modules` (no Embroider compat layer):
 * `modules = { ...serviceModules }`.
 */
export const serviceModules = Object.fromEntries(
  Object.entries(services).map(([path, module]) => [
    `./services/carbon/${name(path)}`,
    module,
  ]),
);

/**
 * The services' names, as an ember-engines engine and its host list them in
 * `dependencies.services`.
 */
export const serviceNames = Object.keys(services).map(
  (path) => `carbon.${name(path)}`,
);
