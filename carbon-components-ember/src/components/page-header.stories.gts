import { fn as spy } from 'storybook/test';

import {
  BODY_TEXT,
  BeeIcon,
  BreadcrumbBeeIcon,
  LONG_TITLE,
  OverflowBreadcrumb,
  PAGE_HEADER_ARGS,
  PAGE_HEADER_ARG_TYPES,
  StoryTabs,
  TAB_BAR_TAGS,
  breadcrumbPageActionItems,
  pageActionButtonItems,
  tagFor,
} from '#storybook/fixtures/page-header.gts';
import preview from '#storybook/preview.ts';
import Grid from './grid.gts';
import OperationalTag from './operational-tag.gts';
import Tag from './tag.gts';
import PageHeader from './page-header.gts';
import Header from './ui-shell/header.gts';
import HeaderName from './ui-shell/header-name.gts';
import TruncatedText from './truncated-text.gts';
import guide from './page-header.guide.md?raw';

import '#storybook/styles/page-header.css';

import type { PageHeaderStoryArgs } from '#storybook/fixtures/page-header.gts';

// Mirrors Carbon React's PageHeader stories. Parity gaps:
// - The images are gradients: React's are photographs.

type StoryArgs = PageHeaderStoryArgs & {
  onContentFullyCollapsed: (collapsed: boolean) => void;
  onTitleClipped: (clipped: boolean) => void;
  onContentActionsClipped: (clipped: boolean) => void;
};

const actions = pageActionButtonItems();
const breadcrumbActions = breadcrumbPageActionItems();

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/PageHeader',
  component: PageHeader,
  parameters: {
    guide,
    layout: 'fullscreen',
    docs: {
      description: {
        component:
          "A page's heading, as Carbon React's PageHeader: breadcrumbs, title, actions and tabs that collapse and stick to the top of the page as it scrolls. Import it from `carbon-components-ember/components`. `PageHeader` yields its parts, bound to it: `BreadcrumbBar`, `BreadcrumbOverflow`, `BreadcrumbPageActions`, `Content`, `ContentPageActions`, `ContentText`, `HeroImage`, `ScrollButton`, `TabBar`, `TagOverflow` and `TitleBreadcrumb`. Where React takes a node as a prop (`contentActions`, `pageActions`, `contextualActions`, `tags`, `scroller`), a part takes a named block of that name; a block that takes a param is given the header's observer state, as React's function props are. The breadcrumb bar's `contentActions` and `pageActions` blocks also yield a `ContentPageActions` that knows it's in the bar: use it there, and it shows once the content's own actions scroll out of view. `BreadcrumbOverflow` yields a `BreadcrumbItem` and a `TitleBreadcrumb` to use for its breadcrumbs, and takes `@renderOverflowBreadcrumb`, a component that renders the breadcrumb for the hidden ones.",
      },
    },
  },
  args: {
    ...PAGE_HEADER_ARGS,
    onContentFullyCollapsed: spy(),
    onTitleClipped: spy(),
    onContentActionsClipped: spy(),
  },
  argTypes: {
    ...PAGE_HEADER_ARG_TYPES,
    onContentFullyCollapsed: { table: { category: 'story controls' } },
    onTitleClipped: { table: { category: 'story controls' } },
    onContentActionsClipped: { table: { category: 'story controls' } },
  },
  render: (args: StoryArgs) => <template>
    <StoryTabs as |TabStrip|>
      <PageHeader
        @fullWidthGrid={{args.fullWidthGrid}}
        @narrowGrid={{args.narrowGrid}}
        as |PageHeader|
      >
        <PageHeader.BreadcrumbBar
          @border={{args.border}}
          @pageActionsFlush={{args.pageActionsFlush}}
          @contentActionsFlush={{args.contentActionsFlush}}
          @renderIcon={{if args.renderBreadcrumbIcon BreadcrumbBeeIcon}}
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
              <TitleBreadcrumb
                data-fixed="true"
              >{{args.title}}</TitleBreadcrumb>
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
        <PageHeader.Content @title={{args.title}}>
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
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'The header with its breadcrumb bar, title, subtitle, page actions and a tab bar. Scrolling the page collapses the content and sticks the bar to the top.',
      },
    },
  },
});

export const ContentWithIcon = meta.story({
  render: () => <template>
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
  </template>,
});

export const ContentWithContextualActions = meta.story({
  render: () => <template>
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
  </template>,
});

export const ContentWithHeroImage = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`PageHeader.HeroImage` puts an image beside the content, in a grid column of its own. `@objectFit` sets how the image fills its box.',
      },
    },
  },
  render: () => <template>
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
  </template>,
});

