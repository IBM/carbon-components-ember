# preview__Card

A card holds content and actions about one subject. `Card` yields its parts: `Header` (with a `Title`, media in its `<:headerMedia>` block, `Actions` in its `<:actions>` block and an AI label in its `<:decorator>` block), `Media`, `Body` and `Footer`. Each action goes in an `Action`: the one `Actions` yields in the header, the card's in the footer. Header actions that don't fit move into an overflow menu. `Title` takes media beside it in its `<:titleMedia>` block. `@density` picks the `productive` or `expressive` title, `@clickable` (or `@href`) makes the whole card clickable, and `@horizontal` puts the media beside a `Content` holding the header, body and footer. Don't put controls in a clickable card.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/card.gts)

```js
import { Card } from 'carbon-components-ember/components';
```

## Subcomponents

| Part | What it's for |
| --- | --- |
| `Header` | The title, with media above it and actions beside it |
| `Title` | The heading, with an optional `@label` above and `@description` below |
| `Actions` | The buttons in the header, each in an `Action` |
| `Media` | An image or a video: in a fixed aspect ratio, or as tall as the content in a `@horizontal` card |
| `Body` | The content |
| `Footer` | The buttons along the bottom, each in an `Action` |
| `Content` | The header, body and footer of a `@horizontal` card, beside its media |

## Clickable cards

A clickable card is one control: a press anywhere on it does its one action. Name it with `aria-label` or `aria-labelledby`, as its content is a lot to read out for a name. It has a footer of its own, with an icon that shows it can be pressed, so it renders no `Footer`. `@renderFooterIcon` changes the icon.

### Action card

For an action on the page, such as opening a modal, set `@clickable={{true}}` and handle `{{on "click"}}`. <kbd>Enter</kbd> and <kbd>Space</kbd> click it too.

### Navigation card

To go to another page, link the card with `@route`, or `@href` outside the app. It's then an `<a>`, so users can open it in a new tab. [Clickable](#clickable) shows both.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@route` | `string` |  | Links to this route through the Ember router, in place of `@href`, as Ember's `LinkTo`: the link navigates without reloading the page. |
| `@externalRoute` | `string` |  | Links out of an ember-engines engine to one of its `externalRoutes`, by the name the engine gives it, as ember-engines' `LinkToExternal`. Outside an engine it's a route of the app. |
| `@models` | `unknown[]` |  | The models for the route's dynamic segments, in order. |
| `@query` | `Record<string, unknown>` |  | Query params for the route. |
| `@clickable` | `boolean` |  | Makes the whole card clickable: a `{{on "click"}}` on it runs on click, Enter and Space, and a footer icon shows it can be clicked. Name the card with `aria-label` or `aria-labelledby`. |
| `@disabled` | `boolean` |  | Disables the card and tells assistive technology it is. Disable the controls inside it too. A disabled card that isn't clickable or a link is a group: name it with `aria-label` or `aria-labelledby`. |
| `@density` | `"productive" \| "expressive"` | `'productive'` | The title's type style: `productive` for `heading-compact-02`, `expressive` for `heading-03`. |
| `@horizontal` | `boolean` |  | Lays the card out in a row: media beside its header, body and footer, which go in the yielded `Content`. |
| `@renderFooterIcon` | `IconComponent` |  | The icon in a clickable card's footer. Defaults to an arrow; a disabled card shows an error icon. |
| `@href` | `string` |  | Makes the card a clickable link to this URL, as Carbon React's `as="a"` with `href`. `@route` links it to one of the app's routes. |

## Blocks

- default block
  - yields a hash:
    - `Header`: component
    - `Body`: component
    - `Footer`: component
    - `Media`: component
    - `Title`: component
    - `Actions`: component
    - `Action`: component
    - `Content`: component

## Element

`...attributes` are applied to `HTMLAnchorElement | HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { Card, Grid } from 'carbon-components-ember/components';

<template>
  <div class="card-story__viewport">

    <Grid as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @density="productive"
          @clickable={{false}}
          @disabled={{false}}
          @horizontal={{false}}
          as |card|
        >
          <card.Media @ratio="16x9">
            <img src="card/placeholder-16x9.svg" alt="" width="100%" />
          </card.Media>
          <card.Content>
            {{! A named block can't be passed conditionally, so the header without actions is its own branch. }}
            <card.Header>
              <card.Title @label="Example" @titleTruncate={{false}}>Card title</card.Title>
            </card.Header>
            <card.Body>Use the controls panel to customise this card.</card.Body>
          </card.Content>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### Clickable

`@clickable` turns the whole card into one action: a click on it fires its `{{on}}` handler. With `@href` it renders an `<a>` instead, for a link to another page. A clickable card needs an accessible name, from `aria-label` or `aria-labelledby`.

```gts
import { Card, Grid } from 'carbon-components-ember/components';
import Share from 'carbon-components-ember/components/icons/share';

