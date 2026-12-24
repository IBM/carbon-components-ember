import { concat } from '@ember/helper';
import { trackedObject } from '@ember/reactive/collections';
import { RenderStory } from 'ember-storybook';
import { expect, fn as spy } from 'storybook/test';

import { skipLabelInName } from '#storybook/a11y.ts';
import preview from '#storybook/preview.ts';
import Button from './button.gts';
import Card from './card.gts';
import Grid from './grid.gts';
import IconIndicator from './icon-indicator.gts';
import Tag from './tag.gts';
import Analytics from './icons/analytics.ts';
import ArrowRight from './icons/arrow-right.ts';
import Bee from './icons/bee.ts';
import Copy from './icons/copy.ts';
import DirectionFork from './icons/direction-fork.ts';
import Download from './icons/download.ts';
import Edit from './icons/edit.ts';
import Favorite from './icons/favorite.ts';
import Notification from './icons/notification.ts';
import Renew from './icons/renew.ts';
import Settings from './icons/settings.ts';
import Share from './icons/share.ts';
import Time from './icons/time.ts';
import TrashCan from './icons/trash-can.ts';
import View from './icons/view.ts';
import guide from './card.guide.md?raw';

import '#storybook/styles/card.css';

import type { TOC } from '@ember/component/template-only';
import type { ButtonSignature } from './button.gts';
import type { CardSignature } from './card.gts';

// Parity gaps with Carbon React's Card stories:
// - The header's overflow menu is the classic `OverflowMenu`: React's is the
//   menu-based one, which comes with the v12 flags (#1363).
// - `WithVideo`: the first card plays a local sample clip, since React's
//   YouTube watch URL isn't a video file. The iframe cards load YouTube, so
//   the story is excluded from the test run and from screenshots.

type StoryArgs = CardSignature['Args'] & {
  label: string;
  title: string;
  description: string;
  bodyText: string;
  titleTruncate: boolean;
  actionCount: number;
  /** Story-only: called on a card click, through `{{on "click"}}`. */
  onClick: () => void;
  /** Story-only: called when a header or footer action is clicked. */
  onActionClick: () => void;
};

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

// The explanation Carbon React's Card stories give each AI label.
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

// As Carbon React's actions do, so a click on one doesn't reach a clickable
// card.
const stopPropagation = (event: Event) => event.stopPropagation();

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Preview/preview__Card',
  component: Card,
  parameters: {
    guide,
    layout: 'fullscreen',
    docs: {
      description: {
        component:
          "A card holds content and actions about one subject. `Card` yields its parts: `Header` (with a `Title`, media in its `<:headerMedia>` block, `Actions` in its `<:actions>` block and an AI label in its `<:decorator>` block), `Media`, `Body` and `Footer`. Each action goes in an `Action`: the one `Actions` yields in the header, the card's in the footer. Header actions that don't fit move into an overflow menu. `Title` takes media beside it in its `<:titleMedia>` block. `@density` picks the `productive` or `expressive` title, `@clickable` (or `@href`) makes the whole card clickable, and `@horizontal` puts the media beside a `Content` holding the header, body and footer. Don't put controls in a clickable card.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/card.gts)",
      },
    },
  },
  decorators: [
    (Story, context) => <template>
      <div class="card-story__viewport">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
  argTypes: {
    density: { control: 'select', options: ['productive', 'expressive'] },
    renderFooterIcon: { table: { disable: true } },
    label: { control: 'text', description: 'The label above the title.' },
    title: { control: 'text', description: 'The title text.' },
    description: {
      control: 'text',
      description: 'The description below the title.',
    },
    bodyText: { control: 'text', description: 'The body copy.' },
    titleTruncate: {
      control: 'boolean',
      description: 'Cuts the title off with an ellipsis when it overflows.',
    },
    actionCount: {
      control: { type: 'number', min: 0, max: 8 },
      description: 'How many icon actions to show in the header (0 to 8).',
    },
    onClick: { table: { disable: true } },
    onActionClick: { table: { disable: true } },
  },
  args: {
    density: 'productive',
    clickable: false,
    disabled: false,
    horizontal: false,
    label: 'Example',
    title: 'Card title',
    description: '',
    bodyText: 'Use the controls panel to customise this card.',
    titleTruncate: false,
    actionCount: 0,
    onClick: spy(),
    onActionClick: spy(),
  },
});

const noControls = { controls: { disable: true } };

