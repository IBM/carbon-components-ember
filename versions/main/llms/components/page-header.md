# PageHeader

A page's heading, as Carbon React's PageHeader: breadcrumbs, title, actions and tabs that collapse and stick to the top of the page as it scrolls. Import it from `carbon-components-ember/components`. `PageHeader` yields its parts, bound to it: `BreadcrumbBar`, `BreadcrumbOverflow`, `BreadcrumbPageActions`, `Content`, `ContentPageActions`, `ContentText`, `HeroImage`, `ScrollButton`, `TabBar`, `TagOverflow` and `TitleBreadcrumb`. Where React takes a node as a prop (`contentActions`, `pageActions`, `contextualActions`, `tags`, `scroller`), a part takes a named block of that name; a block that takes a param is given the header's observer state, as React's function props are. The breadcrumb bar's `contentActions` and `pageActions` blocks also yield a `ContentPageActions` that knows it's in the bar: use it there, and it shows once the content's own actions scroll out of view. `BreadcrumbOverflow` yields a `BreadcrumbItem` and a `TitleBreadcrumb` to use for its breadcrumbs, and takes `@renderOverflowBreadcrumb`, a component that renders the breadcrumb for the hidden ones.

```js
import { PageHeader } from 'carbon-components-ember/components';
```

Put the header first on the page, right under your app's own header. Its bars stick at the height where it starts, so a space above it stays there as the page scrolls, and the title shows through it.

## Observer Callbacks

The header watches what scrolls out of view, and calls `@onContentFullyCollapsed`, `@onTitleClipped` and `@onContentActionsClipped` with whether it's out of view, each time that changes. Use them to change something outside the header.

Inside it, the blocks that take actions get the same state, as `fullyCollapsed`, `titleClipped` and `contentActionsClipped`. [Custom Render With Callbacks](#custom-render-with-callbacks) shows both.

## BreadcrumbBar

The bar takes a `Breadcrumb`, whose last item can be a `TitleBreadcrumb`, which shows the title once the page's own scrolls out of view. Its `<:contentActions>` and `<:pageActions>` blocks take the buttons at its end.

### BreadcrumbPageActions

It renders icon buttons from its `@actions`, each an object with an `id`, a `label`, a `renderIcon` and an `onClick`, and moves those that don't fit into a menu named by `@overflowMenuLabel`.

## TabBar

Put a `TabList` in the bar and its `TabPanels` after the header, with one `Tabs` around them both. The `<:tags>` block takes tags beside the tabs: in a `TagOverflow`, those that don't fit move into a popover. [Tab Bar With Tabs And Tags](#tab-bar-with-tabs-and-tags) shows it.

### TabBar With scroller button

Put a `ScrollButton` in the `<:scroller>` block, for a button that collapses and expands the header.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@fullWidthGrid` | `boolean \| "xl"` |  | Applies Carbon's full-width grid mode to all internal sub-component grids. Pass `true` for full width or `'xl'` for full width with the xl padding override (matching the deprecated PageHeader `fullWidthGrid` behavior). |
| `@narrowGrid` | `boolean` |  | Applies Carbon's narrow grid mode to all internal sub-component grids. |
| `@onContentActionsClipped` | `(clipped: boolean) => void` |  | Called when the content actions become clipped, or no longer are. |
| `@onContentFullyCollapsed` | `(collapsed: boolean) => void` |  | Called when the content area becomes fully collapsed, or no longer is. |
| `@onTitleClipped` | `(clipped: boolean) => void` |  | Called when the title becomes clipped, or no longer is. |

## Blocks

- default block: Its parts, bound to this header.
  - yields a hash:
    - `BreadcrumbBar`: component
    - `BreadcrumbOverflow`: component
    - `BreadcrumbPageActions`: component
    - `Content`: component
    - `ContentPageActions`: component
    - `ContentText`: component
    - `HeroImage`: component
    - `ScrollButton`: component
    - `TabBar`: component
    - `TagOverflow`: component
    - `TitleBreadcrumb`: component

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

The header with its breadcrumb bar, title, subtitle, page actions and a tab bar. Scrolling the page collapses the content and sticks the bar to the top.

```gts
import { PageHeader } from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BreadcrumbBeeIcon,
  OverflowBreadcrumb,
  StoryTabs,
  breadcrumbPageActionItems,
  pageActionButtonItems,
} from '../fixtures/page-header.gts';

const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

const actions = pageActionButtonItems();

const breadcrumbActions = breadcrumbPageActionItems();

