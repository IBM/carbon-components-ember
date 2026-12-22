import { trackedObject } from '@ember/reactive/collections';
import { expect, fn, waitFor } from 'storybook/test';

import {
  MainForm,
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
  SummaryDetails,
  TEARSHEET_ARGS,
  TEARSHEET_ARG_TYPES,
} from '#storybook/fixtures/tearsheet.gts';
import { StepsTearsheet } from '#storybook/fixtures/tearsheet-steps.gts';
import preview from '#storybook/preview.ts';
import Button from './button.gts';
import ButtonSet from './button-set.gts';
import BottomPanelOpenFilled from './icons/bottom-panel-open-filled.ts';
import ProgressIndicator from './progress-indicator.gts';
import RightPanelClose from './icons/right-panel-close.ts';
import StackProvider from './tearsheet/stack-provider.gts';
import Tabs from './tabs.gts';
import Tearsheet from './tearsheet.gts';

import '#storybook/styles/tearsheet.css';

import type { TearsheetStoryArgs } from '#storybook/fixtures/tearsheet.gts';
import type { TearsheetSignature } from './tearsheet.gts';

// Carbon React parity gaps (Components/Tearsheet):
// - The toggles for the header's actions, AI label and title icons are
//   there, but a named block can't be passed conditionally: each
//   combination is its own invocation in `StoryHeaderContent`.
// - The panel triggers are `IconButton`s, which take `wrapperClasses`; React's
//   story passes it to `Button`, which hands it on untyped.
// - `launcherButtonRef` isn't passed: the native <dialog> returns focus to
//   the button that opened it.
// - No exit animation: a closing tearsheet leaves at once, as `ComposedModal`
//   has no presence support yet (#1543).
// - `withSteps` and `withStepsAndHorizontalProgressIndicator` keep their step
//   state in the story, where React's use `@carbon/utilities-react`'s
//   `StepProvider`, and leave out its steps' `aria-label`s, which don't
//   contain their visible text (axe's label-content-name-mismatch).
// - The stacking stories' "Open Tearsheet 1" button sits under an open
//   tearsheet, which is in the top layer, where React's `z-index` keeps it
//   above.
// - The Storybook-only `Tearsheet.stories.mdx` docs page isn't ported.

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

// Each story opens its tearsheet, as Carbon React's do, and has a button to
// open it again once closed.
function sheetState(args: StoryArgs, open = true) {
  const state = trackedObject({
    open,
    collapsed: false,
    summaryPanelOpen: false,
    influencerPanelOpen: false,
    summaryTrigger: undefined as HTMLElement | undefined,
    influencerTrigger: undefined as HTMLElement | undefined,
  });

  return {
    state,
    footer: footerActions((event: Event) => {
      state.open = false;
      args.onClose?.(event);
    }),
    launch: () => {
      state.open = true;
    },
    close: (event: Event) => {
      state.open = false;
      args.onClose?.(event);
    },
    collapse: (collapsed: boolean) => {
      state.collapsed = collapsed;
    },
    openSummary: () => {
      state.summaryPanelOpen = true;
    },
    closeSummary: () => {
      state.summaryPanelOpen = false;
    },
    openInfluencer: () => {
      state.influencerPanelOpen = true;
    },
    closeInfluencer: () => {
      state.influencerPanelOpen = false;
    },
    captureSummary: (element: HTMLElement) => {
      state.summaryTrigger = element;
    },
    captureInfluencer: (element: HTMLElement) => {
      state.influencerTrigger = element;
    },
  };
}

