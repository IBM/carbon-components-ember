/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { service } from '@ember/service';
import { ContextBridge } from '../utils/context.ts';

import type LayersService from '../services/layers.ts';

export interface PortalSignature {
  Args: {
    /**
     * Provide a DOM node to render the portal's content into. Defaults to
     * the topmost open `Modal`, so the content can be used over it, else the
     * `carbon.layers` service's `root`, else `document.body`. Without it, the
     * content renders again whenever a modal opens or closes; pass one to
     * keep it in place. With an open modal of its own, it stays below that
     * one.
     */
    container?: HTMLElement;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Helper component for rendering content within a portal. By default, the
 * portal will render into the topmost open `Modal`, else the `carbon.layers`
 * service's `root`, else `document.body`. You can customize this behavior
 * with the `@container` argument. Any content yielded to this component will
 * be rendered inside of the container, and still sees the `Layer`, `Theme` and
 * `FeatureFlags` around the portal, as in Carbon React.
 */
export default class Portal extends Component<PortalSignature> {
  @service('carbon.layers') declare layers: LayersService;

  bridge = new ContextBridge();

  get destination() {
    return this.args.container ?? this.layers.targetOutside(this.bridge.holds);
  }

  // eslint-disable-next-line ember/template-require-splattributes -- renders its block elsewhere; no element of its own
  <template>
    {{~this.bridge.outer~}}
    {{#in-element this.destination insertBefore=null}}
      {{~(this.bridge.start)~}}
      {{~yield~}}
      {{~(this.bridge.end)~}}
    {{/in-element}}
  </template>
}