<template>
  <StoryTabs as |TabStrip|>
    <PageHeader @fullWidthGrid={{false}} @narrowGrid={{false}} as |PageHeader|>
      <PageHeader.BreadcrumbBar
        @border={{true}}
        @pageActionsFlush={{false}}
        @contentActionsFlush={{false}}
        @renderIcon={{BreadcrumbBeeIcon}}
      >
        <:default>
          <PageHeader.BreadcrumbOverflow
            @noTrailingSlash={{true}}
            @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
            as |BreadcrumbItem TitleBreadcrumb|
          >
            <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="/#">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @href="/#">Breadcrumb 3</BreadcrumbItem>
            <TitleBreadcrumb data-fixed="true">{{LONG_TITLE}}</TitleBreadcrumb>
          </PageHeader.BreadcrumbOverflow>
        </:default>
        <:contentActions as |_state ContentPageActions|>
          <ContentPageActions @menuButtonLabel="Actions" @actions={{actions}} />
        </:contentActions>
        <:pageActions>
          <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
        </:pageActions>
      </PageHeader.BreadcrumbBar>
      <PageHeader.Content @title={{LONG_TITLE}}>
        <:default>
          <PageHeader.ContentText @subtitle="Subtitle">
            {{BODY_TEXT}}
          </PageHeader.ContentText>
        </:default>
        <:pageActions>
          <PageHeader.ContentPageActions
            @menuButtonLabel="Actions"
            @actions={{actions}}
          />
        </:pageActions>
      </PageHeader.Content>
      <PageHeader.TabBar><TabStrip /></PageHeader.TabBar>
    </PageHeader>
  </StoryTabs>
</template>

