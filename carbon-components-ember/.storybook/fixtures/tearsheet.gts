import Component from '@glimmer/component';
import { concat } from '@ember/helper';
import { service } from '@ember/service';

import Button from '../../src/components/button.gts';
import Form from '../../src/components/form.gts';
import FormGroup from '../../src/components/form-group.gts';
import Bee from '../../src/components/icons/bee.ts';
import Information from '../../src/components/icons/information.ts';
import IconButton from '../../src/components/icon-button.gts';
import NumberInput from '../../src/components/number-input.gts';
import TextInput from '../../src/components/text-input.gts';
import TruncatedText from '../../src/components/truncated-text.gts';
import captureElement from '../../src/modifiers/capture-element.ts';

import './ai-label.scss';

import type AILabel from '../../src/components/ai-label.gts';

import type { TOC } from '@ember/component/template-only';
import type { WithBoundArgs } from '@glint/template';
import type { ButtonSignature } from '../../src/components/button.gts';
import type TearsheetHeaderActionItem from '../../src/components/tearsheet/tearsheet-header-action-item.gts';
import type TearsheetHeaderActions from '../../src/components/tearsheet/tearsheet-header-actions.gts';
import type TearsheetHeaderContent from '../../src/components/tearsheet/tearsheet-header-content.gts';
import type { TearsheetSignature } from '../../src/components/tearsheet.gts';
import type FeatureFlagsService from '../../src/services/feature-flags.ts';

// What Carbon React's Tearsheet stories share.

export const DESCRIPTION =
  'Buttons are used to initialize an action, either in the background or foreground of an experience. There are several kinds of buttons. Primary buttons should be used for the principle call to action on the page. Secondary buttons should be used for secondary actions on each page. Danger buttons should be used for a negative action (such as Delete) on the page';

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

export const TEARSHEET_ARGS: TearsheetStoryArgs = {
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
};

export const TEARSHEET_ARG_TYPES = {
  title: { control: 'text', description: 'Main title of the tearsheet.' },
  label: {
    control: 'text',
    description: 'Label text displayed above the title.',
  },
  description: {
    control: 'text',
    description: 'Description text displayed below the title.',
  },
  headerActionCount: {
    control: 'select',
    options: [0, 1, 3],
    description: 'Number of header actions to render (0, 1 or 3).',
  },
  hasTitleStart: {
    control: 'boolean',
    description: 'Toggle the icon shown before the title.',
  },
  hasTitleEnd: {
    control: 'boolean',
    description: 'Toggle the icon shown after the title.',
  },
  hasAILabel: {
    control: 'boolean',
    description: 'Toggle AI Label in the tearsheet header.',
  },
  variant: {
    control: 'radio',
    options: ['wide', 'narrow'],
    description: 'Tearsheet variant. Defaults to "wide".',
  },
  isFlush: {
    control: 'boolean',
    description:
      'When true, the main content area takes full width without padding.',
  },
  hideCloseButton: {
    control: 'boolean',
    description:
      'Hide the close icon ("x") in the header area of the tearsheet.',
  },
  disableHeaderCollapse: {
    control: 'boolean',
    description:
      'Default header collapse/expand while scrolling the main content can be disabled by setting this to true.',
  },
  closeIconDescription: {
    control: 'text',
    description: 'The accessibility title for the close icon (if shown).',
  },
  ariaLabel: {
    control: 'text',
    description: 'Accessible label for the tearsheet dialog.',
  },
} as const;

export const BeeIcon: TOC<object> = <template><Bee @size={{32}} /></template>;

export const InformationIcon: TOC<object> = <template>
  <Information @size={{32}} />
</template>;

// What Carbon React's `sampleAILabel` explains.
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

/** The header's actions, as Carbon React's stories have them. */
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

/**
 * Header content with the toggles of Carbon React's stories. A named block
 * can't be passed conditionally, and a block that yields nothing still
 * renders its wrapper, so each combination of title icons, actions and AI
 * label is its own invocation.
 */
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