const onClick = (...values: unknown[]) => console.log('onClick', ...values);

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @clickable={{true}}
          aria-labelledby="clickable-title-usage"
          aria-describedby="clickable-body-usage"
          {{on "click" onClick}}
          as |card|
        >
          <card.Media @ratio="16x9">
            <img src="card/placeholder-16x9.svg" alt="" width="100%" />
          </card.Media>
          <card.Header>
            <card.Title id="clickable-title-usage" @label="Analytics">Usage
              report</card.Title>
          </card.Header>
          <card.Body id="clickable-body-usage">Click anywhere on this card to
            trigger the action.</card.Body>
        </Card>
      </g.Column>

      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @href="https://carbondesignsystem.com"
          target="_blank"
          rel="noopener noreferrer"
          aria-labelledby="clickable-title-carbon"
          aria-describedby="clickable-body-carbon"
          as |card|
        >
          <card.Media @ratio="16x9">
            <img src="card/placeholder-16x9.svg" alt="" width="100%" />
          </card.Media>
          <card.Header>
            <card.Title
              id="clickable-title-carbon"
              @label="External link"
            >Carbon Design System</card.Title>
          </card.Header>
          <card.Body id="clickable-body-carbon">
            This card renders as an
            <code>&lt;a&gt;</code>
            element for true navigation semantics. Right-click or Cmd+click to
            open in a new tab.
            <span class="cds--visually-hidden">(opens in a new window)</span>
          </card.Body>
        </Card>
      </g.Column>

      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @clickable={{true}}
          @renderFooterIcon={{Share}}
          aria-labelledby="clickable-title-share"
          aria-describedby="clickable-body-share"
          {{on "click" onClick}}
          as |card|
        >
          <card.Header>
            <card.Title id="clickable-title-share" @label="Share">Share report</card.Title>
          </card.Header>
          <card.Body id="clickable-body-share">
            Pass
            <code>@renderFooterIcon</code>
            to replace the default arrow with any icon.
          </card.Body>
        </Card>
      </g.Column>

      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @clickable={{true}}
          @disabled={{true}}
          aria-labelledby="clickable-title-disabled"
          aria-describedby="clickable-body-disabled"
          {{on "click" onClick}}
          as |card|
        >
          <card.Header>
            <card.Title id="clickable-title-disabled" @label="Status">Disabled
              card</card.Title>
          </card.Header>
          <card.Body id="clickable-body-disabled">
            When
            <code>@disabled</code>
            is true the card is not interactive and the footer affordance is
            visually muted.
          </card.Body>
        </Card>
      </g.Column>

      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @clickable={{true}}
          @density="expressive"
          aria-labelledby="clickable-title-launch"
          aria-describedby="clickable-body-launch"
          {{on "click" onClick}}
          as |card|
        >
          <card.Media @ratio="16x9">
            <img src="card/placeholder-16x9.svg" alt="" width="100%" />
          </card.Media>
          <card.Header>
            <card.Title id="clickable-title-launch" @label="Featured">Product
              launch</card.Title>
          </card.Header>
          <card.Body id="clickable-body-launch">Clickable card in expressive
            density.</card.Body>
        </Card>
      </g.Column>

      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @href="#"
          @density="expressive"
          aria-labelledby="clickable-title-quarterly"
          aria-describedby="clickable-body-quarterly"
          as |card|
        >
          <card.Header>
            <card.Title id="clickable-title-quarterly" @label="Report">Quarterly
              review</card.Title>
          </card.Header>
          <card.Body id="clickable-body-quarterly">
            Use
            <code>@href</code>
            with
            <code>@density="expressive"</code>
            for navigation cards in an editorial layout.
          </card.Body>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### Disabled

`@disabled` mutes the card and exposes the state to assistive technology. It doesn't disable what's inside, so pass `@disabled` to the card's buttons and inputs yourself.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, Card, Grid } from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';

const state = trackedObject({ disabled: true });

const toggle = () => {
  state.disabled = !state.disabled;
};

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @disabled={{state.disabled}}
          aria-labelledby={{if state.disabled "disabled-card-title"}}
          as |card|
        >
          <card.Header>
            <card.Title id="disabled-card-title">Card Title</card.Title>
          </card.Header>
          <card.Body>
            When the card is disabled, pass the same state to all interactive
            elements inside — buttons, inputs, toggles, etc.
          </card.Body>
          <card.Footer>
            <card.Action>
              <Button @kind="ghost" @size="md" @disabled={{state.disabled}}>
                Action
              </Button>
            </card.Action>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Download"
                @renderIcon={{Download}}
                @size="md"
                @disabled={{state.disabled}}
              />
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
      <g.Column
        @sm={{4}}
        @md={{4}}
        @lg={{4}}
        class="card-story__disabled-toggle"
      >
        <Button @kind="tertiary" @size="sm" {{on "click" toggle}}>{{if
            state.disabled
            "Enable Card"
            "Disable Card"
          }}</Button>
      </g.Column>
    </Grid>

  </div>