// app/fixtures/page-header.gts
import {
  BreadcrumbItem,
  Button,
  Tabs,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Add from 'carbon-components-ember/components/icons/add';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';
import type { PageHeaderContentPageAction } from 'carbon-components-ember/components/page-header/page-header-content-page-actions';
import type TabList from 'carbon-components-ember/components/tabs/tab-list';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;

/** The breadcrumb that holds the ones that don't fit, in an overflow menu. */
export const OverflowBreadcrumb: TOC<{
  Element: HTMLLIElement;
  Args: { hiddenBreadcrumbs: HTMLElement[] };
}> = <template>
  <BreadcrumbItem data-floating-menu-container="true" ...attributes as |item|>
    <item.OverflowMenu
      @align="bottom"
      @ariaLabel="Overflow menu in a breadcrumb"
      as |OverflowMenuItem|
    >
      {{#each @hiddenBreadcrumbs as |element|}}
        <OverflowMenuItem @itemText={{element.innerText}} />
      {{/each}}
    </item.OverflowMenu>
  </BreadcrumbItem>
</template>;

const iconAction = (icon: ButtonSignature['Args']['renderIcon'], n: number) =>
  <template>
    <Button
      @renderIcon={{icon}}
      @iconDescription="Icon Description {{n}}"
      @hasIconOnly={{true}}
      @size="md"
      @kind="ghost"
      ...attributes
    />
  </template> as TOC<{ Element: ButtonSignature['Element'] }>;

const PrimaryAction: TOC<{ Element: ButtonSignature['Element'] }> = <template>
  <Button
    @kind="primary"
    @renderIcon={{Add}}
    @size="md"
    aria-label="Add Primary action"
    ...attributes
  >Primary action</Button>
</template>;

export const pageActionButtonItems = (
  onClick: () => void = (...values: unknown[]) =>
    console.log('onClick', ...values),
): PageHeaderContentPageAction[] => [
  ...[
    [AiGenerate, 'action1'],
    [Activity, 'action2'],
    [Activity, 'action3'],
    [Activity, 'action4'],
  ].map(([icon, id], index) => ({
    id: id as string,
    onClick,
    body: iconAction(icon as ButtonSignature['Args']['renderIcon'], index + 1),
    menuItem: { label: `action ${index + 1}` },
  })),
  {
    id: 'primary-action',
    onClick,
    body: PrimaryAction,
    menuItem: { label: 'Add Primary action' },
  },
];

export const breadcrumbPageActionItems = (
  onClick: () => void = (...values: unknown[]) =>
    console.log('onClick', ...values),
): PageHeaderBreadcrumbPageActionItem[] => [
  {
    id: 'breadcrumb-action-1',
    label: 'Icon Description 1',
    renderIcon: Activity,
    onClick,
  },
  {
    id: 'breadcrumb-action-2',
    label: 'Icon Description 2',
    renderIcon: AiGenerate,
    onClick,
  },
  {
    id: 'breadcrumb-action-3',
    label: 'Icon Description 3',
    renderIcon: CloudFoundry1,
    onClick,
  },
];

const TabStrip: TOC<{
  Element: HTMLDivElement;
  Args: { list: WithBoundArgs<typeof TabList, 'tabs'> };
}> = <template>
  <@list aria-label="List of tabs" ...attributes as |Tab|>
    <Tab>Tab 1</Tab>
    <Tab>Tab 2</Tab>
    <Tab>Tab 3</Tab>
    <Tab>Tab 4</Tab>
    <Tab>Tab 5</Tab>
    <Tab>Tab 6</Tab>
    <Tab>Tab 7</Tab>
  </@list>
</template>;

export const StoryTabs: TOC<{
  Blocks: { default: [TabStrip: WithBoundArgs<typeof TabStrip, 'list'>] };
}> = <template>
  <Tabs as |TabList TabPanels|>
    {{yield (component TabStrip list=TabList)}}
    <TabPanels as |TabPanel|>
      <TabPanel class="page-header-story__tall-panel">Tab Panel 1</TabPanel>
      <TabPanel class="page-header-story__tall-panel">Tab Panel 2</TabPanel>
      <TabPanel class="page-header-story__tall-panel">Tab Panel 3</TabPanel>
      <TabPanel class="page-header-story__tall-panel">Tab Panel 4</TabPanel>
      <TabPanel class="page-header-story__tall-panel">Tab Panel 5</TabPanel>
      <TabPanel class="page-header-story__tall-panel">Tab Panel 6</TabPanel>
      <TabPanel class="page-header-story__tall-panel">Tab Panel 7</TabPanel>
    </TabPanels>
  </Tabs>
</template>;
```

### Content With Icon

```gts
// As in an example above: OverflowBreadcrumb, breadcrumbPageActionItems.

import { PageHeader } from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BeeIcon,
  LONG_TITLE,
  OverflowBreadcrumb,
  breadcrumbPageActionItems,
} from '../fixtures/page-header.gts';

const breadcrumbActions = breadcrumbPageActionItems();

<template>
  <PageHeader as |PageHeader|>
    <PageHeader.BreadcrumbBar>
      <:default>
        <PageHeader.BreadcrumbOverflow
          @noTrailingSlash={{true}}
          @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
          as |BreadcrumbItem|
        >
          <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
          <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
        </PageHeader.BreadcrumbOverflow>
      </:default>
      <:pageActions>
        <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
      </:pageActions>
    </PageHeader.BreadcrumbBar>
    <PageHeader.Content @title={{LONG_TITLE}} @renderIcon={{BeeIcon}}>
      <PageHeader.ContentText @subtitle="Subtitle">
        {{BODY_TEXT}}
      </PageHeader.ContentText>
    </PageHeader.Content>
  </PageHeader>
</template>

// app/fixtures/page-header.gts
import { BreadcrumbItem } from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';

export const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;
```

### Content With Contextual Actions

```gts
// As in an example above: OverflowBreadcrumb, breadcrumbPageActionItems.

import { PageHeader, Tag } from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BreadcrumbBeeIcon,
  LONG_TITLE,
  OverflowBreadcrumb,
  breadcrumbPageActionItems,
} from '../fixtures/page-header.gts';

const breadcrumbActions = breadcrumbPageActionItems();

<template>
  <PageHeader as |PageHeader|>
    <PageHeader.BreadcrumbBar @renderIcon={{BreadcrumbBeeIcon}}>
      <:default>
        <PageHeader.BreadcrumbOverflow
          @noTrailingSlash={{true}}
          @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
          as |BreadcrumbItem|
        >
          <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
          <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
        </PageHeader.BreadcrumbOverflow>
      </:default>
      <:pageActions>
        <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
      </:pageActions>
    </PageHeader.BreadcrumbBar>
    <PageHeader.Content @title={{LONG_TITLE}} @titleTruncate={{1}}>
      <:contextualActions>
        <Tag @type="blue" @size="lg">Tag</Tag>
      </:contextualActions>
      <:default>
        <PageHeader.ContentText @subtitle="Subtitle">
          {{BODY_TEXT}}
        </PageHeader.ContentText>
      </:default>
    </PageHeader.Content>
  </PageHeader>
</template>

// app/fixtures/page-header.gts
import { BreadcrumbItem } from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';

export const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;
```

### Content With Hero Image

`PageHeader.HeroImage` puts an image beside the content, in a grid column of its own. `@objectFit` sets how the image fills its box.

```gts
// As in an example above: OverflowBreadcrumb.

import { Grid, PageHeader } from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BreadcrumbBeeIcon,
  LONG_TITLE,
  OverflowBreadcrumb,
} from '../fixtures/page-header.gts';

