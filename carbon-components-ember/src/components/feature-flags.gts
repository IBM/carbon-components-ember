/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { createScope } from '@carbon/feature-flags';
import { ContextProvider } from '../utils/context.ts';
import {
  FeatureFlagsContext,
  ScopedFeatureFlags,
} from '../utils/feature-flags.ts';

import type {
  FeatureFlagName,
  FeatureFlagScope,
} from '../services/feature-flags.ts';

const ARG_TO_FLAG = {
  enableV12Release: 'enable-v12-release',
  enableV12TileDefaultIcons: 'enable-v12-tile-default-icons',
  enableV12TileRadioIcons: 'enable-v12-tile-radio-icons',
  enableV12Overflowmenu: 'enable-v12-overflowmenu',
  enableTreeviewControllable: 'enable-treeview-controllable',
  enableFocusWrapWithoutSentinels: 'enable-focus-wrap-without-sentinels',
  enableDialogElement: 'enable-dialog-element',
  enableV12DynamicFloatingStyles: 'enable-v12-dynamic-floating-styles',
  enableV12Autoalign: 'enable-v12-autoalign',
  enableEnhancedFileUploader: 'enable-enhanced-file-uploader',
  enablePresence: 'enable-presence',
} as const satisfies Record<string, FeatureFlagName>;

export interface FeatureFlagsSignature {
  Args: {
    /**
     * Enable the features and functionality for the v12 Release.
     *
     * Enabling this turns on every `enableV12*` flag at once, as well as
     * `enableFocusWrapWithoutSentinels`.
     */
    enableV12Release?: boolean;
    /**
     * Enable rendering of default icons in the tile components.
     *
     * Becomes the default behavior in v12.
     */
    enableV12TileDefaultIcons?: boolean;
    /**
     * Enable rendering of radio icons in the `RadioTile` component.
     *
     * Becomes the default behavior in v12.
     */
    enableV12TileRadioIcons?: boolean;
    /**
     * Enable the use of the v12 `OverflowMenu` leveraging the `Menu`
     * subcomponents.
     *
     * Becomes the default behavior in v12.
     */
    enableV12Overflowmenu?: boolean;
    /** Enable the new `TreeView` controllable API. */
    enableTreeviewControllable?: boolean;
    /** Enable the new focus wrap behavior that doesn't use sentinel nodes. */
    enableFocusWrapWithoutSentinels?: boolean;
    /** Enable components to utilize the native `dialog` element. */
    enableDialogElement?: boolean;
    /**
     * Enable dynamic setting of floating styles for components like `Popover`,
     * `Tooltip`, etc.
     *
     * Becomes the default behavior in v12.
     */
    enableV12DynamicFloatingStyles?: boolean;
    /**
     * Enable `autoAlign` by default for components that support it, like
     * `Popover`, `Tooltip`, `Toggletip`, `Dropdown`, etc. An explicit
     * `@autoAlign` always takes precedence.
     *
     * Becomes the default behavior in v12.
     */
    enableV12Autoalign?: boolean;
    /**
     * Enable enhanced functionality for the `FileUploader` component, including
     * richer callback data and expanded trigger events for `onChange` and
     * `onDelete`.
     */
    enableEnhancedFileUploader?: boolean;
    /**
     * Enable components to remain unmounted in closed state and mount in open
     * state.
     */
    enablePresence?: boolean;
  };
  Blocks: {
    default: [];
  };
}

/**
 * Turns Carbon's feature flags on or off for the components in its block,
 * over the flags around it: the `FeatureFlags` it's in, else the app's, from
 * the `carbon.feature-flags` service. It renders no element. With
 * server-side rendering, the components in it get the app's flags.
 *
 * ```gjs
 * import { FeatureFlags, Popover } from 'carbon-components-ember/components';
 *
 * <template>
 *   <FeatureFlags @enableV12Autoalign={{true}}>
 *     <Popover>…</Popover>
 *   </FeatureFlags>
 * </template>
 * ```
 */
export default class FeatureFlags extends Component<FeatureFlagsSignature> {
  parent = new ScopedFeatureFlags(this);
  provider = new ContextProvider(FeatureFlagsContext, () => this.scope);

  @cached
  get scope(): FeatureFlagScope {
    const flags: Partial<Record<FeatureFlagName, boolean>> = {};

    for (const [arg, flag] of Object.entries(ARG_TO_FLAG)) {
      const value = this.args[arg as keyof typeof ARG_TO_FLAG];

      if (value !== undefined) {
        flags[flag] = value;
      }
    }

    const scope = createScope(flags);

    scope.mergeWithScope(this.parent.scope);

    return scope;
  }

  // eslint-disable-next-line ember/template-require-splattributes -- like Carbon React's, it renders no element
  <template>
    {{~this.parent.marker~}}
    {{~this.provider.start~}}
    {{~yield~}}
    {{~this.provider.end~}}
  </template>
}
