# DefinitionTooltip

A `DefinitionTooltip` explains a term in running text, such as an abbreviation or a date with its full timestamp. The term, the block, is underlined with dots and shows `@definition` in a tooltip on a click, on focus or, with `@openOnHover`, on hover; the `<:definition>` block takes markup instead. Attributes go on the term’s button, as in Carbon React; `@className` styles the popover around it.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/definition-tooltip.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/tooltip/usage) | [Accessibility](https://www.carbondesignsystem.com/components/tooltip/accessibility)

```js
import { DefinitionTooltip } from 'carbon-components-ember/components';
```

## Customizing the content of a definition tooltip

The definition is text in `@definition`, or markup in the `<:definition>` block. Leave out links, buttons and anything else to interact with: the tooltip is read as the term's description, so screen reader users couldn't get to them. A `Toggletip` can hold them.

## Tooltip alignment

`@align` says which side of the term the tooltip opens on, `bottom` by default. Add `-start` or `-end`, as in `top-start`, to line it up with one end of the term.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@align` | `"top-left" \| "top-right" \| "bottom-left" \| "bottom-right" \| "left-bottom" \| "left-top" \| "right-bottom" \| "right-top" \| "top" \| "top-start" \| "top-end" \| "bottom" \| "bottom-start" \| "bottom-end" \| "left" \| "left-start" \| "left-end" \| "right" \| "right-start" \| "right-end"` | `'bottom'` | How the tooltip is aligned relative to its trigger. |
| `@autoAlign` | `boolean` |  | Keep the tooltip within the viewport, moving it to another side when it would overflow. Defaults to the `enable-v12-autoalign` feature flag. |
| `@className` | `string` |  | A class for the popover around the term and its tooltip. |
| `@defaultOpen` | `boolean` | `false` | Whether the tooltip starts open. |
| `@definition` | `string` |  | The text shown in the tooltip, unless the `definition` block is given. |
| `@id` | `string` |  | The tooltip's id, which the term points at. Generated when left out. |
| `@openOnHover` | `boolean` |  | Open the tooltip on hover, not only on focus/click. |
| `@triggerClassName` | `string` |  | Extra class for the term's `<button>`. |

## Blocks

- default block: The term, underlined.
- `<:definition>`: What the tooltip shows, in place of `@definition`.

## Element

`...attributes` are applied to `HTMLButtonElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`DefinitionTooltip` underlines a term with dots and shows `@definition` in a tooltip when it is pressed or focused, and with `@openOnHover` when it is hovered.

```gts
import { DefinitionTooltip } from 'carbon-components-ember/components';

<template>
  <div class="definition-tooltip-story__frame">

    <p class="definition-tooltip-story__text">
      Custom domains direct requests for your apps in this Cloud Foundry
      organization to a
      <DefinitionTooltip
        @align="bottom-start"
        @defaultOpen={{false}}
        @definition="Uniform Resource Locator; the address of a resource (such as a document or website) on the Internet."
        @openOnHover={{true}}
      >URL</DefinitionTooltip>
      that you own. A custom domain can be a shared domain, a shared subdomain,
      or a shared domain and host.
    </p>

  </div>
</template>
```

### With Large Text

```gts
import { DefinitionTooltip } from 'carbon-components-ember/components';

<template>
  <div class="definition-tooltip-story__frame">

    <p class="definition-tooltip-story__text">
      Custom domains direct requests for your apps in this Cloud Foundry
      organization to a
      <DefinitionTooltip
        @align="bottom-start"
        @defaultOpen={{false}}
        @definition="Uniform Resource Locator; the address of a resource (such as a document or website) on the Internet."
        @openOnHover={{true}}
      >URL that you own. A custom domain can be a shared domain,</DefinitionTooltip>
      a shared subdomain, or a shared domain and host.
    </p>

  </div>
</template>
```