<template>
  <PageHeader as |PageHeader|>
    <Grid as |grid|>
      <grid.Column @lg={{8}} @md={{4}} @sm={{4}}>
        <PageHeader.BreadcrumbBar
          @border={{false}}
          @renderIcon={{BreadcrumbBeeIcon}}
        >
          <PageHeader.BreadcrumbOverflow
            @noTrailingSlash={{true}}
            @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
            as |BreadcrumbItem|
          >
            <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
          </PageHeader.BreadcrumbOverflow>
        </PageHeader.BreadcrumbBar>
        <PageHeader.Content @title={{LONG_TITLE}}>
          <PageHeader.ContentText @subtitle="Subtitle">
            {{BODY_TEXT}}
          </PageHeader.ContentText>
        </PageHeader.Content>
      </grid.Column>
      <grid.Column @lg={{8}} @md={{4}} @sm={{0}}>
        <PageHeader.HeroImage @objectFit="cover">
          <picture>
            <source srcset="page-header-2x1.svg" media="(min-width: 66rem)" />
            <source srcset="page-header-3x2.svg" media="(max-width: 66rem)" />
            <img
              class="page-header-story__hero"
              src="page-header-2x1.svg"
              alt="A gradient"
            />
          </picture>
        </PageHeader.HeroImage>
      </grid.Column>
    </Grid>
  </PageHeader>
</template>

// app/fixtures/page-header.gts
import { BreadcrumbItem } from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';

import type { TOC } from '@ember/component/template-only';

export const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;
```

### Content With Contextual Actions And Page Actions

The content's `contextualActions` block holds a `Tag` beside the title, and its `pageActions` block holds `ContentPageActions`, whose `@actions` overflow into a menu. `@titleTruncate` limits the title's lines.

```gts
// As in an example above: OverflowBreadcrumb, iconAction, pageActionButtonItems, breadcrumbPageActionItems.

import { PageHeader, Tag } from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BreadcrumbBeeIcon,
  LONG_TITLE,
  OverflowBreadcrumb,
  breadcrumbPageActionItems,
  pageActionButtonItems,
} from '../fixtures/page-header.gts';

const actions = pageActionButtonItems();

const breadcrumbActions = breadcrumbPageActionItems();

<template>
  <PageHeader as |PageHeader|>
    <PageHeader.BreadcrumbBar @renderIcon={{BreadcrumbBeeIcon}}>
      <:default>
        <PageHeader.BreadcrumbOverflow
          @noTrailingSlash={{true}}
          @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
          as |BreadcrumbItem|
        >
          <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
          <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
        </PageHeader.BreadcrumbOverflow>
      </:default>
      <:pageActions>
        <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
      </:pageActions>
    </PageHeader.BreadcrumbBar>
    <PageHeader.Content @title={{LONG_TITLE}} @titleTruncate={{1}}>
      <:contextualActions>
        <Tag @type="blue" @size="lg">Tag</Tag>
      </:contextualActions>
      <:pageActions>
        <PageHeader.ContentPageActions
          @menuButtonLabel="Actions"
          @actions={{actions}}
        />
      </:pageActions>
      <:default>
        <PageHeader.ContentText @subtitle="Subtitle">
          {{BODY_TEXT}}
        </PageHeader.ContentText>
      </:default>
    </PageHeader.Content>
  </PageHeader>
</template>

// app/fixtures/page-header.gts
import { BreadcrumbItem, Button } from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Add from 'carbon-components-ember/components/icons/add';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';
import type { PageHeaderContentPageAction } from 'carbon-components-ember/components/page-header/page-header-content-page-actions';

export const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;

const PrimaryAction: TOC<{ Element: ButtonSignature['Element'] }> = <template>
  <Button
    @kind="primary"
    @renderIcon={{Add}}
    @size="md"
    aria-label="Add Primary action"
    ...attributes
  >Primary action</Button>
</template>;
```

### Tab Bar With Tabs And Tags

The tab bar's `tags` block holds a `TagOverflow`, which hides the tags that don't fit behind an overflow tag. Its `scroller` block holds a `ScrollButton` for the tabs.

```gts
// As in an example above: OverflowBreadcrumb, iconAction, pageActionButtonItems, breadcrumbPageActionItems, TabStrip, StoryTabs.

