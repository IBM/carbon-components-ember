import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { task, timeout } from 'ember-concurrency';
import CodeSnippet from '../../src/components/code-snippet.gts';
import ProgressIndicator from '../../src/components/progress-indicator.gts';
import RightPanelClose from '../../src/components/icons/right-panel-close.ts';
import Tearsheet from '../../src/components/tearsheet.gts';
import TextInput from '../../src/components/text-input.gts';
import {
  PanelTrigger,
  PanelTriggers,
  StoryHeaderContent,
} from './tearsheet.gts';

import type { TOC } from '@ember/component/template-only';
import type { TearsheetSignature } from '../../src/components/tearsheet.gts';

// What Carbon React's `TearsheetWithSteps` story component does, with its
// step state kept here, where React's uses `@carbon/utilities-react`.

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