const STACK_DESCRIPTION =
  'This is a description for the tearsheet, providing an opportunity to describe the flow over a couple of lines in the header of the tearsheet.';

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Tearsheet',
  component: Tearsheet,
  parameters: {
    docs: {
      // An open tearsheet covers the page and makes the rest of it inert, so
      // each story gets its own iframe.
      story: { inline: false, iframeHeight: '640px' },
      description: {
        component:
          "A tearsheet: a modal that covers most of the page for a task of its own. `Tearsheet` is a `ComposedModal` that yields its regions as named blocks, each with its part already connected to it: `<:header as |Header|>`, `<:influencer as |Influencer|>`, `<:body as |Body|>` and `<:footer as |Footer|>`.\n\n`Header` yields `HeaderContent` and `NavigationBar`; `HeaderContent` has blocks for its `title`, `label`, `description`, `titleStart`, `titleEnd`, `headerActions` (which yields `HeaderActions`, whose `HeaderActionItem`s move into a menu once they don't fit) and `decorator` (an AI label). `NavigationBar` has a `scroller` block for a `ScrollButton`. `Body` yields `MainContent` and `SummaryContent`. Scrolling the main content collapses the header.\n\n`@open` opens it, and it closes when `@open` becomes `false`: `@onClose` hears the close button, Escape and a click outside. Put the tearsheets of a flow in a `StackProvider` to stack them. On a small screen, and in the `narrow` variant, the influencer and the summary become side panels, which `@influencerPanelOpen` and `@summaryPanelOpen` open.",
      },
    },
    controls: {
      exclude: [
        'containerClassName',
        'open',
        'onClose',
        'selectorPrimaryFocus',
        'preventCloseOnClickOutside',
      ],
    },
  },
  argTypes: TEARSHEET_ARG_TYPES,
  args: {
    ...TEARSHEET_ARGS,
    onClose: fn(),
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A `Tearsheet` with a header, a body and a footer, opened by `@open` and closed through `@onClose`.',
      },
    },
  },
  render: (args: StoryArgs) => {
    const sheet = sheetState(args);
    const { state } = sheet;

    return <template>
      <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
      <Tearsheet
        @open={{state.open}}
        @onClose={{sheet.close}}
        @variant={{args.variant}}
        @ariaLabel={{or args.ariaLabel undefined}}
        @preventCloseOnClickOutside={{args.preventCloseOnClickOutside}}
        @selectorPrimaryFocus={{args.selectorPrimaryFocus}}
        @influencerWidth={{args.influencerWidth}}
        @summaryContentWidth={{args.summaryContentWidth}}
        @verticalGap={{args.verticalGap}}
        @keepMounted={{args.keepMounted}}
      >
        <:header as |Header|>
          <Header
            @hideCloseButton={{args.hideCloseButton}}
            @disableHeaderCollapse={{args.disableHeaderCollapse}}
            @closeIconDescription={{args.closeIconDescription}}
            @onHeaderCollapse={{sheet.collapse}}
            as |HeaderContent|
          >
            <StoryHeaderContent
              @HeaderContent={{HeaderContent}}
              @label={{args.label}}
              @title={{args.title}}
              @description={{args.description}}
              @expandable={{true}}
              @actionCount={{args.headerActionCount}}
              @hasAILabel={{args.hasAILabel}}
              @hasTitleStart={{args.hasTitleStart}}
              @hasTitleEnd={{args.hasTitleEnd}}
              @collapsed={{state.collapsed}}
            />
          </Header>
        </:header>
        <:body as |Body|>
          <Body as |MainContent SummaryContent|>
            <MainContent @isFlush={{args.isFlush}}>
              <PanelTriggers><PanelTrigger
                  @summary={{true}}
                  @label="Open right panel"
                  @expanded={{state.summaryPanelOpen}}
                  @onCapture={{sheet.captureSummary}}
                  @onClick={{sheet.openSummary}}
                ><RightPanelClose /></PanelTrigger></PanelTriggers>
              <MainForm @detailed={{true}} />
            </MainContent>
            <SummaryContent
              @summaryPanelOpen={{state.summaryPanelOpen}}
              @onSummaryPanelClose={{sheet.closeSummary}}
              @summaryPanelTriggerRef={{state.summaryTrigger}}
            ><SummaryDetails /></SummaryContent>
          </Body>
        </:body>
        <:footer as |Footer|>
          <Footer @actions={{sheet.footer}} />
        </:footer>
      </Tearsheet>
    </template>;
  },
});

Default.test(
  'opens with the dialog named by its title, and its close button closes it',
  async ({ canvas, userEvent, args }) => {
    const dialog = await canvas.findByRole('dialog', {
      name: 'Title of the tearsheet',
    });

    await expect(dialog).toHaveAttribute('open');
    await userEvent.click(canvas.getByRole('button', { name: 'Close' }));
    await expect(args.onClose).toHaveBeenCalled();
    await waitFor(() => expect(dialog).not.toBeInTheDocument());
  },
);

