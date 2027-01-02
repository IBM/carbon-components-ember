# Tearsheet

A tearsheet: a modal that covers most of the page for a task of its own. `Tearsheet` is a `ComposedModal` that yields its regions as named blocks, each with its part already connected to it: `<:header as |Header|>`, `<:influencer as |Influencer|>`, `<:body as |Body|>` and `<:footer as |Footer|>`.

`Header` yields `HeaderContent` and `NavigationBar`; `HeaderContent` has blocks for its `title`, `label`, `description`, `titleStart`, `titleEnd`, `headerActions` (which yields `HeaderActions`, whose `HeaderActionItem`s move into a menu once they don't fit) and `decorator` (an AI label). `NavigationBar` has a `scroller` block for a `ScrollButton`. `Body` yields `MainContent` and `SummaryContent`. Scrolling the main content collapses the header.

`@open` opens it, and it closes when `@open` becomes `false`: `@onClose` hears the close button, Escape and a click outside. Put the tearsheets of a flow in a `StackProvider` to stack them. On a small screen, and in the `narrow` variant, the influencer and the summary become side panels, which `@influencerPanelOpen` and `@summaryPanelOpen` open.

```js
import { Tearsheet } from 'carbon-components-ember/components';
```

## Main Anatomy

A tearsheet has a header, a footer and, between them, a body with the main content and an optional summary. The optional influencer goes beside the body, at its start, for navigation or steps.

```gts
<Tearsheet @open={{this.open}} @onClose={{this.close}} @ariaLabel="Create a cluster">
  <:header as |Header|>
    <Header as |HeaderContent NavigationBar|>…</Header>
  </:header>
  <:influencer as |Influencer|><Influencer>…</Influencer></:influencer>
  <:body as |Body|>
    <Body as |MainContent SummaryContent|>
      <MainContent>…</MainContent>
      <SummaryContent>…</SummaryContent>
    </Body>
  </:body>
  <:footer as |Footer|><Footer @actions={{this.actions}} /></:footer>
</Tearsheet>
```

On a small screen, and in a `narrow` tearsheet, the influencer and the summary are hidden. Give users a button that opens each as a side panel: it sets `@influencerPanelOpen` or `@summaryPanelOpen`, which you clear in `@onInfluencerPanelClose` or `@onSummaryPanelClose`. [Narrow Tearsheet](#narrow-tearsheet) shows it.

## Header

`HeaderContent` holds the label, title and description, and the actions beside them, before the AI label and the close button. Put each action in a `HeaderActionItem` with an `@overflowItemLabel`, its name in the menu it moves to when there's no room.

`NavigationBar` sits at the bottom of the header, for tabs or tags. Its `<:scroller>` block takes a `ScrollButton`, which collapses and expands the header.

### Collapsed header

The header collapses to 40px as the main content scrolls. The buttons in your `HeaderActionItem`s should then shrink to `xs`: `Header`'s `@onHeaderCollapse` is called with whether it's collapsed. The overflow menu's button shrinks by itself.

## Footer

Give the footer its buttons as `@actions`, each with a `label`, a `kind` and an `onClick`. It orders them and sizes them for the screen and the variant. Its block takes your own buttons instead, for a layout of your own, as [With Custom Footer Actions](#with-custom-footer-actions) does.

### Trigger button

Put `aria-haspopup="dialog"` on the button that opens the tearsheet, so screen readers say so before it's pressed.

### Landmark regions

Put the fields of a tearsheet with a form in a `<form>`, inside `MainContent`. For other content, use elements such as `<section>` with a name, so screen reader users can move between its parts.

## Stacking

Render the tearsheets of a flow in one `StackProvider`: each one behind the last opened shrinks and dims. `@stackStepSize` sets how far each sits behind the next, `sm` (0.5rem), `md` (0.75rem) or `lg` (1rem, the default). [Stacking Tearsheet](#stacking-tearsheet) shows three.

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@containerClassName` | `string` |  | An optional class added to the modal container, not the wrapper. |
| `@open` | `boolean` | `false` | Whether the tearsheet is open. |
| `@verticalGap` | `string` | `'88px'` | Gap from the top of the viewport. |
| `@influencerWidth` | `string` |  | Overrides the influencer's default width, `256px`. Accepts any valid CSS length, such as `300px` or `20rem`. |
| `@summaryContentWidth` | `string` |  | Overrides the summary content's default width, `256px`. |
| `@variant` | `"narrow" \| "wide"` | `'wide'` | `wide` or `narrow`. |
| `@ariaLabel` | `string` |  | Names the tearsheet, which otherwise takes its title as its name. |
| `@launcherButtonRef` | `HTMLElement` |  | The element to return focus to once it closes, as `Modal`'s. |
| `@onClose` | `(event: Event) => void` |  | Called when the user asks to close the tearsheet: with its close button, with Escape or with a click outside it. It closes when `@open` becomes `false`, as in Carbon React. |
| `@selectorPrimaryFocus` | `string` |  | A CSS selector for the element that gets focus when the tearsheet opens. |
| `@keepMounted` | `boolean` | `false` | Keeps the tearsheet in the DOM while it's closed, hidden with CSS, to keep its state or to spare the cost of rendering it again. |
| `@preventCloseOnClickOutside` | `boolean` |  | Keeps a click outside the tearsheet from calling `@onClose`, which it otherwise does. |

## Blocks

- `<:header>`: The header, which yields its content and navigation bar.
  - yields `Header` (component)
- `<:influencer>`: A panel at the start of the body, beside it.
  - yields `Influencer` (component)
- `<:body>`: The main content and the summary.
  - yields `Body` (component)
- `<:footer>`: The footer, with its actions.
  - yields `Footer` (component)

## Element

`...attributes` are applied to `HTMLDialogElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

A `Tearsheet` with a header, a body and a footer, opened by `@open` and closed through `@onClose`.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { Button, Tearsheet } from 'carbon-components-ember/components';
import RightPanelClose from 'carbon-components-ember/components/icons/right-panel-close';
import {
  MainForm,
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
  SummaryDetails,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

const DESCRIPTION =
  'Buttons are used to initialize an action, either in the background or foreground of an experience. There are several kinds of buttons. Primary buttons should be used for the principle call to action on the page. Secondary buttons should be used for secondary actions on each page. Danger buttons should be used for a negative action (such as Delete) on the page';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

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

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const sheet = sheetState(args);
const { state } = sheet;

<template>
  <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
  <Tearsheet
    @open={{state.open}}
    @onClose={{sheet.close}}
    @variant="wide"
    @ariaLabel={{or "" undefined}}
    @preventCloseOnClickOutside={{true}}
    @selectorPrimaryFocus="#input1"
    @influencerWidth="256px"
    @summaryContentWidth="256px"
    @verticalGap="88px"
    @keepMounted={{false}}
  >
    <:header as |Header|>
      <Header
        @hideCloseButton={{false}}
        @disableHeaderCollapse={{false}}
        @closeIconDescription="Close"
        @onHeaderCollapse={{sheet.collapse}}
        as |HeaderContent|
      >
        <StoryHeaderContent
          @HeaderContent={{HeaderContent}}
          @label="Customer data"
          @title="Title of the tearsheet"
          @description={{DESCRIPTION}}
          @expandable={{true}}
          @actionCount={{3}}
          @hasAILabel={{false}}
          @hasTitleStart={{true}}
          @hasTitleEnd={{false}}
          @collapsed={{state.collapsed}}
        />
      </Header>
    </:header>
    <:body as |Body|>
      <Body as |MainContent SummaryContent|>
        <MainContent @isFlush={{false}}>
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
</template>

// app/fixtures/tearsheet.gts
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Form,
  FormGroup,
  IconButton,
  NumberInput,
  TextInput,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';
import captureElement from '../modifiers/capture-element.ts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export interface TearsheetStoryArgs {
  ariaLabel: string;
  closeIconDescription: string;
  description: string;
  disableHeaderCollapse: boolean;
  hasAILabel: boolean;
  hasTitleEnd: boolean;
  hasTitleStart: boolean;
  headerActionCount: number;
  hideCloseButton: boolean;
  influencerWidth: string;
  isFlush: boolean;
  keepMounted: boolean;
  label: string;
  preventCloseOnClickOutside: boolean;
  selectorPrimaryFocus: string;
  summaryContentWidth: string;
  title: string;
  variant: NonNullable<TearsheetSignature['Args']['variant']>;
  verticalGap: string;
}

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

const TearsheetAIExplanation: TOC<object> = <template>
  <div class="ai-label-explanation">
    <p class="secondary">AI Explained</p>
    <h3>84%</h3>
    <p class="secondary bold">Confidence score</p>
    <p class="secondary">
      This is not really Lorem Ipsum but the spell checker did not like the
      previous text with it's non-words which is why this unwieldy sentence,
      should one choose to call it that, here.
    </p>
    <hr />
    <p class="secondary">Model type</p>
    <p class="bold">Foundation model</p>
  </div>
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

const StoryActions: TOC<{
  Args: {
    HeaderActions: HeaderActions;
    count?: number;
    size?: ButtonSignature['Args']['size'];
    /** The block has the actions, in place of "Action 1", "Action 2"... */
    custom?: boolean;
  };
  Blocks: {
    default: [
      HeaderActionItem: HeaderActionItem,
      size: ButtonSignature['Args']['size'],
    ];
  };
}> = <template>
  <@HeaderActions @menuButtonProps={{MENU_BUTTON_PROPS}} as |HeaderActionItem|>
    {{#if @custom}}
      {{yield HeaderActionItem @size}}
    {{else}}
      {{#each (numbers @count) as |number|}}
        <HeaderActionItem @overflowItemLabel="Action {{number}}">
          <Button @kind="tertiary" @size={{@size}}>Action {{number}}</Button>
        </HeaderActionItem>
      {{/each}}
    {{/if}}
  </@HeaderActions>
</template>;

/**
 * A description with a toggle that shows all of it, as most of React's
 * stories have, or plain text.
 */
const StoryDescription: TOC<{
  Args: { value?: string; expandable?: boolean };
}> = <template>
  {{~#if @expandable~}}
    {{~#if @value~}}
      <TruncatedText
        @id="header-description__truncatedText"
        @value={{@value}}
        @type="expand"
        @expandLabel="Read more"
        @collapseLabel="Read less"
      />
    {{~/if~}}
  {{~else~}}
    {{~@value~}}
  {{~/if~}}
</template>;

export class StoryHeaderContent extends Component<{
  Args: {
    HeaderContent: HeaderContent;
    title: string;
    label?: string;
    description?: string;
    /** Shows the description with a toggle that expands it. */
    expandable?: boolean;
    actionCount?: number;
    hasAILabel?: boolean;
    hasTitleStart?: boolean;
    hasTitleEnd?: boolean;
    /** The header has collapsed: its actions shrink. */
    collapsed?: boolean;
  };
  Blocks: {
    /** Actions in place of "Action 1", "Action 2"..., which get the item and size. */
    default: [
      HeaderActionItem: HeaderActionItem,
      size: ButtonSignature['Args']['size'],
    ];
  };
}> {
  @service('carbon.feature-flags') declare featureFlags: FeatureFlagsService;

  // As Carbon React's: v12 actions are `md`; v11's shrink as the header collapses.
  get actionSize() {
    if (this.featureFlags.enabled('enable-v12-release')) {
      return 'md';
    }

    return this.args.collapsed ? 'xs' : 'sm';
  }

  get hasActions() {
    return Number(this.args.actionCount) > 0;
  }

  <template>
    {{#if @hasTitleStart}}
      {{#if @hasTitleEnd}}
        {{#if this.hasActions}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
            </@HeaderContent>
          {{/if}}
        {{else}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
            </@HeaderContent>
          {{/if}}
        {{/if}}
      {{else}}
        {{#if this.hasActions}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
            </@HeaderContent>
          {{/if}}
        {{else}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleStart><BeeIcon /></:titleStart>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
            </@HeaderContent>
          {{/if}}
        {{/if}}
      {{/if}}
    {{else}}
      {{#if @hasTitleEnd}}
        {{#if this.hasActions}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
            </@HeaderContent>
          {{/if}}
        {{else}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:titleEnd><InformationIcon /></:titleEnd>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
            </@HeaderContent>
          {{/if}}
        {{/if}}
      {{else}}
        {{#if this.hasActions}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:headerActions as |HeaderActions|><StoryActions
                  @HeaderActions={{HeaderActions}}
                  @count={{@actionCount}}
                  @size={{this.actionSize}}
                  @custom={{has-block}}
                  as |Item size|
                >{{yield Item size}}</StoryActions></:headerActions>
            </@HeaderContent>
          {{/if}}
        {{else}}
          {{#if @hasAILabel}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
              <:decorator as |AILabel|><TearsheetAILabel
                  @AILabel={{AILabel}}
                /></:decorator>
            </@HeaderContent>
          {{else}}
            <@HeaderContent @label={{@label}} @title={{@title}}>
              <:description><StoryDescription
                  @value={{@description}}
                  @expandable={{@expandable}}
                /></:description>
            </@HeaderContent>
          {{/if}}
        {{/if}}
      {{/if}}
    {{/if}}
  </template>
}

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The legends of the first story's form groups; the others' are all the same. */
const DETAILED_LEGENDS = [
  'Personal Information',
  'Contact Details',
  'Address Information',
  'Additional Details',
];

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

function legend(group: number, detailed?: boolean) {
  return (detailed && DETAILED_LEGENDS[group - 1]) || 'FormGroup Legend';
}

function secondLabel(group: number, detailed?: boolean) {
  return detailed && group === 1
    ? 'Additional information'
    : 'Here is an entry field:';
}

/**
 * The form most of the stories put in the main content. `@detailed` has the
 * first story's legends and labels; `@idPrefix` keeps the ids of a form in a
 * stacked tearsheet apart from the others'.
 */
export const MainForm: TOC<{
  Args: { groups?: number; detailed?: boolean; idPrefix?: string };
}> = <template>
  <h3>Main content heading</h3>
  <Form>
    {{#each (groupList @groups) as |group|}}
      <FormGroup
        @legendId="{{@idPrefix}}tearsheet-form-group-{{group}}"
        @legendText={{legend group @detailed}}
      >
        <TextInput
          @id={{concat
            @idPrefix
            (if (eq group 1) "input1" (concat "tss-ft1-" group))
          }}
          @labelText="Enter an important value here"
        />
        <TextInput
          @id={{concat @idPrefix "tss-ft2-" group}}
          @labelText={{secondLabel group @detailed}}
        />
        <NumberInput
          @id={{concat @idPrefix "number-input-" group}}
          @label="Number Input"
          @min={{0}}
          @max={{100}}
          @defaultValue={{50}}
          @step={{10}}
          @iconDescription="Add/decrement number"
        />
      </FormGroup>
    {{/each}}
  </Form>
</template>;

/**
 * What the summary shows. Its heading is Carbon's heading-03 unless
 * `@plainHeading`, as the stacked tearsheets' second and third are.
 */
export const SummaryDetails: TOC<{
  Args: { items?: number; heading?: string; plainHeading?: boolean };
}> = <template>
  <h3 class={{unless @plainHeading "cds--type-heading-03"}}>{{or
      @heading
      "Summary details"
    }}</h3>
  <div>
    {{#each (groupList (or @items 5)) as |item|}}
      <div>
        <strong>item {{item}}</strong>
        <p>item description</p>
      </div>
    {{/each}}
  </div>
</template>;

/** The row of buttons that open the side panels, shown on small screens. */
export const PanelTriggers: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="tearsheet-story__panel-triggers">{{yield}}</div>
</template>;

/** A button that opens a side panel. */
export const PanelTrigger: TOC<{
  Args: {
    label: string;
    expanded?: boolean;
    onCapture: (element: HTMLElement) => void;
    onClick: () => void;
    summary?: boolean;
  };
  Blocks: { default: [] };
}> = <template>
  <IconButton
    @kind="ghost"
    @label={{@label}}
    @size="md"
    @wrapperClasses={{if @summary "tearsheet-story__summary-trigger"}}
    aria-expanded={{if @expanded "true" "false"}}
    {{captureElement @onCapture}}
    {{on "click" @onClick}}
  >{{yield}}</IconButton>
</template>;

// app/modifiers/capture-element.ts
import { modifier } from 'ember-modifier';

/**
 * Hands the element to `onInsert` once it renders, as a React ref would, for
 * a component that measures its element or drives it itself (`.click()`,
 * `.value = ''`).
 */
export default modifier(
  (element: HTMLElement, [onInsert]: [(element: HTMLElement) => void]) => {
    onInsert(element);
  },
);
```

### With Influencer

The `influencer` block adds a side panel beside the main content. On a small screen it becomes a panel that `@influencerPanelOpen` opens. The story's `hasAILabel` control puts an `AILabel` in `HeaderContent`'s `decorator` block.

```gts
// As in an example above: DESCRIPTION, sheetState, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, MainForm, PanelTrigger, app/modifiers/capture-element.ts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ProgressIndicator,
  Tearsheet,
} from 'carbon-components-ember/components';
import RightPanelClose from 'carbon-components-ember/components/icons/right-panel-close';
import {
  MainForm,
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: true,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const sheet = sheetState(args);
const { state } = sheet;

<template>
  <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
  <Tearsheet
    @open={{state.open}}
    @onClose={{sheet.close}}
    @variant="wide"
    @preventCloseOnClickOutside={{true}}
    @selectorPrimaryFocus="#input1"
    @influencerWidth="256px"
    @summaryContentWidth="256px"
    @verticalGap="88px"
    @keepMounted={{false}}
  >
    <:header as |Header|>
      <Header
        @hideCloseButton={{false}}
        @disableHeaderCollapse={{false}}
        @closeIconDescription="Close"
        @onHeaderCollapse={{sheet.collapse}}
        as |HeaderContent|
      >
        <StoryHeaderContent
          @HeaderContent={{HeaderContent}}
          @label="Customer data"
          @title="Title of the tearsheet"
          @description={{DESCRIPTION}}
          @expandable={{true}}
          @actionCount={{3}}
          @hasAILabel={{true}}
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
        <MainContent @isFlush={{false}}>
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
</template>

// app/fixtures/tearsheet.gts
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Form,
  FormGroup,
  IconButton,
  NumberInput,
  TextInput,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';
import captureElement from '../modifiers/capture-element.ts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The legends of the first story's form groups; the others' are all the same. */
const DETAILED_LEGENDS = [
  'Personal Information',
  'Contact Details',
  'Address Information',
  'Additional Details',
];

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

function legend(group: number, detailed?: boolean) {
  return (detailed && DETAILED_LEGENDS[group - 1]) || 'FormGroup Legend';
}

function secondLabel(group: number, detailed?: boolean) {
  return detailed && group === 1
    ? 'Additional information'
    : 'Here is an entry field:';
}

/** The row of buttons that open the side panels, shown on small screens. */
export const PanelTriggers: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="tearsheet-story__panel-triggers">{{yield}}</div>
</template>;
```

### With Tabs

The header's `NavigationBar` holds a `TabList` and, in its `scroller` block, a `ScrollButton`. The body holds the matching `TabPanels`.

```gts
// As in an example above: DESCRIPTION, sheetState, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, SummaryDetails, PanelTrigger, app/modifiers/capture-element.ts.

import { trackedObject } from '@ember/reactive/collections';
import { Button, Tabs, Tearsheet } from 'carbon-components-ember/components';
import RightPanelClose from 'carbon-components-ember/components/icons/right-panel-close';
import {
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
  SummaryDetails,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const sheet = sheetState(args);
const { state } = sheet;

<template>
  <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
  <Tabs as |TabList TabPanels|>
    <Tearsheet
      @open={{state.open}}
      @onClose={{sheet.close}}
      @variant="wide"
      @influencerWidth="256px"
      @summaryContentWidth="256px"
      @verticalGap="88px"
      @keepMounted={{false}}
    >
      <:header as |Header|>
        <Header
          @hideCloseButton={{false}}
          @disableHeaderCollapse={{false}}
          @closeIconDescription="Close"
          @onHeaderCollapse={{sheet.collapse}}
          as |HeaderContent NavigationBar|
        >
          <StoryHeaderContent
            @HeaderContent={{HeaderContent}}
            @label="Customer data"
            @title="Title of the tearsheet"
            @description={{DESCRIPTION}}
            @expandable={{true}}
            @actionCount={{3}}
            @hasAILabel={{false}}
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
          <MainContent @isFlush={{false}}>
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
</template>

// app/fixtures/tearsheet.gts
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  IconButton,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';
import captureElement from '../modifiers/capture-element.ts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

/** The row of buttons that open the side panels, shown on small screens. */
export const PanelTriggers: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="tearsheet-story__panel-triggers">{{yield}}</div>
</template>;
```

### Narrow Tearsheet

`@variant="narrow"` makes a narrower tearsheet. Its influencer and summary are always side panels.

```gts
// As in an example above: DESCRIPTION, sheetState, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, MainForm, SummaryDetails, PanelTrigger, app/modifiers/capture-element.ts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ProgressIndicator,
  Tearsheet,
} from 'carbon-components-ember/components';
import RightPanelClose from 'carbon-components-ember/components/icons/right-panel-close';
import {
  MainForm,
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
  SummaryDetails,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'narrow',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const sheet = sheetState(args);
const { state } = sheet;

<template>
  <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
  <Tearsheet
    @open={{state.open}}
    @onClose={{sheet.close}}
    @variant="narrow"
    @verticalGap="5.5rem"
    @keepMounted={{false}}
  >
    <:header as |Header|>
      <Header
        @hideCloseButton={{false}}
        @disableHeaderCollapse={{false}}
        @closeIconDescription="Close"
        @onHeaderCollapse={{sheet.collapse}}
        as |HeaderContent|
      >
        <StoryHeaderContent
          @HeaderContent={{HeaderContent}}
          @label="Customer data"
          @title="Title of the tearsheet"
          @description={{DESCRIPTION}}
          @expandable={{true}}
          @actionCount={{3}}
          @hasAILabel={{false}}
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
        <MainContent @isFlush={{false}}>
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
</template>

// app/fixtures/tearsheet.gts
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Form,
  FormGroup,
  IconButton,
  NumberInput,
  TextInput,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';
import captureElement from '../modifiers/capture-element.ts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The legends of the first story's form groups; the others' are all the same. */
const DETAILED_LEGENDS = [
  'Personal Information',
  'Contact Details',
  'Address Information',
  'Additional Details',
];

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

function legend(group: number, detailed?: boolean) {
  return (detailed && DETAILED_LEGENDS[group - 1]) || 'FormGroup Legend';
}

function secondLabel(group: number, detailed?: boolean) {
  return detailed && group === 1
    ? 'Additional information'
    : 'Here is an entry field:';
}

/** The row of buttons that open the side panels, shown on small screens. */
export const PanelTriggers: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="tearsheet-story__panel-triggers">{{yield}}</div>
</template>;
```

### Stacking Tearsheet

Tearsheets inside a `StackProvider` stack as each opens another: the ones behind step back, sized by `@stackStepSize`.

```gts
// As in an example above: DESCRIPTION, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, MainForm, SummaryDetails.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  StackProvider,
  Tearsheet,
} from 'carbon-components-ember/components';
import BottomPanelOpenFilled from 'carbon-components-ember/components/icons/bottom-panel-open-filled';
import {
  MainForm,
  StoryHeaderContent,
  SummaryDetails,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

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

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const Story = stackedStory(['wide', 'wide', 'wide'])(args);

<template><Story /></template>

// app/fixtures/tearsheet.gts
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Form,
  FormGroup,
  NumberInput,
  TextInput,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The legends of the first story's form groups; the others' are all the same. */
const DETAILED_LEGENDS = [
  'Personal Information',
  'Contact Details',
  'Address Information',
  'Additional Details',
];

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

function legend(group: number, detailed?: boolean) {
  return (detailed && DETAILED_LEGENDS[group - 1]) || 'FormGroup Legend';
}

function secondLabel(group: number, detailed?: boolean) {
  return detailed && group === 1
    ? 'Additional information'
    : 'Here is an entry field:';
}
```

### Stacking With Different Sizes

```gts
// As in an example above: DESCRIPTION, stackedStory, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, MainForm, SummaryDetails.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  StackProvider,
  Tearsheet,
} from 'carbon-components-ember/components';
import BottomPanelOpenFilled from 'carbon-components-ember/components/icons/bottom-panel-open-filled';
import {
  MainForm,
  StoryHeaderContent,
  SummaryDetails,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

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

// Three tearsheets, each opened from the last. A tearsheet takes its
// variant from `variants`.
type Variants = ['wide' | 'narrow', 'wide' | 'narrow', 'wide' | 'narrow'];

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const Story = stackedStory(['wide', 'narrow', 'wide'])(args);

<template><Story /></template>

// app/fixtures/tearsheet.gts
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Form,
  FormGroup,
  NumberInput,
  TextInput,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The legends of the first story's form groups; the others' are all the same. */
const DETAILED_LEGENDS = [
  'Personal Information',
  'Contact Details',
  'Address Information',
  'Additional Details',
];

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

function legend(group: number, detailed?: boolean) {
  return (detailed && DETAILED_LEGENDS[group - 1]) || 'FormGroup Legend';
}

function secondLabel(group: number, detailed?: boolean) {
  return detailed && group === 1
    ? 'Additional information'
    : 'Here is an entry field:';
}
```

### Stacking Narrow Tearsheets

```gts
// As in an example above: DESCRIPTION, stackedStory, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, MainForm, SummaryDetails.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  StackProvider,
  Tearsheet,
} from 'carbon-components-ember/components';
import BottomPanelOpenFilled from 'carbon-components-ember/components/icons/bottom-panel-open-filled';
import {
  MainForm,
  StoryHeaderContent,
  SummaryDetails,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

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

// Three tearsheets, each opened from the last. A tearsheet takes its
// variant from `variants`.
type Variants = ['wide' | 'narrow', 'wide' | 'narrow', 'wide' | 'narrow'];

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const Story = stackedStory(['narrow', 'narrow', 'narrow'])(args);

<template><Story /></template>

// app/fixtures/tearsheet.gts
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Form,
  FormGroup,
  NumberInput,
  TextInput,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The legends of the first story's form groups; the others' are all the same. */
const DETAILED_LEGENDS = [
  'Personal Information',
  'Contact Details',
  'Address Information',
  'Additional Details',
];

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

function legend(group: number, detailed?: boolean) {
  return (detailed && DETAILED_LEGENDS[group - 1]) || 'FormGroup Legend';
}

function secondLabel(group: number, detailed?: boolean) {
  return detailed && group === 1
    ? 'Additional information'
    : 'Here is an entry field:';
}
```

### With Custom Footer Actions

```gts
// As in an example above: DESCRIPTION, sheetState, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, MainForm, SummaryDetails, PanelTrigger, app/modifiers/capture-element.ts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Button,
  ButtonSet,
  Tearsheet,
} from 'carbon-components-ember/components';
import RightPanelClose from 'carbon-components-ember/components/icons/right-panel-close';
import {
  MainForm,
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
  SummaryDetails,
} from '../fixtures/tearsheet.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const sheet = sheetState(args);
const { state } = sheet;

<template>
  <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
  <Tearsheet
    @open={{state.open}}
    @onClose={{sheet.close}}
    @variant="wide"
    @preventCloseOnClickOutside={{true}}
    @selectorPrimaryFocus="#input1"
    @influencerWidth="256px"
    @summaryContentWidth="256px"
    @verticalGap="88px"
    @keepMounted={{false}}
  >
    <:header as |Header|>
      <Header
        @hideCloseButton={{false}}
        @disableHeaderCollapse={{false}}
        @closeIconDescription="Close"
        @onHeaderCollapse={{sheet.collapse}}
        as |HeaderContent|
      >
        <StoryHeaderContent
          @HeaderContent={{HeaderContent}}
          @label="Customer data"
          @title="Title of the tearsheet"
          @description={{DESCRIPTION}}
          @expandable={{true}}
          @hasTitleStart={{true}}
          @actionCount={{3}}
          @hasAILabel={{false}}
          @collapsed={{state.collapsed}}
        />
      </Header>
    </:header>
    <:body as |Body|>
      <Body as |MainContent SummaryContent|>
        <MainContent @isFlush={{false}}>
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
            @size="2xl"
            {{on "click" sheet.close}}
          >Cancel</Button>
          <Button @kind="secondary" @size="2xl">Back</Button>
          <Button @kind="primary" @size="2xl">Submit</Button>
        </ButtonSet>
      </Footer>
    </:footer>
  </Tearsheet>
</template>

// app/fixtures/tearsheet.gts
import { concat } from '@ember/helper';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Form,
  FormGroup,
  IconButton,
  NumberInput,
  TextInput,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';
import captureElement from '../modifiers/capture-element.ts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The legends of the first story's form groups; the others' are all the same. */
const DETAILED_LEGENDS = [
  'Personal Information',
  'Contact Details',
  'Address Information',
  'Additional Details',
];

function groupList(count = 4) {
  return Array.from({ length: count }, (_, index) => index + 1);
}

function legend(group: number, detailed?: boolean) {
  return (detailed && DETAILED_LEGENDS[group - 1]) || 'FormGroup Legend';
}

function secondLabel(group: number, detailed?: boolean) {
  return detailed && group === 1
    ? 'Additional information'
    : 'Here is an entry field:';
}

/** The row of buttons that open the side panels, shown on small screens. */
export const PanelTriggers: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="tearsheet-story__panel-triggers">{{yield}}</div>
</template>;
```

### With Steps

```gts
// As in an example above: DESCRIPTION, sheetState, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, PanelTrigger, app/modifiers/capture-element.ts.

import { trackedObject } from '@ember/reactive/collections';
import { Button } from 'carbon-components-ember/components';
import { StepsTearsheet } from '../fixtures/tearsheet-steps.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const sheet = sheetState(args);

<template>
  <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
  <StepsTearsheet
    @open={{sheet.state.open}}
    @onClose={{sheet.close}}
    @variant="wide"
    @hasAILabel={{false}}
    @hideCloseButton={{false}}
    @disableHeaderCollapse={{false}}
    @closeIconDescription="Close"
    @verticalGap="88px"
    @keepMounted={{false}}
  />
</template>

// app/fixtures/tearsheet-steps.gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { task, timeout } from 'ember-concurrency';
import {
  CodeSnippet,
  ProgressIndicator,
  Tearsheet,
  TextInput,
} from 'carbon-components-ember/components';
import RightPanelClose from 'carbon-components-ember/components/icons/right-panel-close';
import {
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
} from './tearsheet.gts';

import type { TOC } from '@ember/component/template-only';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';

const STEPS = 3;

const FORM = {
  email: '',
  city: '',
  state: '',
};

type Field = keyof typeof FORM;

// The three steps, the later ones disabled until reached.
const StepsProgress: TOC<{
  Args: { step: number; vertical?: boolean };
}> = <template>
  <ProgressIndicator
    @vertical={{@vertical}}
    @currentIndex={{subtract @step 1}}
    as |ProgressStep|
  >
    <ProgressStep
      @label="Step 1 - Personal Information"
      @secondaryLabel="Enter your email"
    />
    <ProgressStep
      @label="Step 2 - Location Details"
      @secondaryLabel="Enter city and state"
      @disabled={{lessThan @step 2}}
    />
    <ProgressStep
      @label="Step 3 - Review and Submit"
      @secondaryLabel="Review your information"
      @disabled={{lessThan @step 3}}
    />
  </ProgressIndicator>
</template>;

function subtract(a: number, b: number) {
  return a - b;
}

function lessThan(a: number, b: number) {
  return a < b;
}

export class StepsTearsheet extends Component<{
  Args: {
    open: boolean;
    onClose: (event: Event) => void;
    progressIndicator?: 'vertical' | 'horizontal';
    variant?: TearsheetSignature['Args']['variant'];
    hasAILabel?: boolean;
    hideCloseButton?: boolean;
    disableHeaderCollapse?: boolean;
    closeIconDescription?: string;
    verticalGap?: string;
    keepMounted?: boolean;
  };
}> {
  @tracked step = 1;
  @tracked form = FORM;
  @tracked influencerPanelOpen = false;
  @tracked influencerTrigger?: HTMLElement;
  @tracked submitted = false;

  get vertical() {
    return this.args.progressIndicator !== 'horizontal';
  }

  get isLast() {
    return this.step === STEPS;
  }

  get nextLabel() {
    return this.isLast ? 'Submit' : 'Next';
  }

  get formJson() {
    return JSON.stringify(this.form, null, 2);
  }

  get invalidEmail() {
    return !!this.form.email && !this.form.email.includes('@');
  }

  get emailSuggestion() {
    return this.invalidEmail && this.form.email.includes('gmail')
      ? `Did you mean ${this.form.email}@gmail.com?`
      : '';
  }

  get invalidCity() {
    return !!this.form.city && this.form.city.length < 2;
  }

  get invalidState() {
    return !!this.form.state && this.form.state.length < 2;
  }

  get actions() {
    return [
      { kind: 'ghost' as const, label: 'Cancel', onClick: this.cancel },
      {
        kind: 'secondary' as const,
        label: 'Back',
        disabled: this.step === 1,
        onClick: this.back,
      },
      { kind: 'primary' as const, label: this.nextLabel, onClick: this.next },
    ];
  }

  set = (field: Field, event: Event) => {
    this.form = {
      ...this.form,
      [field]: (event.target as HTMLInputElement).value,
    };
  };

  back = () => {
    this.step -= 1;
  };

  submit = task({ restartable: true }, async (event: Event) => {
    this.submitted = true;
    await timeout(1000);
    this.finish(event);
  });

  next = (event: MouseEvent) => {
    if (this.isLast) {
      void this.submit.perform(event);
    } else {
      this.step += 1;
    }
  };

  // A submission still under way stops, so it can't close the tearsheet
  // once it's opened again.
  close = (event: Event) => {
    void this.submit.cancelAll();
    this.finish(event);
  };

  finish(event: Event) {
    this.step = 1;
    this.submitted = false;
    this.args.onClose(event);
  }

  cancel = (event: MouseEvent) => {
    this.close(event);
  };

  openInfluencer = () => {
    this.influencerPanelOpen = true;
  };

  closeInfluencer = () => {
    this.influencerPanelOpen = false;
  };

  captureInfluencer = (element: HTMLElement) => {
    this.influencerTrigger = element;
  };

  <template>
    <Tearsheet
      @open={{@open}}
      @onClose={{this.close}}
      @variant={{@variant}}
      @verticalGap={{@verticalGap}}
      @keepMounted={{@keepMounted}}
    >
      <:header as |Header|>
        <Header
          @hideCloseButton={{@hideCloseButton}}
          @disableHeaderCollapse={{@disableHeaderCollapse}}
          @closeIconDescription={{@closeIconDescription}}
          as |HeaderContent|
        >
          <StoryHeaderContent
            @HeaderContent={{HeaderContent}}
            @label="Customer data"
            @title="Title of the tearsheet"
            @description="This is a description for the tearsheet, providing an opportunity to describe the flow over a couple of lines in the header of the tearsheet."
            @actionCount={{3}}
            @hasAILabel={{@hasAILabel}}
          />
          {{#unless this.vertical}}<StepsProgress
              @step={{this.step}}
            />{{/unless}}
        </Header>
      </:header>
      <:influencer as |Influencer|>
        {{#if this.vertical}}
          <Influencer
            @influencerPanelOpen={{this.influencerPanelOpen}}
            @onInfluencerPanelClose={{this.closeInfluencer}}
            @influencerPanelTriggerRef={{this.influencerTrigger}}
          >
            <StepsProgress @step={{this.step}} @vertical={{true}} />
          </Influencer>
        {{/if}}
      </:influencer>
      <:body as |Body|>
        <Body as |MainContent|>
          <MainContent>
            {{#if this.vertical}}
              <PanelTriggers>
                <PanelTrigger
                  @label="Open influencer panel"
                  @expanded={{this.influencerPanelOpen}}
                  @onCapture={{this.captureInfluencer}}
                  @onClick={{this.openInfluencer}}
                ><RightPanelClose /></PanelTrigger>
              </PanelTriggers>
            {{/if}}
            {{#if this.submitted}}
              <div
                class="cds--visually-hidden"
                role="status"
                aria-live="polite"
              >
                Form submitted successfully. Your information has been saved.
              </div>
            {{/if}}
            {{#if (eq this.step 1)}}
              <section
                class="tearsheet-story__step"
                aria-labelledby="step1-heading"
              >
                <h3 id="step1-heading" class="tearsheet-story__step-heading">
                  Step 1 - Personal Information
                </h3>
                <TextInput
                  @id="email"
                  @labelText="Email"
                  @value={{this.form.email}}
                  @invalid={{this.invalidEmail}}
                  @invalidText={{or
                    this.emailSuggestion
                    "Please enter a valid email address"
                  }}
                  aria-describedby={{if
                    this.emailSuggestion
                    "email-suggestion"
                  }}
                  autocomplete="off"
                  {{on "input" (fn this.set "email")}}
                />
                {{#if this.emailSuggestion}}
                  <div id="email-suggestion" role="status" aria-live="polite">
                    {{this.emailSuggestion}}
                  </div>
                {{/if}}
              </section>
            {{else if (eq this.step 2)}}
              <section
                class="tearsheet-story__step"
                aria-labelledby="step2-heading"
              >
                <h3 id="step2-heading" class="tearsheet-story__step-heading">
                  Step 2 - Location Details
                </h3>
                <div class="tearsheet-story__step-fields">
                  <TextInput
                    @id="city"
                    @labelText="City"
                    @value={{this.form.city}}
                    @invalid={{this.invalidCity}}
                    @invalidText="City name must be at least 2 characters"
                    {{on "input" (fn this.set "city")}}
                  />
                  <TextInput
                    @id="state"
                    @labelText="State"
                    @value={{this.form.state}}
                    @invalid={{this.invalidState}}
                    @invalidText="State name must be at least 2 characters"
                    {{on "input" (fn this.set "state")}}
                  />
                </div>
              </section>
            {{else}}
              <section
                class="tearsheet-story__step"
                aria-labelledby="step3-heading"
              >
                <h3 id="step3-heading" class="tearsheet-story__step-heading">
                  Step 3 - Review and Submit
                </h3>
                <p id="form-state-label">Review your submitted information:</p>
                <CodeSnippet
                  @type="multi"
                  @ariaLabel="Copy form state to clipboard"
                  aria-describedby="form-state-label"
                >{{this.formJson}}</CodeSnippet>
              </section>
            {{/if}}
          </MainContent>
        </Body>
      </:body>
      <:footer as |Footer|>
        <Footer @actions={{this.actions}} />
      </:footer>
    </Tearsheet>
  </template>
}

// app/fixtures/tearsheet.gts
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  IconButton,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';
import captureElement from '../modifiers/capture-element.ts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The row of buttons that open the side panels, shown on small screens. */
export const PanelTriggers: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="tearsheet-story__panel-triggers">{{yield}}</div>
</template>;
```

### With Steps And Horizontal Progress Indicator

```gts
// As in an example above: DESCRIPTION, sheetState, app/fixtures/tearsheet-steps.gts, TearsheetStoryArgs, TearsheetAIExplanation, StoryActions, StoryDescription, StoryHeaderContent, PanelTrigger, app/modifiers/capture-element.ts.

import { trackedObject } from '@ember/reactive/collections';
import { Button } from 'carbon-components-ember/components';
import { StepsTearsheet } from '../fixtures/tearsheet-steps.gts';

import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type { TearsheetStoryArgs } from '../fixtures/tearsheet.gts';

type StoryArgs = TearsheetStoryArgs &
  Pick<TearsheetSignature['Args'], 'onClose' | 'containerClassName' | 'open'>;

// Cancel closes the tearsheet.
function footerActions(close: (event: Event) => void) {
  return [
    { kind: 'ghost' as const, label: 'Cancel', onClick: close },
    { kind: 'secondary' as const, label: 'Back' },
    { kind: 'primary' as const, label: 'Submit' },
  ];
}

const args: StoryArgs = {
  ariaLabel: '',
  closeIconDescription: 'Close',
  description: DESCRIPTION,
  disableHeaderCollapse: false,
  hasAILabel: false,
  hasTitleEnd: false,
  hasTitleStart: true,
  headerActionCount: 3,
  hideCloseButton: false,
  influencerWidth: '256px',
  isFlush: false,
  keepMounted: false,
  label: 'Customer data',
  preventCloseOnClickOutside: true,
  selectorPrimaryFocus: '#input1',
  summaryContentWidth: '256px',
  title: 'Title of the tearsheet',
  variant: 'wide',
  verticalGap: '88px',
  onClose: (...values: unknown[]) => console.log('onClose', ...values),
};

const sheet = sheetState(args);

<template>
  <Button {{on "click" sheet.launch}} aria-haspopup="dialog">Open Tearsheet</Button>
  <StepsTearsheet
    @open={{sheet.state.open}}
    @onClose={{sheet.close}}
    @progressIndicator="horizontal"
    @variant="wide"
    @hasAILabel={{false}}
    @hideCloseButton={{false}}
    @disableHeaderCollapse={{false}}
    @closeIconDescription="Close"
    @verticalGap="88px"
    @keepMounted={{false}}
  />
</template>

// app/fixtures/tearsheet.gts
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  IconButton,
  TruncatedText,
} from 'carbon-components-ember/components';
import Bee from 'carbon-components-ember/components/icons/bee';
import Information from 'carbon-components-ember/components/icons/information';
import captureElement from '../modifiers/capture-element.ts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type AILabel from 'carbon-components-ember/components/ai-label';
import type { ButtonSignature } from 'carbon-components-ember/components/button';
import type { TearsheetSignature } from 'carbon-components-ember/components/tearsheet';
import type TearsheetHeaderActionItem from 'carbon-components-ember/components/tearsheet/tearsheet-header-action-item';
import type TearsheetHeaderActions from 'carbon-components-ember/components/tearsheet/tearsheet-header-actions';
import type TearsheetHeaderContent from 'carbon-components-ember/components/tearsheet/tearsheet-header-content';
import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

export const TearsheetAILabel: TOC<{
  Args: { AILabel: WithBoundArgs<typeof AILabel, 'size'> };
}> = <template>
  <@AILabel as |label|>
    <label.Content><TearsheetAIExplanation /></label.Content>
  </@AILabel>
</template>;

type HeaderContent = WithBoundArgs<
  typeof TearsheetHeaderContent,
  'tearsheet' | 'header'
>;

type HeaderActions = WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>;

export type HeaderActionItem = WithBoundArgs<
  typeof TearsheetHeaderActionItem,
  'actions'
>;

const MENU_BUTTON_PROPS = { label: 'Actions', kind: 'tertiary' } as const;

function numbers(count = 0) {
  return Array.from({ length: Number(count) }, (_, index) => index + 1);
}

/** The row of buttons that open the side panels, shown on small screens. */
export const PanelTriggers: TOC<{ Blocks: { default: [] } }> = <template>
  <div class="tearsheet-story__panel-triggers">{{yield}}</div>
</template>;
```
