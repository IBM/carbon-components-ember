# preview__Layout

The `Layout` component provides a way to set layout contexts for specific parts of an application. It uses Carbon's experimental `layout` Sass module to control layout-related settings like size and density for all components rendered within it that support these options.

All children components that support it will react to the `@size` and `@density` you pass to `Layout`. Note that not all components support the entire spectrum of options available; in these cases a component will typically cap out at the maximum or minimum size it supports. If a component is outside of a layout context, or `@size` / `@density` isn't set, it falls back to its default rendering.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/layout.gts)

```js
import { Layout } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@as` | `keyof HTMLElementTagNameMap` | `'div'` | The element type to render Layout as. |
| `@density` | `"normal" \| "condensed"` |  | Specify the desired density of components within this layout. |
| `@size` | `"sm" \| "md" \| "lg" \| "xs" \| "xl" \| "2xl"` |  | Specify the desired size of components within this layout. |

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

The same components outside and inside a `Layout`. Inside, they take the `@size` and `@density` set on it.

```gts
import {
  Accordion,
  Button,
  Layout,
  Stack,
  Tag,
  TextInput,
} from 'carbon-components-ember/components';

<template>
  <Stack @gap={{10}}>
    <h1>Layout demo</h1>
    <div>
      <h2>Outside of &lt;Layout&gt;</h2>
      <br />
      <Stack @gap={{6}}>
        <Stack @orientation="horizontal">
          <TextInput @labelText="<TextInput />" placeholder="Placeholder" />
          <div class="layout-story__align-end">
            <Button>&lt;Button /&gt;</Button>
          </div>
          <div class="layout-story__align-end">
            <Tag @type="gray">&lt;Tag /&gt;</Tag>
          </div>
          <TextInput
            @labelText='<TextInput size="sm" />'
            @size="sm"
            placeholder="Placeholder"
          />
          <div class="layout-story__align-end">
            <Button @size="sm">&lt;Button size="sm" /&gt;</Button>
          </div>
          <div class="layout-story__align-end">
            <Tag @type="gray" @size="sm">&lt;Tag size="sm" /&gt;</Tag>
          </div>
        </Stack>
        <Accordion as |Item|>
          <Item @title="<AccordionItem />">Content</Item>
        </Accordion>
      </Stack>
    </div>
    <div>
      <h2>Inside of &lt;Layout&gt;</h2>
      <br />
      <Layout @size="md" @density="normal">
        <Stack @gap={{6}}>
          <Stack @orientation="horizontal">
            <TextInput @labelText="<TextInput />" placeholder="Placeholder" />
            <div class="layout-story__align-end">
              <Button>&lt;Button /&gt;</Button>
            </div>
            <div class="layout-story__align-end">
              <Tag @type="gray">&lt;Tag /&gt;</Tag>
            </div>
            <TextInput
              @labelText='<TextInput size="sm" />'
              @size="sm"
              placeholder="Placeholder"
            />
            <div class="layout-story__align-end">
              <Button @size="sm">&lt;Button size="sm" /&gt;</Button>
            </div>
            <div class="layout-story__align-end">
              <Tag @type="gray" @size="sm">&lt;Tag size="sm" /&gt;</Tag>
            </div>
          </Stack>
          <Accordion as |Item|>
            <Item @title="<AccordionItem />">Content</Item>
          </Accordion>
        </Stack>
      </Layout>
    </div>
  </Stack>
</template>
```

### Small Condensed

Components inside a `Layout` with `@size="sm"` and `@density="condensed"` render small and condensed.

```gts
import { Layout, TextInput } from 'carbon-components-ember/components';

<template>
  <Layout @size="sm" @density="condensed">
    <TextInput @labelText="Label" placeholder="Placeholder" />
  </Layout>
</template>
```

### With Layout Constraint

To apply specific constraints to children components that might differ from their own preference, use the `LayoutConstraint` utility component. The constraints for a group (`@size` and `@density`) are passed as an object with any of these keys: `min`, `default`, `max`.

```gts
import {
  LayoutConstraint,
  TextInput,
} from 'carbon-components-ember/components';

<template>
  <LayoutConstraint @size={{hash default="sm" min="sm" max="lg"}}>
    <TextInput @labelText="Label" placeholder="Placeholder" />
  </LayoutConstraint>
</template>
```