</template>
```

### Minimal

A card needs only the parts it uses: a lone `card.Body`, or a `card.Header`, `card.Body` and `card.Footer`.

```gts
import { Button, Card, Grid } from 'carbon-components-ember/components';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Body>A minimal card with just body content.</card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title>Card Title</card.Title>
          </card.Header>
          <card.Body>
            This is the card body content. It can contain any custom content you
            need.
          </card.Body>
          <card.Footer>
            <Button @kind="tertiary" @size="md">Action</Button>
          </card.Footer>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Densities

`@density` sets the title's type style: `productive` (the default) or the larger `expressive`.

```gts
import { Button, Card, Grid } from 'carbon-components-ember/components';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title @label="Category" @description="Card description">Card
              title</card.Title>
          </card.Header>
          <card.Body>5,240 active users across 12 regions.</card.Body>
          <card.Footer>
            <card.Action>
              <Button
                @kind="ghost"
                @size="md"
                aria-label="View details for Card title (default density)"
              >View details</Button>
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card @density="expressive" as |card|>
          <card.Header>
            <card.Title @label="Category" @description="Card description">Card
              title</card.Title>
          </card.Header>
          <card.Body>5,240 active users across 12 regions.</card.Body>
          <card.Footer>
            <card.Action>
              <Button
                @kind="ghost"
                @size="md"
                aria-label="View details for Card title (expressive density)"
              >View details</Button>
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With AI Label

The header's `decorator` block yields an `AILabel` already set up for the card, which gets the AI gradient border.

```gts
import { Button, Card, Grid } from 'carbon-components-ember/components';
import Analytics from 'carbon-components-ember/components/icons/analytics';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

import type { TOC } from '@ember/component/template-only';

const AIExplanation: TOC<{
  Args: { metric: string; text: string; model: string };
}> = <template>
  <div class="card-story__ai-content">
    <h3 class="card-story__ai-heading card-story__ai-secondary">AI Explained</h3>
    <p class="card-story__ai-metric">{{@metric}}</p>
    <h4
      class="card-story__ai-heading card-story__ai-secondary card-story__ai-bold"
    >Confidence score</h4>
    <p class="card-story__ai-secondary">{{@text}}</p>
    <hr />
    <p class="card-story__ai-secondary">Model type</p>
    <p class="card-story__ai-bold">{{@model}}</p>
  </div>
</template>;

const stopPropagation = (event: Event) => event.stopPropagation();