import {
  Header,
  HeaderName,
  OperationalTag,
  PageHeader,
  TruncatedText,
} from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BreadcrumbBeeIcon,
  OverflowBreadcrumb,
  StoryTabs,
  TAB_BAR_TAGS,
  TabBarTag,
  breadcrumbPageActionItems,
  pageActionButtonItems,
  tagFor,
} from '../fixtures/page-header.gts';

const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

const actions = pageActionButtonItems();

const breadcrumbActions = breadcrumbPageActionItems();

<template>
  <Header aria-label="Header">
    <HeaderName @href="/">Application header</HeaderName>
  </Header>
  <div class="page-header-story__wrapper">
    <StoryTabs as |TabStrip|>
      <PageHeader as |PageHeader|>
        <PageHeader.BreadcrumbBar
          @border={{true}}
          @pageActionsFlush={{false}}
          @contentActionsFlush={{false}}
          @renderIcon={{BreadcrumbBeeIcon}}
        >
          <:default>
            <PageHeader.BreadcrumbOverflow
              @noTrailingSlash={{true}}
              @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
              as |BreadcrumbItem TitleBreadcrumb|
            >
              <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
              <BreadcrumbItem @href="/#">Breadcrumb 2</BreadcrumbItem>
              <BreadcrumbItem @href="/#">Breadcrumb 3</BreadcrumbItem>
              <TitleBreadcrumb data-fixed="true">
                <TruncatedText
                  @value="Virtual-Machine-DAL-really-long-title-example"
                  @align="bottom"
                  @lines={{1}}
                />
              </TitleBreadcrumb>
            </PageHeader.BreadcrumbOverflow>
          </:default>
          <:contentActions as |_state ContentPageActions|>
            <ContentPageActions
              @menuButtonLabel="Actions"
              @actions={{actions}}
            />
          </:contentActions>
          <:pageActions>
            <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
          </:pageActions>
        </PageHeader.BreadcrumbBar>
        <PageHeader.Content @title={{LONG_TITLE}}>
          <:pageActions>
            <PageHeader.ContentPageActions
              @menuButtonLabel="Actions"
              @actions={{actions}}
            />
          </:pageActions>
          <:default>
            <PageHeader.ContentText @subtitle="Subtitle">
              {{BODY_TEXT}}
            </PageHeader.ContentText>
          </:default>
        </PageHeader.Content>
        <PageHeader.TabBar>
          <:default><TabStrip /></:default>
          <:tags>
            <PageHeader.TagOverflow>
              <:default>
                {{#each TAB_BAR_TAGS as |tag|}}
                  <TabBarTag @tag={{tag}} @id={{tag.id}} />
                {{/each}}
              </:default>
              <:renderOverflowTag as |hidden toggle open triggerId|>
                <OperationalTag
                  @id={{triggerId}}
                  @text="+{{hidden.length}}"
                  aria-expanded={{if open "true" "false"}}
                  aria-label="Show {{hidden.length}} more tags"
                  {{on "click" toggle}}
                />
              </:renderOverflowTag>
              <:renderPopoverContent as |hidden|>
                {{#each hidden as |element|}}
                  {{#let (tagFor element) as |tag|}}
                    {{#if tag}}
                      <TabBarTag @tag={{tag}} />
                    {{/if}}
                  {{/let}}
                {{/each}}
              </:renderPopoverContent>
            </PageHeader.TagOverflow>
          </:tags>
          <:scroller><PageHeader.ScrollButton /></:scroller>
        </PageHeader.TabBar>
      </PageHeader>
    </StoryTabs>
  </div>
</template>

// app/fixtures/page-header.gts
import {
  BreadcrumbItem,
  Button,
  OperationalTag,
  Tabs,
  Tag,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Add from 'carbon-components-ember/components/icons/add';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';
import type { PageHeaderContentPageAction } from 'carbon-components-ember/components/page-header/page-header-content-page-actions';
import type TabList from 'carbon-components-ember/components/tabs/tab-list';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;

const PrimaryAction: TOC<{ Element: ButtonSignature['Element'] }> = <template>
  <Button
    @kind="primary"
    @renderIcon={{Add}}
    @size="md"
    aria-label="Add Primary action"
    ...attributes
  >Primary action</Button>
</template>;

interface TabBarTagArgs {
  id: string;
  text: string;
  type: 'blue' | 'purple' | 'red';
  operational?: boolean;
}

export const TAB_BAR_TAGS: TabBarTagArgs[] = [
  { id: 'example-tag-1', type: 'blue', text: 'Tag 1' },
  { id: 'example-tag-2', type: 'purple', text: 'Tag 2' },
  { id: 'example-tag-3', type: 'red', text: 'Tag 3' },
  { id: 'example-tag-4', type: 'blue', text: 'Tag 4', operational: true },
  { id: 'example-tag-5', type: 'purple', text: 'Tag 5' },
  { id: 'example-tag-6', type: 'red', text: 'Tag 6' },
];

interface TabBarTagSignature {
  Args: { tag: TabBarTagArgs; id?: string };
}

/** One of the tab bar's tags; the fourth can be clicked. */
export const TabBarTag: TOC<TabBarTagSignature> = <template>
  {{#if @tag.operational}}
    <OperationalTag @id={{@id}} @type={{@tag.type}} @text={{@tag.text}} />
  {{else}}
    <Tag @id={{@id}} @type={{@tag.type}}>{{@tag.text}}</Tag>
  {{/if}}
</template>;

/** The tag with this element's `id`, to show again in the popover. */
export const tagFor = (element: HTMLElement) =>
  TAB_BAR_TAGS.find((tag) => tag.id === element.id);
```

### Compact

```gts
// As in an example above: OverflowBreadcrumb, iconAction, pageActionButtonItems, breadcrumbPageActionItems, TabStrip, StoryTabs, TAB_BAR_TAGS.

import {
  OperationalTag,
  PageHeader,
  TruncatedText,
} from 'carbon-components-ember/components';
import {
  BreadcrumbBeeIcon,
  OverflowBreadcrumb,
  StoryTabs,
  TAB_BAR_TAGS,
  TabBarTag,
  breadcrumbPageActionItems,
  pageActionButtonItems,
  tagFor,
} from '../fixtures/page-header.gts';

const actions = pageActionButtonItems();

const breadcrumbActions = breadcrumbPageActionItems();

<template>
  <StoryTabs as |TabStrip|>
    <PageHeader as |PageHeader|>
      <PageHeader.BreadcrumbBar
        @border={{true}}
        @pageActionsFlush={{false}}
        @contentActionsFlush={{false}}
        @renderIcon={{BreadcrumbBeeIcon}}
      >
        <:default>
          <PageHeader.BreadcrumbOverflow
            @noTrailingSlash={{true}}
            @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
            as |BreadcrumbItem TitleBreadcrumb|
          >
            <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="/#">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @href="/#">Breadcrumb 3</BreadcrumbItem>
            <TitleBreadcrumb data-fixed="true">
              <TruncatedText
                @value="Virtual-Machine-DAL-really-long-title-example"
                @align="bottom"
                @lines={{1}}
              />
            </TitleBreadcrumb>
          </PageHeader.BreadcrumbOverflow>
        </:default>
        <:contentActions as |_state ContentPageActions|>
          <ContentPageActions @menuButtonLabel="Actions" @actions={{actions}} />
        </:contentActions>
        <:pageActions>
          <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
        </:pageActions>
      </PageHeader.BreadcrumbBar>
      <PageHeader.TabBar>
        <:default><TabStrip /></:default>
        <:tags>
          <PageHeader.TagOverflow>
            <:default>
              {{#each TAB_BAR_TAGS as |tag|}}
                <TabBarTag @tag={{tag}} @id={{tag.id}} />
              {{/each}}
            </:default>
            <:renderOverflowTag as |hidden toggle open triggerId|>
              <OperationalTag
                @id={{triggerId}}
                @text="+{{hidden.length}}"
                aria-expanded={{if open "true" "false"}}
                aria-label="Show {{hidden.length}} more tags"
                {{on "click" toggle}}
              />
            </:renderOverflowTag>
            <:renderPopoverContent as |hidden|>
              {{#each hidden as |element|}}
                {{#let (tagFor element) as |tag|}}
                  {{#if tag}}
                    <TabBarTag @tag={{tag}} />
                  {{/if}}
                {{/let}}
              {{/each}}
            </:renderPopoverContent>
          </PageHeader.TagOverflow>
        </:tags>
      </PageHeader.TabBar>
    </PageHeader>
  </StoryTabs>
</template>

// app/fixtures/page-header.gts
import {
  BreadcrumbItem,
  Button,
  OperationalTag,
  Tabs,
  Tag,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Add from 'carbon-components-ember/components/icons/add';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';
import type { PageHeaderContentPageAction } from 'carbon-components-ember/components/page-header/page-header-content-page-actions';
import type TabList from 'carbon-components-ember/components/tabs/tab-list';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;

const PrimaryAction: TOC<{ Element: ButtonSignature['Element'] }> = <template>
  <Button
    @kind="primary"
    @renderIcon={{Add}}
    @size="md"
    aria-label="Add Primary action"
    ...attributes
  >Primary action</Button>
</template>;

interface TabBarTagArgs {
  id: string;
  text: string;
  type: 'blue' | 'purple' | 'red';
  operational?: boolean;
}

interface TabBarTagSignature {
  Args: { tag: TabBarTagArgs; id?: string };
}

/** One of the tab bar's tags; the fourth can be clicked. */
export const TabBarTag: TOC<TabBarTagSignature> = <template>
  {{#if @tag.operational}}
    <OperationalTag @id={{@id}} @type={{@tag.type}} @text={{@tag.text}} />
  {{else}}
    <Tag @id={{@id}} @type={{@tag.type}}>{{@tag.text}}</Tag>
  {{/if}}
</template>;

/** The tag with this element's `id`, to show again in the popover. */
export const tagFor = (element: HTMLElement) =>
  TAB_BAR_TAGS.find((tag) => tag.id === element.id);
```

### Custom Render With Callbacks

`@onContentFullyCollapsed`, `@onTitleClipped` and `@onContentActionsClipped` report the header's state. Blocks that take a param get that state, so the page actions show only while the content is expanded, and the breadcrumb bar's content actions only once the content's actions are clipped.

```gts
// As in an example above: OverflowBreadcrumb, iconAction, pageActionButtonItems, breadcrumbPageActionItems, TabStrip, StoryTabs.

import { PageHeader } from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BreadcrumbBeeIcon,
  OverflowBreadcrumb,
  StoryTabs,
  breadcrumbPageActionItems,
  pageActionButtonItems,
} from '../fixtures/page-header.gts';

const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

const actions = pageActionButtonItems();

const breadcrumbActions = breadcrumbPageActionItems();

const onContentFullyCollapsed = (...values: unknown[]) =>
  console.log('onContentFullyCollapsed', ...values);
const onTitleClipped = (...values: unknown[]) =>
  console.log('onTitleClipped', ...values);
const onContentActionsClipped = (...values: unknown[]) =>
  console.log('onContentActionsClipped', ...values);

<template>
  <StoryTabs as |TabStrip|>
    <PageHeader
      @fullWidthGrid={{false}}
      @narrowGrid={{false}}
      @onContentFullyCollapsed={{onContentFullyCollapsed}}
      @onTitleClipped={{onTitleClipped}}
      @onContentActionsClipped={{onContentActionsClipped}}
      as |PageHeader|
    >
      <PageHeader.BreadcrumbBar
        @border={{true}}
        @contentActionsFlush={{false}}
        @renderIcon={{BreadcrumbBeeIcon}}
      >
        <:default>
          <PageHeader.BreadcrumbOverflow
            @noTrailingSlash={{true}}
            @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
            as |BreadcrumbItem|
          >
            <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="#">Breadcrumb 2</BreadcrumbItem>
          </PageHeader.BreadcrumbOverflow>
        </:default>
        <:contentActions as |state ContentPageActions|>
          {{#if state.contentActionsClipped}}
            <ContentPageActions
              @menuButtonLabel="Actions"
              @actions={{actions}}
            />
          {{/if}}
        </:contentActions>
        <:pageActions>
          <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
        </:pageActions>
      </PageHeader.BreadcrumbBar>
      <PageHeader.Content @title={{LONG_TITLE}}>
        <:pageActions as |state|>
          {{#unless state.fullyCollapsed}}
            <PageHeader.ContentPageActions
              @menuButtonLabel="Actions"
              @actions={{actions}}
            />
          {{/unless}}
        </:pageActions>
        <:default>
          <PageHeader.ContentText @subtitle="Subtitle">
            {{BODY_TEXT}}
          </PageHeader.ContentText>
        </:default>
      </PageHeader.Content>
      <PageHeader.TabBar><TabStrip /></PageHeader.TabBar>
    </PageHeader>
  </StoryTabs>
</template>

// app/fixtures/page-header.gts
import {
  BreadcrumbItem,
  Button,
  Tabs,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Add from 'carbon-components-ember/components/icons/add';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';
import type { PageHeaderContentPageAction } from 'carbon-components-ember/components/page-header/page-header-content-page-actions';
import type TabList from 'carbon-components-ember/components/tabs/tab-list';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;

const PrimaryAction: TOC<{ Element: ButtonSignature['Element'] }> = <template>
  <Button
    @kind="primary"
    @renderIcon={{Add}}
    @size="md"
    aria-label="Add Primary action"
    ...attributes
  >Primary action</Button>
</template>;
```

### With Disabled Sticky Tab Bar

```gts
// As in an example above: OverflowBreadcrumb, iconAction, pageActionButtonItems, breadcrumbPageActionItems, TabStrip, StoryTabs.

import { PageHeader } from 'carbon-components-ember/components';
import {
  BODY_TEXT,
  BreadcrumbBeeIcon,
  OverflowBreadcrumb,
  StoryTabs,
  breadcrumbPageActionItems,
  pageActionButtonItems,
} from '../fixtures/page-header.gts';

const LONG_TITLE =
  'Virtual-Machine-DAL-really-long-title-example-that-goes-at-least-2-lines-long';

const actions = pageActionButtonItems();

const breadcrumbActions = breadcrumbPageActionItems();

<template>
  <StoryTabs as |TabStrip|>
    <PageHeader @fullWidthGrid={{false}} @narrowGrid={{false}} as |PageHeader|>
      <PageHeader.BreadcrumbBar
        @border={{true}}
        @pageActionsFlush={{false}}
        @contentActionsFlush={{false}}
        @renderIcon={{BreadcrumbBeeIcon}}
      >
        <:default>
          <PageHeader.BreadcrumbOverflow
            @noTrailingSlash={{true}}
            @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
            as |BreadcrumbItem TitleBreadcrumb|
          >
            <BreadcrumbItem @href="/#">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="/#">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @href="/#">Breadcrumb 3</BreadcrumbItem>
            <TitleBreadcrumb data-fixed="true">{{LONG_TITLE}}</TitleBreadcrumb>
          </PageHeader.BreadcrumbOverflow>
        </:default>
        <:contentActions as |_state ContentPageActions|>
          <ContentPageActions @menuButtonLabel="Actions" @actions={{actions}} />
        </:contentActions>
        <:pageActions>
          <PageHeader.BreadcrumbPageActions @actions={{breadcrumbActions}} />
        </:pageActions>
      </PageHeader.BreadcrumbBar>
      <PageHeader.Content @title={{LONG_TITLE}}>
        <:pageActions>
          <PageHeader.ContentPageActions
            @menuButtonLabel="Actions"
            @actions={{actions}}
          />
        </:pageActions>
        <:default>
          <PageHeader.ContentText @subtitle="Subtitle">
            {{BODY_TEXT}}
          </PageHeader.ContentText>
        </:default>
      </PageHeader.Content>
      <PageHeader.TabBar @disableStickyTabBar={{true}}>
        <TabStrip />
      </PageHeader.TabBar>
    </PageHeader>
  </StoryTabs>
</template>

// app/fixtures/page-header.gts
import {
  BreadcrumbItem,
  Button,
  Tabs,
} from 'carbon-components-ember/components';
import Activity from 'carbon-components-ember/components/icons/activity';
import Add from 'carbon-components-ember/components/icons/add';
import AiGenerate from 'carbon-components-ember/components/icons/ai-generate';
import Bee from 'carbon-components-ember/components/icons/bee';
import CloudFoundry1 from 'carbon-components-ember/components/icons/cloud-foundry_1';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { PageHeaderBreadcrumbPageActionItem } from 'carbon-components-ember/components/page-header/page-header-breadcrumb-page-actions';
import type { PageHeaderContentPageAction } from 'carbon-components-ember/components/page-header/page-header-content-page-actions';
import type TabList from 'carbon-components-ember/components/tabs/tab-list';

export const BODY_TEXT =
  'Built for modern teams, our technology platform simplifies complexity with powerful APIs, real-time collaboration tools, and seamless integration. From deployment to monitoring, we help you ship faster, scale efficiently, and stay in control every step of the way.';

export const BreadcrumbBeeIcon: TOC<object> = <template>
  <Bee @size={{16}} />
</template>;

const PrimaryAction: TOC<{ Element: ButtonSignature['Element'] }> = <template>
  <Button
    @kind="primary"
    @renderIcon={{Add}}
    @size="md"
    aria-label="Add Primary action"
    ...attributes
  >Primary action</Button>
</template>;
```