export const Default = meta.story({
  render: (args: StoryArgs) => <template>
    <Grid as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @density={{args.density}}
          @clickable={{args.clickable}}
          @disabled={{args.disabled}}
          @horizontal={{args.horizontal}}
          as |card|
        >
          <card.Media @ratio="16x9">
            <img src="card/placeholder-16x9.svg" alt="" width="100%" />
          </card.Media>
          <card.Content>
            {{! A named block can't be passed conditionally, so the header without actions is its own branch. }}
            {{#if args.actionCount}}
              <card.Header>
                <:default>
                  <card.Title
                    @label={{if args.label args.label}}
                    @description={{if args.description args.description}}
                    @titleTruncate={{args.titleTruncate}}
                  >{{args.title}}</card.Title>
                </:default>
                <:actions>
                  <card.Actions
                    @overflowMenuLabel={{concat "More actions for " args.title}}
                    as |Action|
                  >
                    {{#each (actionsFor args.actionCount) as |item|}}
                      <Action>
                        <Button
                          @kind="ghost"
                          @hasIconOnly={{true}}
                          @iconDescription={{concat item.label " " args.title}}
                          @renderIcon={{item.icon}}
                          @size="sm"
                        />
                      </Action>
                    {{/each}}
                  </card.Actions>
                </:actions>
              </card.Header>
            {{else}}
              <card.Header>
                <card.Title
                  @label={{if args.label args.label}}
                  @description={{if args.description args.description}}
                  @titleTruncate={{args.titleTruncate}}
                >{{args.title}}</card.Title>
              </card.Header>
            {{/if}}
            <card.Body>{{args.bodyText}}</card.Body>
          </card.Content>
        </Card>
      </g.Column>
    </Grid>
  </template>,
});

Default.test('renders the title, body and media', async ({ canvas }) => {
  await expect(canvas.getByText('Card title')).toBeVisible();
  await expect(canvas.getByText('Example')).toBeVisible();
});

export const Clickable = meta.story({
  // As Carbon React's: the title names each card, whose body text shows too.
  parameters: {
    ...noControls,
    a11y: skipLabelInName,
    docs: {
      description: {
        story:
          '`@clickable` turns the whole card into one action: a click on it fires its `{{on}}` handler. With `@href` it renders an `<a>` instead, for a link to another page. A clickable card needs an accessible name, from `aria-label` or `aria-labelledby`.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card
          @clickable={{true}}
          aria-labelledby="clickable-title-usage"
          aria-describedby="clickable-body-usage"
          {{on "click" args.onClick}}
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
          {{on "click" args.onClick}}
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
          {{on "click" args.onClick}}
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
          {{on "click" args.onClick}}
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
  </template>,
});

Clickable.test(
  'a clickable card calls its click handler',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(canvas.getByRole('button', { name: /Usage report/ }));
    await expect(args.onClick).toHaveBeenCalledOnce();
  },
);

export const Disabled = meta.story({
  parameters: {
    ...noControls,
    docs: {
      description: {
        story:
          "`@disabled` mutes the card and exposes the state to assistive technology. It doesn't disable what's inside, so pass `@disabled` to the card's buttons and inputs yourself.",
      },
    },
  },
  render: () => {
    const state = trackedObject({ disabled: true });

    const toggle = () => {
      state.disabled = !state.disabled;
    };

    return <template>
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
    </template>;
  },
});

export const Minimal = meta.story({
  parameters: {
    ...noControls,
    docs: {
      description: {
        story:
          'A card needs only the parts it uses: a lone `card.Body`, or a `card.Header`, `card.Body` and `card.Footer`.',
      },
    },
  },
  render: () => <template>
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
  </template>,
});

export const WithDensities = meta.story({
  parameters: {
    ...noControls,
    docs: {
      description: {
        story:
          "`@density` sets the title's type style: `productive` (the default) or the larger `expressive`.",
      },
    },
  },
  render: () => <template>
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
  </template>,
});

// **Experimental:** `card.Header`'s `<:decorator>` block yields an `AILabel`;
// the header's own content then goes in `<:default>`.
export const WithAILabel = meta.story({
  parameters: {
    ...noControls,
    docs: {
      description: {
        story:
          "The header's `decorator` block yields an `AILabel` already set up for the card, which gets the AI gradient border.",
      },
    },
  },
  render: (args: StoryArgs) => <template>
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
                    {{on "click" args.onActionClick}}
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
                    {{on "click" args.onActionClick}}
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
  </template>,
});

export const WithFlushBody = meta.story({
  parameters: noControls,
  render: () => <template>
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
  </template>,
});

export const WithHeaderActions = meta.story({
  parameters: {
    ...noControls,
    docs: {
      description: {
        story:
          "The header's `actions` block holds `card.Actions`, icon or text buttons aligned to the right of the title, with the rest in an overflow menu.",
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <Grid @withRowGap={{true}} as |g|>
      <g.Column @sm={{4}} @md={{4}} @lg={{4}}>
        <Card {{on "click" args.onClick}} as |card|>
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
                    {{on "click" args.onActionClick}}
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
                    {{on "click" args.onActionClick}}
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
  </template>,
});

export const WithHeaderMedia = meta.story({
  parameters: noControls,
  render: (args: StoryArgs) => <template>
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
                    {{on "click" args.onActionClick}}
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
                    {{on "click" args.onActionClick}}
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
  </template>,
});

export const WithHorizontalMedia = meta.story({
  parameters: {
    ...noControls,
    docs: {
      description: {
        story:
          '`@horizontal` lays out `card.Media` and `card.Content` side by side. `card.Media` must be a direct child of the card.',
      },
    },
  },
  render: () => <template>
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
  </template>,
});

export const WithIcon = meta.story({
  parameters: noControls,
  render: () => <template>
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
  </template>,
});

export const WithMedia = meta.story({
  parameters: {
    ...noControls,
    docs: {
      description: {
        story:
          '`card.Media` holds an image or video in a box with a fixed aspect ratio, set with `@ratio` (`16x9`, `1x1` and so on), at the top of the card.',
      },
    },
  },
  render: () => <template>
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
  </template>,
});

export const WithTitleLeadingIcon = meta.story({
  parameters: noControls,
  render: () => <template>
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
  </template>,
});

export const WithTitleMedia = meta.story({
  parameters: noControls,
  render: (args: StoryArgs) => <template>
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
                    {{on "click" args.onActionClick}}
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
                    {{on "click" args.onActionClick}}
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
                    {{on "click" args.onActionClick}}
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
                    {{on "click" args.onActionClick}}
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
  </template>,
});

export const WithTitleTrailingIcon = meta.story({
  parameters: noControls,
  render: () => <template>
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
  </template>,
});

export const WithTruncatedTitle = meta.story({
  parameters: noControls,
  render: () => <template>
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
  </template>,
});

// Loads YouTube in iframes, so it stays out of the test run and screenshots.
export const WithVideo = meta.story({
  tags: ['!test'],
  parameters: {
    ...noControls,
    // The iframes load from the network and never settle the same way twice.
    screenshot: { disable: true },
  },
  render: () => <template>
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
  </template>,
});