export const ContentWithContextualActionsAndPageActions = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The content's `contextualActions` block holds a `Tag` beside the title, and its `pageActions` block holds `ContentPageActions`, whose `@actions` overflow into a menu. `@titleTruncate` limits the title's lines.",
      },
    },
  },
  render: () => <template>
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
  </template>,
});

export const TabBarWithTabsAndTags = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The tab bar's `tags` block holds a `TagOverflow`, which hides the tags that don't fit behind an overflow tag. Its `scroller` block holds a `ScrollButton` for the tabs.",
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <Header aria-label="Header">
      <HeaderName @href="/">Application header</HeaderName>
    </Header>
    <div class="page-header-story__wrapper">
      <StoryTabs as |TabStrip|>
        <PageHeader as |PageHeader|>
          <PageHeader.BreadcrumbBar
            @border={{args.border}}
            @pageActionsFlush={{args.pageActionsFlush}}
            @contentActionsFlush={{args.contentActionsFlush}}
            @renderIcon={{if args.renderBreadcrumbIcon BreadcrumbBeeIcon}}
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
              <PageHeader.BreadcrumbPageActions
                @actions={{breadcrumbActions}}
              />
            </:pageActions>
          </PageHeader.BreadcrumbBar>
          <PageHeader.Content @title={{args.title}}>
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
                    <Tag @id={{tag.id}} @type={{tag.type}}>{{tag.text}}</Tag>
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
                        <Tag @type={{tag.type}}>{{tag.text}}</Tag>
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
  </template>,
});

export const Compact = meta.story({
  render: (args: StoryArgs) => <template>
    <StoryTabs as |TabStrip|>
      <PageHeader as |PageHeader|>
        <PageHeader.BreadcrumbBar
          @border={{args.border}}
          @pageActionsFlush={{args.pageActionsFlush}}
          @contentActionsFlush={{args.contentActionsFlush}}
          @renderIcon={{if args.renderBreadcrumbIcon BreadcrumbBeeIcon}}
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
        <PageHeader.TabBar>
          <:default><TabStrip /></:default>
          <:tags>
            <PageHeader.TagOverflow>
              <:default>
                {{#each TAB_BAR_TAGS as |tag|}}
                  <Tag @id={{tag.id}} @type={{tag.type}}>{{tag.text}}</Tag>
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
                      <Tag @type={{tag.type}}>{{tag.text}}</Tag>
                    {{/if}}
                  {{/let}}
                {{/each}}
              </:renderPopoverContent>
            </PageHeader.TagOverflow>
          </:tags>
        </PageHeader.TabBar>
      </PageHeader>
    </StoryTabs>
  </template>,
});

export const CustomRenderWithCallbacks = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`@onContentFullyCollapsed`, `@onTitleClipped` and `@onContentActionsClipped` report the header's state. Blocks that take a param get that state, so the page actions show only while the content is expanded, and the breadcrumb bar's content actions only once the content's actions are clipped.",
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <StoryTabs as |TabStrip|>
      <PageHeader
        @fullWidthGrid={{args.fullWidthGrid}}
        @narrowGrid={{args.narrowGrid}}
        @onContentFullyCollapsed={{args.onContentFullyCollapsed}}
        @onTitleClipped={{args.onTitleClipped}}
        @onContentActionsClipped={{args.onContentActionsClipped}}
        as |PageHeader|
      >
        <PageHeader.BreadcrumbBar
          @border={{args.border}}
          @contentActionsFlush={{args.contentActionsFlush}}
          @renderIcon={{if args.renderBreadcrumbIcon BreadcrumbBeeIcon}}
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
        <PageHeader.Content @title={{args.title}}>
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
  </template>,
});

export const WithDisabledStickyTabBar = meta.story({
  render: (args: StoryArgs) => <template>
    <StoryTabs as |TabStrip|>
      <PageHeader
        @fullWidthGrid={{args.fullWidthGrid}}
        @narrowGrid={{args.narrowGrid}}
        as |PageHeader|
      >
        <PageHeader.BreadcrumbBar
          @border={{args.border}}
          @pageActionsFlush={{args.pageActionsFlush}}
          @contentActionsFlush={{args.contentActionsFlush}}
          @renderIcon={{if args.renderBreadcrumbIcon BreadcrumbBeeIcon}}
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
              <TitleBreadcrumb
                data-fixed="true"
              >{{args.title}}</TitleBreadcrumb>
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
        <PageHeader.Content @title={{args.title}}>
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
  </template>,
});