export const WithInfluencer = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The `influencer` block adds a side panel beside the main content. On a small screen it becomes a panel that `@influencerPanelOpen` opens. The story's `hasAILabel` control puts an `AILabel` in `HeaderContent`'s `decorator` block.",
      },
    },
  },
  args: { hasAILabel: true },
  render: (args: StoryArgs) => {
    const sheet = sheetState(args);
    const { state } = sheet;

    return <template>
      <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
      <Tearsheet
        @open={{state.open}}
        @onClose={{sheet.close}}
        @variant={{args.variant}}
        @preventCloseOnClickOutside={{true}}
        @selectorPrimaryFocus="#input1"
        @influencerWidth={{args.influencerWidth}}
        @summaryContentWidth={{args.summaryContentWidth}}
        @verticalGap={{args.verticalGap}}
        @keepMounted={{args.keepMounted}}
      >
        <:header as |Header|>
          <Header
            @hideCloseButton={{args.hideCloseButton}}
            @disableHeaderCollapse={{args.disableHeaderCollapse}}
            @closeIconDescription={{args.closeIconDescription}}
            @onHeaderCollapse={{sheet.collapse}}
            as |HeaderContent|
          >
            <StoryHeaderContent
              @HeaderContent={{HeaderContent}}
              @label="Customer data"
              @title="Title of the tearsheet"
              @description={{args.description}}
              @expandable={{true}}
              @actionCount={{3}}
              @hasAILabel={{args.hasAILabel}}
              @collapsed={{state.collapsed}}
            />
          </Header>
        </:header>
        <:influencer as |Influencer|>
          <Influencer
            @influencerPanelOpen={{state.influencerPanelOpen}}
            @onInfluencerPanelClose={{sheet.closeInfluencer}}
            @influencerPanelTriggerRef={{state.influencerTrigger}}
          >
            <ProgressIndicator @vertical={{true}} as |ProgressStep|>
              <ProgressStep @label="Step 1" @secondaryLabel="Optional label" />
              <ProgressStep @label="Step 2" />
              <ProgressStep @label="Step 3" />
            </ProgressIndicator>
          </Influencer>
        </:influencer>
        <:body as |Body|>
          <Body as |MainContent|>
            <MainContent @isFlush={{args.isFlush}}>
              <PanelTriggers><PanelTrigger
                  @label="Open influencer panel"
                  @expanded={{state.influencerPanelOpen}}
                  @onCapture={{sheet.captureInfluencer}}
                  @onClick={{sheet.openInfluencer}}
                ><RightPanelClose /></PanelTrigger></PanelTriggers>
              <MainForm />
            </MainContent>
          </Body>
        </:body>
        <:footer as |Footer|>
          <Footer @actions={{sheet.footer}} />
        </:footer>
      </Tearsheet>
    </template>;
  },
});

