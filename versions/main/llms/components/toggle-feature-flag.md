# Toggle/Feature Flag

With Carbon's `enable-v12-toggle-reduced-label-spacing` Sass flag, the toggle sits closer to its label. It's a Sass flag, so this page compiles Carbon's toggle styles with it on for the story, as Carbon React's does. This page turns every flag on, as Carbon React's does.

```js
import { Toggle } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@aria-labelledby` | `string` |  | The id of the element that labels the toggle, in place of its own label (`@labelText`), which then leaves out its `for`. |
| `@className` | `string` |  | Classes for the wrapper, as Carbon React's `className`. `class` and the other attributes go on the `<button>`. |
| `@defaultToggled` | `boolean` | `false` | Specify whether the toggle should be on by default |
| `@disabled` | `boolean` | `false` | Whether this control should be disabled |
| `@hideLabel` | `boolean` | `false` | If true, the side labels (props.labelA and props.labelB) will be replaced by props.labelText (if passed), so that the toggle doesn't render a top label. |
| `@id` | `string` |  | Provide an id that unique represents the underlying `<button>` |
| `@labelA` | `string` | `'Off'` | Specify the label for the "off" position |
| `@labelB` | `string` | `'On'` | Specify the label for the "on" position |
| `@labelText` | `string` |  | Provide the text that will be read by a screen reader when visiting this control. This should be provided unless 'aria-labelledby' is set instead or you use an external `<label>` element with its "for" attribute set to the toggle's id. |
| `@onToggle` | `(checked: boolean) => void` |  | Provide an event listener that is called when the control is toggled |
| `@readOnly` | `boolean` |  | Whether the toggle should be read-only |
| `@size` | `"sm" \| "md"` | `'md'` | Specify the size of the Toggle. |
| `@toggled` | `boolean` |  | Specify whether the control is toggled. When given, it wins over the user's clicks; pair it with `@onToggle` to follow them. |

## Element

`...attributes` are applied to `HTMLButtonElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Toggle

```gts
import { tracked } from '@glimmer/tracking';
import { FeatureFlags, Toggle } from 'carbon-components-ember/components';
import Chemistry from 'carbon-components-ember/components/icons/chemistry';

const args = {
  onToggle: (...values: unknown[]) => console.log('onToggle', ...values),
};

const toggled = tracked(true);

const onToggle = (checked: boolean) => {
  toggled.value = checked;
  args.onToggle?.(checked);
};

<template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >

        <div class="toggle-feature-flag-story__v12">
          <Toggle
            @id="toggle-3"
            @labelText="Label"
            @labelA="Off"
            @labelB="On"
            @defaultToggled={{true}}
            @toggled={{toggled.value}}
            @hideLabel={{false}}
            @size="md"
            @disabled={{false}}
            @readOnly={{false}}
            @onToggle={{onToggle}}
          />
        </div>

      </FeatureFlags>
    </div>
  </div>
</template>
```