const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title
                @label="AI-powered"
                @description="Generated by AI"
              >Usage Analytics</card.Title>
            </:default>
            <:decorator as |AILabel|>
              <AILabel
                @align="bottom"
                @size="xs"
                @ariaLabel="Show information for Usage Analytics"
                as |label|
              >
                <label.Content><AIExplanation
                    @metric="84%"
                    @text="This content was generated using IBM AI services with high confidence based on historical data patterns."
                    @model="Foundation model"
                  /></label.Content>
              </AILabel>
            </:decorator>
          </card.Header>
          <card.Body>
            This card demonstrates the AI label feature with a blue gradient
            border indicating AI-generated content.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title @description="AI-generated summary">Performance
                Insights</card.Title>
            </:default>
            <:headerMedia><Analytics /></:headerMedia>
            <:decorator as |AILabel|>
              <AILabel
                @align="bottom"
                @size="xs"
                @ariaLabel="Show information for Performance Insights"
                as |label|
              >
                <label.Content><AIExplanation
                    @metric="92%"
                    @text="Performance insights generated by AI analysis of system metrics and user behavior patterns."
                    @model="Analytics model"
                  /></label.Content>
              </AILabel>
            </:decorator>
          </card.Header>
          <card.Body>Card with AI label and header media slot (icon).</card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title>Smart Recommendations</card.Title>
            </:default>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Smart Recommendations"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Smart Recommendations"
                    @renderIcon={{Edit}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Delete Smart Recommendations"
                    @renderIcon={{TrashCan}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
              </card.Actions>
            </:actions>
            <:decorator as |AILabel|>
              <AILabel
                @align="bottom"
                @size="xs"
                @ariaLabel="Show information for Smart Recommendations"
                as |label|
              >
                <label.Content><AIExplanation
                    @metric="88%"
                    @text="Smart recommendations powered by AI learning from user preferences and behavior."
                    @model="Recommendation engine"
                  /></label.Content>
              </AILabel>
            </:decorator>
          </card.Header>
          <card.Body>
            Card with AI label and actions. Note how the actions are positioned
            to the left of the AI label with proper spacing.
          </card.Body>
          <card.Footer>
            <Button
              @size="sm"
              @kind="tertiary"
              aria-label="View details for Smart Recommendations"
            >View Details</Button>
          </card.Footer>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Flush Body

```gts
import { Card, Grid } from 'carbon-components-ember/components';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title>Default body</card.Title>
          </card.Header>
          <card.Body>
            <div class="card-story__flush-box">Body with default padding</div>
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title>Flush body</card.Title>
          </card.Header>
          <card.Body @isFlush={{true}}>
            <div class="card-story__flush-box">Body flush to card edges</div>
          </card.Body>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Header Actions

The header's `actions` block holds `card.Actions`, icon or text buttons aligned to the right of the title, with the rest in an overflow menu.

```gts
import { concat } from '@ember/helper';
import { Button, Card, Grid } from 'carbon-components-ember/components';
import Analytics from 'carbon-components-ember/components/icons/analytics';
import Copy from 'carbon-components-ember/components/icons/copy';
import Download from 'carbon-components-ember/components/icons/download';
import Edit from 'carbon-components-ember/components/icons/edit';
import Favorite from 'carbon-components-ember/components/icons/favorite';
import Notification from 'carbon-components-ember/components/icons/notification';
import Settings from 'carbon-components-ember/components/icons/settings';
import Share from 'carbon-components-ember/components/icons/share';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';
import View from 'carbon-components-ember/components/icons/view';

import type { ButtonSignature } from 'carbon-components-ember/components/button';

type IconComponent = NonNullable<ButtonSignature['Args']['renderIcon']>;

const ACTION_ICONS: { icon: IconComponent; label: string }[] = [
  { icon: Edit, label: 'Edit' },
  { icon: Download, label: 'Download' },
  { icon: Settings, label: 'Settings' },
  { icon: TrashCan, label: 'Delete' },
  { icon: Share, label: 'Share' },
  { icon: Favorite, label: 'Favorite' },
  { icon: Copy, label: 'Copy' },
  { icon: View, label: 'View' },
];

const actionsFor = (count: number) => ACTION_ICONS.slice(0, count);

const stopPropagation = (event: Event) => event.stopPropagation();

const onClick = (...values: unknown[]) => console.log('onClick', ...values);
const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card {{on "click" onClick}} as |card|>
          <card.Header>
            <:default>
              <card.Title @label="Project" @description="Due in 3 days">Website
                Redesign</card.Title>
            </:default>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Website Redesign"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Website Redesign"
                    @renderIcon={{Edit}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Delete Website Redesign"
                    @renderIcon={{TrashCan}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            This clickable card has action buttons in the header that prevent
            click propagation.
          </card.Body>
          <card.Footer>
            <card.Action>
              <Button
                @kind="ghost"
                @size="md"
                aria-label="View report for Website Redesign"
              >View report</Button>
            </card.Action>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Share Website Redesign"
                @renderIcon={{Share}}
                @size="md"
              />
            </card.Action>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Download Website Redesign"
                @renderIcon={{Download}}
                @size="md"
              />
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title
                @label="Category"
                @description="Last updated 2 hours ago"
              >Project dashboard</card.Title>
            </:default>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Project dashboard"
                as |Action|
              >
                {{#each (actionsFor 8) as |item|}}
                  <Action>
                    <Button
                      @kind="ghost"
                      @hasIconOnly={{true}}
                      @iconDescription={{concat
                        item.label
                        " Project dashboard"
                      }}
                      @renderIcon={{item.icon}}
                      @size="sm"
                    />
                  </Action>
                {{/each}}
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Notification Project dashboard"
                    @renderIcon={{Notification}}
                    @size="sm"
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Analytics Project dashboard"
                    @renderIcon={{Analytics}}
                    @size="sm"
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            Multiple action buttons can be placed in the header alongside label,
            title, and description. Actions are right-aligned and maintain
            proper spacing.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title>Usage metrics</card.Title>
            </:default>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Usage metrics"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="tertiary"
                    @size="sm"
                    aria-label="Action for Usage metrics"
                  >Action</Button>
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            Text actions use Carbon's small ghost button for actions that
            require text labels instead of icons.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title>Usage exports</card.Title>
            </:default>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Usage exports"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="tertiary"
                    @size="sm"
                    aria-label="Export for Usage exports"
                  >Export</Button>
                </Action>
                <Action>
                  <Button
                    @kind="tertiary"
                    @size="sm"
                    aria-label="Share for Usage exports"
                  >Share</Button>
                </Action>
                <Action>
                  <Button
                    @kind="tertiary"
                    @size="sm"
                    aria-label="View report for Usage exports"
                  >View report</Button>
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>Multiple text actions in the header.</card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title
                @label="Category"
                @labelTruncate={{true}}
                @description="Automated daily pipeline run across three regions — results available for review"
                @descriptionTruncate={{true}}
                @titleTruncate={{2}}
              >This is a very long card title that wraps across multiple lines
                in a narrow container</card.Title>
            </:default>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Automated daily pipeline run"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Automated daily pipeline run"
                    @renderIcon={{Edit}}
                    @size="sm"
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Favorite Automated daily pipeline run"
                    @renderIcon={{Favorite}}
                    @size="sm"
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Share Automated daily pipeline run"
                    @renderIcon={{Share}}
                    @size="sm"
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>Pipeline completed in 4m 12s with no warnings.</card.Body>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Header Media

```gts
import {
  Button,
  Card,
  Grid,
  IconIndicator,
  Tag,
} from 'carbon-components-ember/components';
import Analytics from 'carbon-components-ember/components/icons/analytics';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

const stopPropagation = (event: Event) => event.stopPropagation();

const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title @description="Real-time metrics">Analytics Dashboard</card.Title>
            </:default>
            <:headerMedia><Analytics /></:headerMedia>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Analytics Dashboard"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Analytics Dashboard"
                    @renderIcon={{Edit}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Delete Analytics Dashboard"
                    @renderIcon={{TrashCan}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            This card demonstrates the icon slot (first child) with action
            buttons on the right.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title>Card with Image</card.Title>
            </:default>
            <:headerMedia><img
                class="card-story__header-image"
                src="card/illustration-img-1.png"
                alt=""
              /></:headerMedia>
          </card.Header>
          <card.Body>The icon slot can contain an image element.</card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title>Card with Tag</card.Title>
            </:default>
            <:headerMedia><Tag @type="blue">New</Tag></:headerMedia>
          </card.Header>
          <card.Body>The icon slot can contain a Tag component.</card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title>Card with Status</card.Title>
            </:default>
            <:headerMedia><IconIndicator
                @kind="succeeded"
                @size={{16}}
                @label="Succeeded"
              /></:headerMedia>
          </card.Header>
          <card.Body>
            The icon slot can contain an IconIndicator component.
          </card.Body>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Horizontal Media

`@horizontal` lays out `card.Media` and `card.Content` side by side. `card.Media` must be a direct child of the card.

```gts
import { Button, Card, Grid } from 'carbon-components-ember/components';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import DirectionFork from 'carbon-components-ember/components/icons/direction-fork';
import Time from 'carbon-components-ember/components/icons/time';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{8}}>
        <Card @horizontal={{true}} as |card|>
          <card.Media>
            <img
              class="card-story__fill"
              src="card/placeholder-1x1.svg"
              alt=""
            />
          </card.Media>
          <card.Content>
            <card.Header>
              <card.Title @label="Get started">Generate synthetic tabular data</card.Title>
            </card.Header>
            <card.Body>
              Prepare your data and generate synthetic tabular data using
              AI-assisted tooling.
            </card.Body>
            <card.Footer>
              <Button
                @kind="tertiary"
                @size="md"
                @renderIcon={{ArrowRight}}
                aria-label="Start Generate synthetic tabular data"
              >
                Start
              </Button>
            </card.Footer>
          </card.Content>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{8}}>
        <Card @horizontal={{true}} as |card|>
          <card.Media @mediaWidth="50%">
            <img
              class="card-story__fill"
              src="card/placeholder-16x9.svg"
              alt=""
            />
          </card.Media>
          <card.Content>
            <card.Header>
              <card.Title>Custom media width</card.Title>
            </card.Header>
            <card.Body>
              Pass @mediaWidth="50%" to control the media column width. Accepts
              any valid CSS value.
            </card.Body>
            <card.Footer>
              <card.Action>
                <Button
                  @kind="ghost"
                  @size="md"
                  @renderIcon={{ArrowRight}}
                  @href="https://carbondesignsystem.com"
                  aria-label="Learn more about Custom media width"
                >
                  Learn more
                </Button>
              </card.Action>
            </card.Footer>
          </card.Content>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{8}}>
        <Card @horizontal={{true}} as |card|>
          <card.Content>
            <card.Header>
              <card.Title>Content before media</card.Title>
            </card.Header>
            <card.Body>
              When card.Media comes after card.Content in the template, it is
              rendered on the right.
            </card.Body>
            <card.Footer>
              <card.Action>
                <Button
                  @kind="ghost"
                  @size="md"
                  @renderIcon={{ArrowRight}}
                  @href="https://carbondesignsystem.com"
                  aria-label="Learn more about Content before media"
                >
                  Learn more
                </Button>
              </card.Action>
            </card.Footer>
          </card.Content>
          <card.Media>
            <img
              class="card-story__fill"
              src="card/placeholder-1x1.svg"
              alt=""
            />
          </card.Media>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{8}}>
        <Card @horizontal={{true}} @density="expressive" as |card|>
          <card.Content>
            <card.Header>
              <:default>
                <card.Title @label="Prepare your data">Generate synthetic
                  tabular data</card.Title>
              </:default>
              <:headerMedia><DirectionFork @size={{32}} /></:headerMedia>
            </card.Header>
            <card.Footer>
              <div class="card-story__time"><Time /> 12:00 PM</div>
              <card.Action>
                <Button
                  @kind="ghost"
                  @hasIconOnly={{true}}
                  @iconDescription="Next: Generate synthetic tabular data"
                  @renderIcon={{ArrowRight}}
                  @size="md"
                />
              </card.Action>
            </card.Footer>
          </card.Content>
          <card.Media>
            <img
              class="card-story__fill"
              src="card/placeholder-1x1.svg"
              alt=""
            />
          </card.Media>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Icon

```gts
import { Button, Card, Grid } from 'carbon-components-ember/components';
import Analytics from 'carbon-components-ember/components/icons/analytics';
import Copy from 'carbon-components-ember/components/icons/copy';
import Download from 'carbon-components-ember/components/icons/download';
import Edit from 'carbon-components-ember/components/icons/edit';
import Favorite from 'carbon-components-ember/components/icons/favorite';
import Notification from 'carbon-components-ember/components/icons/notification';
import Renew from 'carbon-components-ember/components/icons/renew';
import Share from 'carbon-components-ember/components/icons/share';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title @description="Real-time metrics">Analytics Dashboard</card.Title>
            </:default>
            <:headerMedia><Analytics /></:headerMedia>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Analytics Dashboard"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Analytics Dashboard"
                    @renderIcon={{Edit}}
                    @size="sm"
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Share Analytics Dashboard"
                    @renderIcon={{Share}}
                    @size="sm"
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Download Analytics Dashboard"
                    @renderIcon={{Download}}
                    @size="sm"
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            This card includes a small icon (16px) alongside the title.
          </card.Body>
          <card.Footer>
            <card.Action>
              <Button
                @kind="ghost"
                @size="md"
                aria-label="View report for Analytics Dashboard"
              >View report</Button>
            </card.Action>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Copy link to Analytics Dashboard"
                @renderIcon={{Copy}}
                @size="md"
              />
            </card.Action>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Set up alerts for Analytics Dashboard"
                @renderIcon={{Notification}}
                @size="md"
              />
            </card.Action>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Refresh Analytics Dashboard"
                @renderIcon={{Renew}}
                @size="md"
              />
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title @description="Your saved content">Favorite Items</card.Title>
            </:default>
            <:headerMedia><Favorite @size={{32}} /></:headerMedia>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Favorite Items"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Favorite Items"
                    @renderIcon={{Edit}}
                    @size="sm"
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Delete Favorite Items"
                    @renderIcon={{TrashCan}}
                    @size="sm"
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            This card includes a larger icon (32px) for more prominence.
          </card.Body>
          <card.Footer>
            <Button
              @kind="tertiary"
              @size="md"
              @href="https://carbondesignsystem.com"
              aria-label="Learn more about Favorite Items"
            >Learn more</Button>
          </card.Footer>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Media

`card.Media` holds an image or video in a box with a fixed aspect ratio, set with `@ratio` (`16x9`, `1x1` and so on), at the top of the card.

```gts
import {
  Button,
  Card,
  Grid,
  IconIndicator,
} from 'carbon-components-ember/components';
import ArrowRight from 'carbon-components-ember/components/icons/arrow-right';
import Share from 'carbon-components-ember/components/icons/share';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Media @ratio="16x9">
            <img src="card/placeholder-16x9.svg" alt="" width="100%" />
          </card.Media>
          <card.Header>
            <card.Title
              @label="Featured"
              @description="Join us for the big reveal"
            >Product Launch Event</card.Title>
          </card.Header>
          <card.Body>
            This card features a 16:9 aspect ratio media slot at the top.
          </card.Body>
          <card.Footer>
            <div class="card-story__status">
              <IconIndicator
                @kind="in-progress"
                @size={{16}}
                @label="In progress"
              />
            </div>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Share Product Launch Event"
                @renderIcon={{Share}}
                @size="md"
              />
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Media @ratio="1x1">
            <img src="card/placeholder-1x1.svg" alt="" width="100%" />
          </card.Media>
          <card.Header>
            <card.Title @description="Perfect for profile images">Square Format</card.Title>
          </card.Header>
          <card.Body>
            This card uses a 1:1 (square) aspect ratio for the media.
          </card.Body>
          <card.Footer>
            <card.Action>
              <Button @kind="ghost" @size="md">Cancel</Button>
            </card.Action>
            <card.Action>
              <Button @kind="secondary" @size="md" @renderIcon={{ArrowRight}}>
                Confirm
              </Button>
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Title Leading Icon

```gts
import { Card, Grid } from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title>
              <:titleStart><Bee @size={{16}} /></:titleStart>
              <:default>Analytics dashboard</:default>
            </card.Title>
          </card.Header>
          <card.Body>
            The leading icon adapts to the title size. In productive density,
            use 16px icons.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card @density="expressive" as |card|>
          <card.Header>
            <card.Title>
              <:titleStart><Bee @size={{24}} /></:titleStart>
              <:default>Analytics dashboard</:default>
            </card.Title>
          </card.Header>
          <card.Body>
            The leading icon adapts to the title size. In expressive density,
            use 24px icons.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title @titleTruncate={{2}}>
              <:titleStart><Bee @size={{16}} /></:titleStart>
              <:default>Example of long title text that wraps onto two lines</:default>
            </card.Title>
          </card.Header>
          <card.Body>
            When the title wraps to multiple lines, the icon stays top-aligned
            with 2px padding to center with the first line.
          </card.Body>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Title Media

```gts
import {
  Button,
  Card,
  Grid,
  IconIndicator,
} from 'carbon-components-ember/components';
import Edit from 'carbon-components-ember/components/icons/edit';
import TrashCan from 'carbon-components-ember/components/icons/trash-can';

const stopPropagation = (event: Event) => event.stopPropagation();

const onActionClick = (...values: unknown[]) =>
  console.log('onActionClick', ...values);

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title
              @label="Label"
              @description="The title media slot positions an icon to the left of the title text"
            >
              <:titleMedia><img
                  src="card/classic-rebus.png"
                  alt=""
                  width="48"
                  height="48"
                /></:titleMedia>
              <:default>Card with title icon</:default>
            </card.Title>
          </card.Header>
          <card.Body>
            The title's media block puts media to the left of the card title.
            The media adapts to the heading area height (min 48px, max 64px).
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title
              @label="Label"
              @description="The title media slot positions an icon to the left of the title text"
            >
              <:titleMedia><img
                  src="card/classic-rebus.png"
                  alt=""
                  width="64"
                  height="64"
                /></:titleMedia>
              <:default>Card with title icon</:default>
            </card.Title>
          </card.Header>
          <card.Body>
            The title's media block puts media to the left of the card title.
            The media adapts to the heading area height (min 48px, max 64px).
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <:default>
              <card.Title
                @label="Label"
                @description="The title media slot positions an icon to the left of the title text"
              >
                <:titleMedia><img
                    src="card/classic-rebus.png"
                    alt=""
                    width="48"
                    height="48"
                  /></:titleMedia>
                <:default>Card with title icon</:default>
              </card.Title>
            </:default>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Card with title icon"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Card with title icon"
                    @renderIcon={{Edit}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Delete Card with title icon"
                    @renderIcon={{TrashCan}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            The title's media block puts media to the left of the card title.
            The media adapts to the heading area height (min 48px, max 64px).
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Media @ratio="16x9">
            <img src="card/placeholder-16x9.svg" alt="" width="100%" />
          </card.Media>
          <card.Header>
            <:default>
              <card.Title
                @label="Label"
                @description="The title media slot positions an icon to the left of the title text"
              >
                <:titleMedia><img
                    src="card/classic-rebus.png"
                    alt=""
                    width="48"
                    height="48"
                  /></:titleMedia>
                <:default>Card with title icon and status</:default>
              </card.Title>
            </:default>
            <:headerMedia><IconIndicator
                @kind="succeeded"
                @size={{16}}
                @label="Succeeded"
              /></:headerMedia>
            <:actions>
              <card.Actions
                @overflowMenuLabel="More actions for Card with title icon and status"
                as |Action|
              >
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Edit Card with title icon and status"
                    @renderIcon={{Edit}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
                <Action>
                  <Button
                    @kind="ghost"
                    @hasIconOnly={{true}}
                    @iconDescription="Delete Card with title icon and status"
                    @renderIcon={{TrashCan}}
                    @size="sm"
                    {{on "click" stopPropagation}}
                    {{on "click" onActionClick}}
                  />
                </Action>
              </card.Actions>
            </:actions>
          </card.Header>
          <card.Body>
            The title's media block puts media to the left of the card title.
            The media adapts to the heading area height (min 48px, max 64px).
          </card.Body>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Title Trailing Icon

```gts
import { Card, Grid } from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title>
              <:default>Analytics dashboard</:default>
              <:titleEnd><Bee @size={{16}} /></:titleEnd>
            </card.Title>
          </card.Header>
          <card.Body>
            The trailing icon adapts to the title size. In productive density,
            use 16px icons.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card @density="expressive" as |card|>
          <card.Header>
            <card.Title>
              <:default>Analytics dashboard</:default>
              <:titleEnd><Bee @size={{24}} /></:titleEnd>
            </card.Title>
          </card.Header>
          <card.Body>
            The trailing icon adapts to the title size. In expressive density,
            use 24px icons.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title @titleTruncate={{2}}>
              <:default>Example of long title text that wraps into three lines
                with icon</:default>
              <:titleEnd><Bee @size={{16}} /></:titleEnd>
            </card.Title>
          </card.Header>
          <card.Body>
            Backup completed successfully. Next run in 23 hours.
          </card.Body>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Truncated Title

```gts
import {
  Button,
  Card,
  Grid,
  IconIndicator,
} from 'carbon-components-ember/components';
import Download from 'carbon-components-ember/components/icons/download';
import Renew from 'carbon-components-ember/components/icons/renew';
import Share from 'carbon-components-ember/components/icons/share';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title
              @titleTruncate={{true}}
              @description="Single-line truncation example"
            >This is a very long title that will be truncated with an ellipsis
              when it exceeds the maximum width</card.Title>
          </card.Header>
          <card.Body>
            The title is truncated to a single line with an ellipsis.
          </card.Body>
          <card.Footer>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Share This is a very long title that will be truncated with an ellipsis when it exceeds the maximum width"
                @renderIcon={{Share}}
                @size="md"
              />
            </card.Action>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Download This is a very long title that will be truncated with an ellipsis when it exceeds the maximum width"
                @renderIcon={{Download}}
                @size="md"
              />
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title
              @titleTruncate={{3}}
              @description="Multi-line truncation example"
            >This is a very long title that will be truncated after three lines.
              It demonstrates the multi-line truncation feature using WebKit
              line clamp. Any content beyond three lines will be hidden with an
              ellipsis.</card.Title>
          </card.Header>
          <card.Body>
            The title is truncated to three lines with an ellipsis.
          </card.Body>
          <card.Footer>
            <div class="card-story__status">
              <IconIndicator @kind="failed" @size={{16}} @label="Failed" />
            </div>
            <card.Action>
              <Button
                @kind="ghost"
                @hasIconOnly={{true}}
                @iconDescription="Retry"
                @renderIcon={{Renew}}
                @size="md"
              />
            </card.Action>
          </card.Footer>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```

### With Video

```gts
import { Card, Grid } from 'carbon-components-ember/components';

<template>
  <div class="card-story__viewport">

    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Header>
            <card.Title
              @description="Watch our latest feature walkthrough"
            >Product demo video</card.Title>
          </card.Header>
          <card.Media @ratio="16x9">
            <video
              class="card-story__video"
              controls
              aria-label="Product demo video"
            >
              <source src="demo-support/sample-video.mp4" type="video/mp4" />
              <track
                kind="captions"
                src="demo-support/sample-captions.vtt"
                srclang="en"
                label="English"
              />
              Your browser does not support the video tag.
            </video>
          </card.Media>
          <card.Body>
            Video content fills the AspectRatio container and maintains the 16:9
            aspect ratio.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Media @ratio="16x9">
            <iframe
              class="card-story__video"
              src="https://www.youtube.com/embed/Veg7njIKUm4?si=B9yWeUzcFHI4ITD1&amp;controls=0"
              title="Tutorial series video"
              frameborder="0"
              allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
              referrerpolicy="strict-origin-when-cross-origin"
            ></iframe>
          </card.Media>
          <card.Header>
            <card.Title @description="Getting started guide">Tutorial series</card.Title>
          </card.Header>
          <card.Body>
            Videos can include a poster image that displays before playback
            starts.
          </card.Body>
        </Card>
      </g.Column>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card as |card|>
          <card.Media @ratio="16x9">
            <iframe
              class="card-story__video"
              src="https://www.youtube.com/embed/Veg7njIKUm4?si=B9yWeUzcFHI4ITD1&amp;controls=0"
              title="Feature walkthrough video"
              frameborder="0"
              allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
              referrerpolicy="strict-origin-when-cross-origin"
            ></iframe>
          </card.Media>
        </Card>
      </g.Column>
    </Grid>

  </div>
</template>
```