export const WithTabs = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The header's `NavigationBar` holds a `TabList` and, in its `scroller` block, a `ScrollButton`. The body holds the matching `TabPanels`.",
      },
    },
  },
  render: (args: StoryArgs) => {
    const sheet = sheetState(args);
    const { state } = sheet;

    return <template>
      <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
      <Tabs as |TabList TabPanels|>
        <Tearsheet
          @open={{state.open}}
          @onClose={{sheet.close}}
          @variant={{args.variant}}
          @influencerWidth={{args.influencerWidth}}
          @summaryContentWidth={{args.summaryContentWidth}}
          @verticalGap={{args.verticalGap}}
          @keepMounted={{args.keepMounted}}
        >
          <:header as |Header|>
            <Header
              @hideCloseButton={{args.hideCloseButton}}
              @disableHeaderCollapse={{args.disableHeaderCollapse}}
              @closeIconDescription={{args.closeIconDescription}}
              @onHeaderCollapse={{sheet.collapse}}
              as |HeaderContent NavigationBar|
            >
              <StoryHeaderContent
                @HeaderContent={{HeaderContent}}
                @label="Customer data"
                @title="Title of the tearsheet"
                @description={{args.description}}
                @expandable={{true}}
                @actionCount={{3}}
                @hasAILabel={{args.hasAILabel}}
                @collapsed={{state.collapsed}}
              />
              <NavigationBar>
                <:default>
                  <TabList aria-label="Tab list" as |Tab|>
                    <Tab>Tab 1</Tab>
                    <Tab>Tab 2</Tab>
                    <Tab>Tab 3</Tab>
                    <Tab>Tab 4</Tab>
                    <Tab>Tab 5</Tab>
                    <Tab>Tab 6</Tab>
                    <Tab>Tab 7</Tab>
                  </TabList>
                </:default>
                <:scroller as |ScrollButton|><ScrollButton /></:scroller>
              </NavigationBar>
            </Header>
          </:header>
          <:body as |Body|>
            <Body as |MainContent SummaryContent|>
              <MainContent @isFlush={{args.isFlush}}>
                <PanelTriggers><PanelTrigger
                    @summary={{true}}
                    @label="Open right panel"
                    @expanded={{state.summaryPanelOpen}}
                    @onCapture={{sheet.captureSummary}}
                    @onClick={{sheet.openSummary}}
                  ><RightPanelClose /></PanelTrigger></PanelTriggers>
                <TabPanels as |TabPanel|>
                  <TabPanel>Tab Panel 1</TabPanel>
                  <TabPanel>Tab Panel 2</TabPanel>
                  <TabPanel>Tab Panel 3</TabPanel>
                  <TabPanel>Tab Panel 4</TabPanel>
                  <TabPanel>Tab Panel 5</TabPanel>
                  <TabPanel>Tab Panel 6</TabPanel>
                  <TabPanel>Tab Panel 7</TabPanel>
                </TabPanels>
              </MainContent>
              <SummaryContent
                @summaryPanelOpen={{state.summaryPanelOpen}}
                @onSummaryPanelClose={{sheet.closeSummary}}
                @summaryPanelTriggerRef={{state.summaryTrigger}}
              ><SummaryDetails @items={{3}} /></SummaryContent>
            </Body>
          </:body>
          <:footer as |Footer|>
            <Footer @actions={{sheet.footer}} />
          </:footer>
        </Tearsheet>
      </Tabs>
    </template>;
  },
});

