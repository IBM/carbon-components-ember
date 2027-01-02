# Accordion

An accordion component is an element that organizes content into collapsible sections, enabling users to expand or collapse them for efficient information presentation and navigation.

The yielded `Item` is already bound to its accordion: pass each one a `@title` and its content as the block. A title with markup goes in its `<:title>` block, with the content in `<:default>`.

Each item opens and closes on its own, as in Carbon React. `@open` opens one from outside, and its heading still toggles it until `@open` changes; `@onHeadingClick` reports whether a click opened it.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/accordion.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/accordion/usage) | [Accessibility](https://www.carbondesignsystem.com/components/accordion/accessibility)

```js
import { Accordion } from 'carbon-components-ember/components';
```

## Why is interactive content in a heading considered an accessibility violation?

An item's heading is a `<button>`. A link or another button in its `<:title>` block would be inside that button, where neither the keyboard nor a screen reader can get to it. Put it in the item's content instead.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@disabled` | `boolean` | `false` | Disables every item, unless its own `@disabled` says otherwise. |
| `@align` | `"start" \| "end"` | `'end'` | Which side the heading's chevron is on, `'start'` or `'end'`. |
| `@isFlush` | `boolean` | `false` | Whether the accordion's text is flush. It does nothing with `@align="start"`. |
| `@ordered` | `boolean` | `false` | Whether the accordion is an ordered list (`<ol>`). |
| `@size` | `"sm" \| "md" \| "lg"` |  | The accordion's size. Without it, no size class is applied, as in Carbon React. |

## Blocks

- default block
  - yields `AccordionItem` (component)

## Element

`...attributes` are applied to `HTMLUListElement | HTMLOListElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`Accordion` yields `Item`, which takes `@title` for its heading and renders its block in the panel.

```gts
import { Accordion } from 'carbon-components-ember/components';

<template>
  <Accordion
    @align="end"
    @disabled={{false}}
    @isFlush={{false}}
    @ordered={{false}}
    as |Item|
  >
    <Item @title="Choose your plan">
      <p>
        Compare plan features and select the option that best matches your
        team's expected usage.
      </p>
    </Item>
    <Item @title="Add team members">
      <p>
        Invite collaborators by email and assign their workspace roles before
        launch.
      </p>
    </Item>
    <Item @title="Set payment details">
      <p>
        Add billing information and choose whether to receive invoices by email.
      </p>
    </Item>
    <Item @title="Review and confirm">
      <p>
        Check your setup summary, then confirm to create the workspace for your
        team.
      </p>
    </Item>
  </Accordion>
</template>
```

### Align Start

`@align="start"` puts the chevron before the title.

```gts
import { Accordion } from 'carbon-components-ember/components';

<template>
  <Accordion
    @align="start"
    @disabled={{false}}
    @isFlush={{false}}
    @ordered={{false}}
    as |Item|
  >
    <Item @title="Choose your plan">
      <p>
        Compare plan features and select the option that best matches your
        team's expected usage.
      </p>
    </Item>
    <Item @title="Add team members">
      <p>
        Invite collaborators by email and assign their workspace roles before
        launch.
      </p>
    </Item>
    <Item @title="Set payment details">
      <p>
        Add billing information and choose whether to receive invoices by email.
      </p>
    </Item>
    <Item @title="Review and confirm">
      <p>
        Check your setup summary, then confirm to create the workspace for your
        team.
      </p>
    </Item>
  </Accordion>
</template>
```

### Flush

```gts
import { Accordion } from 'carbon-components-ember/components';

<template>
  <Accordion
    @align="end"
    @disabled={{false}}
    @isFlush={{true}}
    @ordered={{false}}
    as |Item|
  >
    <Item @title="Choose your plan">
      <p>
        Compare plan features and select the option that best matches your
        team's expected usage.
      </p>
    </Item>
    <Item @title="Add team members">
      <p>
        Invite collaborators by email and assign their workspace roles before
        launch.
      </p>
    </Item>
    <Item @title="Set payment details">
      <p>
        Add billing information and choose whether to receive invoices by email.
      </p>
    </Item>
    <Item @title="Review and confirm">
      <p>
        Check your setup summary, then confirm to create the workspace for your
        team.
      </p>
    </Item>
  </Accordion>
</template>
```

### Ordered

`@ordered` renders an `<ol>` in place of the `<ul>`.

```gts
import { Accordion } from 'carbon-components-ember/components';

<template>
  <Accordion
    @align="end"
    @disabled={{false}}
    @isFlush={{false}}
    @ordered={{true}}
    as |Item|
  >
    <Item @title="Choose your plan">
      <p>
        Compare plan features and select the option that best matches your
        team's expected usage.
      </p>
    </Item>
    <Item @title="Add team members">
      <p>
        Invite collaborators by email and assign their workspace roles before
        launch.
      </p>
    </Item>
    <Item @title="Set payment details">
      <p>
        Add billing information and choose whether to receive invoices by email.
      </p>
    </Item>
    <Item @title="Review and confirm">
      <p>
        Check your setup summary, then confirm to create the workspace for your
        team.
      </p>
    </Item>
  </Accordion>
</template>
```

### Controlled

Each item's `@open` comes from the story's state, which its `@onHeadingClick` keeps in step, so the buttons outside open or close every item, as in Carbon React.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Accordion, ButtonSet } from 'carbon-components-ember/components';

const open = trackedObject({
  plan: false,
  members: false,
  payment: false,
  review: false,
});

