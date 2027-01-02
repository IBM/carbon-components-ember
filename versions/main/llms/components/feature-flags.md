# Feature Flags

Carbon's feature flags turn on behaviour that's off by default, such as what becomes the default in Carbon v12. The app's flags are the `carbon.feature-flags` service's: `enable('enable-v12-release')` in the application route turns that flag on everywhere.

`FeatureFlags` sets flags for the components in its block only, over the flags around it: the `FeatureFlags` it's in, else the app's. It renders no element, and its flags reach what a `Portal` or a `Menu` renders elsewhere, as in Carbon React. `enableV12Release` turns on every v12 flag at once.

```hbs
<FeatureFlags @enableV12Autoalign={{true}}>
  <Tooltip @label="Copied">...</Tooltip>
</FeatureFlags>
```

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/feature-flags.gts)

```js
import { FeatureFlags } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@enableV12Release` | `boolean` |  | Enable the features and functionality for the v12 Release. Enabling this turns on every `enableV12*` flag at once, as well as `enableFocusWrapWithoutSentinels`. |
| `@enableV12TileDefaultIcons` | `boolean` |  | Enable rendering of default icons in the tile components. Becomes the default behavior in v12. |
| `@enableV12TileRadioIcons` | `boolean` |  | Enable rendering of radio icons in the `RadioTile` component. Becomes the default behavior in v12. |
| `@enableV12Overflowmenu` | `boolean` |  | Enable the use of the v12 `OverflowMenu` leveraging the `Menu` subcomponents. Becomes the default behavior in v12. |
| `@enableTreeviewControllable` | `boolean` |  | Enable the new `TreeView` controllable API. |
| `@enableFocusWrapWithoutSentinels` | `boolean` |  | Enable the new focus wrap behavior that doesn't use sentinel nodes. |
| `@enableDialogElement` | `boolean` |  | Enable components to utilize the native `dialog` element. |
| `@enableV12DynamicFloatingStyles` | `boolean` |  | Enable dynamic setting of floating styles for components like `Popover`, `Tooltip`, etc. Becomes the default behavior in v12. |
| `@enableV12Autoalign` | `boolean` |  | Enable `autoAlign` by default for components that support it, like `Popover`, `Tooltip`, `Toggletip`, `Dropdown`, etc. An explicit `@autoAlign` always takes precedence. Becomes the default behavior in v12. |
| `@enableEnhancedFileUploader` | `boolean` |  | Enable enhanced functionality for the `FileUploader` component: its `@onChange` also reports removed and cleared files. |
| `@enablePresence` | `boolean` |  | Enable components to remain unmounted in closed state and mount in open state. |

## Blocks

- default block

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

The popover on the right is in a `FeatureFlags` with `@enableV12Release`, which drops the popover's caret, as in Carbon v12. The one on the left keeps the app's flags.

```gts
import {
  Button,
  FeatureFlags,
  Popover,
} from 'carbon-components-ember/components';

<template>
  <div class="feature-flags-story__row">
    <Popover @open={{true}} @align="bottom-start" as |PopoverContent trigger|>
      <Button @kind="tertiary" {{trigger}}>App's flags</Button>
      <PopoverContent class="feature-flags-story__content">
        With a caret
      </PopoverContent>
    </Popover>
    <FeatureFlags @enableV12Release={{true}}>
      <Popover @open={{true}} @align="bottom-start" as |PopoverContent trigger|>
        <Button @kind="tertiary" {{trigger}}>In FeatureFlags</Button>
        <PopoverContent class="feature-flags-story__content">
          Without one
        </PopoverContent>
      </Popover>
    </FeatureFlags>
  </div>
</template>
```