export const narrowTearsheet = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@variant="narrow"` makes a narrower tearsheet. Its influencer and summary are always side panels.',
      },
    },
  },
  args: { variant: 'narrow' },
  render: (args: StoryArgs) => {
    const sheet = sheetState(args);
    const { state } = sheet;

    return <template>
      <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
      <Tearsheet
        @open={{state.open}}
        @onClose={{sheet.close}}
        @variant="narrow"
        @verticalGap="5.5rem"
        @keepMounted={{args.keepMounted}}
      >
        <:header as |Header|>
          <Header
            @hideCloseButton={{args.hideCloseButton}}
            @disableHeaderCollapse={{args.disableHeaderCollapse}}
            @closeIconDescription={{args.closeIconDescription}}
            @onHeaderCollapse={{sheet.collapse}}
            as |HeaderContent|
          >
            <StoryHeaderContent
              @HeaderContent={{HeaderContent}}
              @label="Customer data"
              @title="Title of the tearsheet"
              @description={{args.description}}
              @expandable={{true}}
              @actionCount={{3}}
              @hasAILabel={{args.hasAILabel}}
              @collapsed={{state.collapsed}}
            />
          </Header>
        </:header>
        <:influencer as |Influencer|>
          <Influencer
            @influencerPanelOpen={{state.influencerPanelOpen}}
            @onInfluencerPanelClose={{sheet.closeInfluencer}}
            @influencerPanelTriggerRef={{state.influencerTrigger}}
          >
            <ProgressIndicator @vertical={{true}} as |ProgressStep|>
              <ProgressStep @label="Step 1" @secondaryLabel="Optional label" />
              <ProgressStep @label="Step 2" />
              <ProgressStep @label="Step 3" />
            </ProgressIndicator>
          </Influencer>
        </:influencer>
        <:body as |Body|>
          <Body as |MainContent SummaryContent|>
            <MainContent @isFlush={{args.isFlush}}>
              <PanelTriggers>
                <PanelTrigger
                  @label="Open influencer"
                  @expanded={{state.influencerPanelOpen}}
                  @onCapture={{sheet.captureInfluencer}}
                  @onClick={{sheet.openInfluencer}}
                ><RightPanelClose /></PanelTrigger>
                <PanelTrigger
                  @summary={{true}}
                  @label="Open summary panel"
                  @expanded={{state.summaryPanelOpen}}
                  @onCapture={{sheet.captureSummary}}
                  @onClick={{sheet.openSummary}}
                ><RightPanelClose /></PanelTrigger>
              </PanelTriggers>
              <MainForm />
            </MainContent>
            <SummaryContent
              @summaryPanelOpen={{state.summaryPanelOpen}}
              @onSummaryPanelClose={{sheet.closeSummary}}
              @summaryPanelTriggerRef={{state.summaryTrigger}}
            ><SummaryDetails /></SummaryContent>
          </Body>
        </:body>
        <:footer as |Footer|>
          <Footer @actions={{sheet.footer}} />
        </:footer>
      </Tearsheet>
    </template>;
  },
});

// Three tearsheets, each opened from the last. A tearsheet takes its
// variant from `variants`.
type Variants = ['wide' | 'narrow', 'wide' | 'narrow', 'wide' | 'narrow'];

function stackedStory(variants: Variants) {
  return (args: StoryArgs) => {
    const state = trackedObject({
      one: true,
      two: false,
      three: false,
      collapsedOne: false,
      collapsedTwo: false,
    });

    const close = (key: 'one' | 'two' | 'three') => (event: Event) => {
      state[key] = false;
      args.onClose?.(event);
    };

    const open = (key: 'one' | 'two' | 'three') => () => {
      state[key] = true;
    };

    const toggleOne = () => {
      state.one = !state.one;
    };

    const closeOne = close('one');
    const closeTwo = close('two');
    const closeThree = close('three');
    const footerOne = footerActions(closeOne);
    const footerTwo = footerActions(closeTwo);
    const footerThree = footerActions(closeThree);

    const collapseOne = (collapsed: boolean) => {
      state.collapsedOne = collapsed;
    };

    const collapseTwo = (collapsed: boolean) => {
      state.collapsedTwo = collapsed;
    };

    const openTwo = open('two');
    const openThree = open('three');
    const [first, second, third] = variants;
    const gap = (variant: 'wide' | 'narrow') =>
      variant === 'narrow' ? '5.5rem' : undefined;

    return <template>
      <div class="tearsheet-story__stack-buttons">
        <Button {{on "click" toggleOne}} aria-haspopup="dialog">Open Tearsheet 1</Button>
      </div>
      <div class="tearsheet-story__small-screen-button">
        <Button
          @kind="ghost"
          @hasIconOnly={{true}}
          @iconDescription="Open Tearsheet 1"
          @tooltipPosition="bottom"
          aria-haspopup="dialog"
          {{on "click" toggleOne}}
        ><BottomPanelOpenFilled /></Button>
      </div>
      <StackProvider @stackStepSize="lg">
        <Tearsheet
          @open={{state.one}}
          @onClose={{closeOne}}
          @variant={{first}}
          @verticalGap={{gap first}}
        >
          <:header as |Header|>
            <Header
              @hideCloseButton={{args.hideCloseButton}}
              @disableHeaderCollapse={{args.disableHeaderCollapse}}
              @closeIconDescription={{args.closeIconDescription}}
              @onHeaderCollapse={{collapseOne}}
              as |HeaderContent|
            >
              <StoryHeaderContent
                @HeaderContent={{HeaderContent}}
                @label="Customer data"
                @title="Tearsheet 1"
                @description={{STACK_DESCRIPTION}}
                @actionCount={{1}}
                @hasAILabel={{args.hasAILabel}}
                @collapsed={{state.collapsedOne}}
                as |HeaderActionItem size|
              >
                <HeaderActionItem @overflowItemLabel="Open Tearsheet 2">
                  <Button
                    @kind="tertiary"
                    @size={{size}}
                    aria-haspopup="dialog"
                    {{on "click" openTwo}}
                  >Open Tearsheet 2</Button>
                </HeaderActionItem>
              </StoryHeaderContent>
            </Header>
          </:header>
          <:body as |Body|>
            <Body as |MainContent SummaryContent|>
              <MainContent @isFlush={{args.isFlush}}>
                <MainForm @groups={{1}} />
              </MainContent>
              <SummaryContent><SummaryDetails
                  @heading="Summary Details"
                /></SummaryContent>
            </Body>
          </:body>
          <:footer as |Footer|>
            <Footer @actions={{footerOne}} />
          </:footer>
        </Tearsheet>
        <Tearsheet
          @open={{state.two}}
          @onClose={{closeTwo}}
          @variant={{second}}
          @verticalGap={{gap second}}
        >
          <:header as |Header|>
            <Header
              @hideCloseButton={{args.hideCloseButton}}
              @disableHeaderCollapse={{args.disableHeaderCollapse}}
              @closeIconDescription={{args.closeIconDescription}}
              @onHeaderCollapse={{collapseTwo}}
              as |HeaderContent|
            >
              <StoryHeaderContent
                @HeaderContent={{HeaderContent}}
                @label="Customer data"
                @title="Tearsheet 2"
                @description={{STACK_DESCRIPTION}}
                @actionCount={{1}}
                @hasAILabel={{args.hasAILabel}}
                @collapsed={{state.collapsedTwo}}
                as |HeaderActionItem size|
              >
                <HeaderActionItem @overflowItemLabel="Open Tearsheet 3">
                  <Button
                    @kind="tertiary"
                    @size={{size}}
                    aria-haspopup="dialog"
                    {{on "click" openThree}}
                  >Open Tearsheet 3</Button>
                </HeaderActionItem>
              </StoryHeaderContent>
            </Header>
          </:header>
          <:body as |Body|>
            <Body as |MainContent SummaryContent|>
              <MainContent @isFlush={{args.isFlush}}>
                <MainForm @groups={{1}} @idPrefix="tearsheet-2-" />
              </MainContent>
              <SummaryContent><SummaryDetails
                  @heading="Summary Details"
                  @plainHeading={{true}}
                /></SummaryContent>
            </Body>
          </:body>
          <:footer as |Footer|>
            <Footer @actions={{footerTwo}} />
          </:footer>
        </Tearsheet>
        <Tearsheet
          @open={{state.three}}
          @onClose={{closeThree}}
          @variant={{third}}
          @verticalGap={{gap third}}
        >
          <:header as |Header|>
            <Header
              @hideCloseButton={{args.hideCloseButton}}
              @disableHeaderCollapse={{args.disableHeaderCollapse}}
              @closeIconDescription={{args.closeIconDescription}}
              as |HeaderContent|
            >
              <StoryHeaderContent
                @HeaderContent={{HeaderContent}}
                @label="Customer data"
                @title="Tearsheet 3"
                @description={{STACK_DESCRIPTION}}
                @hasAILabel={{args.hasAILabel}}
              />
            </Header>
          </:header>
          <:body as |Body|>
            <Body as |MainContent SummaryContent|>
              <MainContent @isFlush={{args.isFlush}}>
                <MainForm @groups={{1}} @idPrefix="tearsheet-3-" />
              </MainContent>
              <SummaryContent><SummaryDetails
                  @heading="Summary Details"
                  @plainHeading={{true}}
                /></SummaryContent>
            </Body>
          </:body>
          <:footer as |Footer|>
            <Footer @actions={{footerThree}} />
          </:footer>
        </Tearsheet>
      </StackProvider>
    </template>;
  };
}

export const StackingTearsheet = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Tearsheets inside a `StackProvider` stack as each opens another: the ones behind step back, sized by `@stackStepSize`.',
      },
    },
  },
  render: stackedStory(['wide', 'wide', 'wide']),
});

export const stackingWithDifferentSizes = meta.story({
  render: stackedStory(['wide', 'narrow', 'wide']),
});

export const stackingNarrowTearsheets = meta.story({
  render: stackedStory(['narrow', 'narrow', 'narrow']),
});

export const WithCustomFooterActions = meta.story({
  render: (args: StoryArgs) => {
    const sheet = sheetState(args);
    const { state } = sheet;

    return <template>
      <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
      <Tearsheet
        @open={{state.open}}
        @onClose={{sheet.close}}
        @variant={{args.variant}}
        @preventCloseOnClickOutside={{true}}
        @selectorPrimaryFocus="#input1"
        @influencerWidth={{args.influencerWidth}}
        @summaryContentWidth={{args.summaryContentWidth}}
        @verticalGap={{args.verticalGap}}
        @keepMounted={{args.keepMounted}}
      >
        <:header as |Header|>
          <Header
            @hideCloseButton={{args.hideCloseButton}}
            @disableHeaderCollapse={{args.disableHeaderCollapse}}
            @closeIconDescription={{args.closeIconDescription}}
            @onHeaderCollapse={{sheet.collapse}}
            as |HeaderContent|
          >
            <StoryHeaderContent
              @HeaderContent={{HeaderContent}}
              @label="Customer data"
              @title="Title of the tearsheet"
              @description={{args.description}}
              @expandable={{true}}
              @hasTitleStart={{true}}
              @actionCount={{3}}
              @hasAILabel={{args.hasAILabel}}
              @collapsed={{state.collapsed}}
            />
          </Header>
        </:header>
        <:body as |Body|>
          <Body as |MainContent SummaryContent|>
            <MainContent @isFlush={{args.isFlush}}>
              <PanelTriggers><PanelTrigger
                  @summary={{true}}
                  @label="Open right panel"
                  @expanded={{state.summaryPanelOpen}}
                  @onCapture={{sheet.captureSummary}}
                  @onClick={{sheet.openSummary}}
                ><RightPanelClose /></PanelTrigger></PanelTriggers>
              <MainForm @groups={{2}} />
            </MainContent>
            <SummaryContent
              @summaryPanelOpen={{state.summaryPanelOpen}}
              @onSummaryPanelClose={{sheet.closeSummary}}
              @summaryPanelTriggerRef={{state.summaryTrigger}}
            ><SummaryDetails /></SummaryContent>
          </Body>
        </:body>
        <:footer as |Footer|>
          <Footer>
            <ButtonSet
              @fluid={{true}}
              class="cds--tearsheet__footer-button-set"
              as |Button|
            >
              <Button
                @kind="ghost"
                @size={{if (eq args.variant "narrow") "xl" "2xl"}}
                {{on "click" sheet.close}}
              >Cancel</Button>
              <Button
                @kind="secondary"
                @size={{if (eq args.variant "narrow") "xl" "2xl"}}
              >Back</Button>
              <Button
                @kind="primary"
                @size={{if (eq args.variant "narrow") "xl" "2xl"}}
              >Submit</Button>
            </ButtonSet>
          </Footer>
        </:footer>
      </Tearsheet>
    </template>;
  },
});

export const withSteps = meta.story({
  render: (args: StoryArgs) => {
    const sheet = sheetState(args);

    return <template>
      <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
      <StepsTearsheet
        @open={{sheet.state.open}}
        @onClose={{sheet.close}}
        @variant={{args.variant}}
        @hasAILabel={{args.hasAILabel}}
        @hideCloseButton={{args.hideCloseButton}}
        @disableHeaderCollapse={{args.disableHeaderCollapse}}
        @closeIconDescription={{args.closeIconDescription}}
        @verticalGap={{args.verticalGap}}
        @keepMounted={{args.keepMounted}}
      />
    </template>;
  },
});

export const withStepsAndHorizontalProgressIndicator = meta.story({
  render: (args: StoryArgs) => {
    const sheet = sheetState(args);

    return <template>
      <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
      <StepsTearsheet
        @open={{sheet.state.open}}
        @onClose={{sheet.close}}
        @progressIndicator="horizontal"
        @variant={{args.variant}}
        @hasAILabel={{args.hasAILabel}}
        @hideCloseButton={{args.hideCloseButton}}
        @disableHeaderCollapse={{args.disableHeaderCollapse}}
        @closeIconDescription={{args.closeIconDescription}}
        @verticalGap={{args.verticalGap}}
        @keepMounted={{args.keepMounted}}
      />
    </template>;
  },
});