const setAll = (value: boolean) => {
  open.plan = open.members = open.payment = open.review = value;
};

const keep =
  (id: keyof typeof open) =>
  ({ isOpen }: { isOpen: boolean }) => {
    open[id] = isOpen;
  };

<template>
  <ButtonSet class="accordion-story__controls" as |Button|>
    <Button
      class="accordion-story__control"
      {{on "click" (fn setAll true)}}
    >Open all</Button>
    <Button
      class="accordion-story__control"
      {{on "click" (fn setAll false)}}
    >Close all</Button>
  </ButtonSet>
  <Accordion
    @align="end"
    @disabled={{false}}
    @isFlush={{false}}
    @ordered={{false}}
    as |Item|
  >
    <Item
      @title="Choose your plan"
      @open={{open.plan}}
      @onHeadingClick={{keep "plan"}}
    >
      <p>Compare plan features and select the option that best matches your
        team's expected usage.</p>
    </Item>
    <Item
      @title="Add team members"
      @open={{open.members}}
      @onHeadingClick={{keep "members"}}
    >
      <p>Invite collaborators by email and assign their workspace roles before
        launch.</p>
    </Item>
    <Item
      @title="Set payment details"
      @open={{open.payment}}
      @onHeadingClick={{keep "payment"}}
    >
      <p>Add billing information and choose whether to receive invoices by
        email.</p>
    </Item>
    <Item
      @title="Review and confirm"
      @open={{open.review}}
      @onHeadingClick={{keep "review"}}
    >
      <p>Check your setup summary, then confirm to create the workspace for your
        team.</p>
    </Item>
  </Accordion>
</template>
```

### All Open

`@open={{true}}` on every item opens them all.

```gts
import { Accordion } from 'carbon-components-ember/components';

<template>
  <Accordion
    @align="end"
    @disabled={{false}}
    @isFlush={{false}}
    @ordered={{false}}
    as |Item|
  >
    <Item @title="Choose your plan" @open={{true}}>
      <p>
        Compare plan features and select the option that best matches your
        team's expected usage.
      </p>
    </Item>
    <Item @title="Add team members" @open={{true}}>
      <p>
        Invite collaborators by email and assign their workspace roles before
        launch.
      </p>
    </Item>
    <Item @title="Set payment details" @open={{true}}>
      <p>
        Add billing information and choose whether to receive invoices by email.
      </p>
    </Item>
    <Item @title="Review and confirm" @open={{true}}>
      <p>
        Check your setup summary, then confirm to create the workspace for your
        team.
      </p>
    </Item>
  </Accordion>
</template>
```

### Disabled

```gts
import { Accordion } from 'carbon-components-ember/components';

<template>
  <Accordion
    @align="end"
    @disabled={{true}}
    @isFlush={{false}}
    @ordered={{false}}
    as |Item|
  >
    <Item @title="Choose your plan">
      <p>
        Compare plan features and select the option that best matches your
        team's expected usage.
      </p>
    </Item>
    <Item @title="Add team members">
      <p>
        Invite collaborators by email and assign their workspace roles before
        launch.
      </p>
    </Item>
    <Item @title="Set payment details">
      <p>
        Add billing information and choose whether to receive invoices by email.
      </p>
    </Item>
    <Item @title="Review and confirm">
      <p>
        Check your setup summary, then confirm to create the workspace for your
        team.
      </p>
    </Item>
  </Accordion>
</template>
```

### Title With Markup

A title with markup, such as a tag beside its text, goes in the `<:title>` block, and the content in `<:default>`.

```gts
import { Accordion, Tag } from 'carbon-components-ember/components';

<template>
  <Accordion
    @align="end"
    @disabled={{false}}
    @isFlush={{false}}
    @ordered={{false}}
    as |Item|
  >
    <Item>
      <:title>Production <Tag @size="sm" @type="green">Live</Tag></:title>
      <:default>
        <p>Serves every request from the main region.</p>
      </:default>
    </Item>
    <Item>
      <:title>Staging <Tag @size="sm" @type="gray">Paused</Tag></:title>
      <:default>
        <p>Takes no traffic until it is resumed.</p>
      </:default>
    </Item>
  </Accordion>
</template>
```

### With Layer

`Accordion` on the background and inside two nested `Layer`s.

```gts
import { Accordion, Layer } from 'carbon-components-ember/components';

const Story = <template>
  <Accordion
    @align="end"
    @disabled={{false}}
    @isFlush={{false}}
    @ordered={{false}}
    as |Item|
  >
    <Item @title="Choose your plan">
      <p>
        Compare plan features and select the option that best matches your
        team's expected usage.
      </p>
    </Item>
    <Item @title="Add team members">
      <p>
        Invite collaborators by email and assign their workspace roles before
        launch.
      </p>
    </Item>
    <Item @title="Set payment details">
      <p>
        Add billing information and choose whether to receive invoices by email.
      </p>
    </Item>
    <Item @title="Review and confirm">
      <p>
        Check your setup summary, then confirm to create the workspace for your
        team.
      </p>
    </Item>
  </Accordion>
</template>;

<template>
  <div class="decorators-story__padded">
    <Story />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <Story />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <Story />
    </Layer>
  </Layer>
</template>
```

### Skeleton

`AccordionSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.

```gts
import { AccordionSkeleton } from 'carbon-components-ember/components';

<template>
  <div class="accordion-story__container">
    <AccordionSkeleton @open={{true}} @count={{4}} />
  </div>
</template>
```
