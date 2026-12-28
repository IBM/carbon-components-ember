import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';

import Card from '../../../src/components/ai-chat/card.gts';
import CardFooter from '../../../src/components/ai-chat/card-footer.gts';
import CardSteps from '../../../src/components/ai-chat/card-steps.gts';
import { runStep } from './backend.ts';

import type { CardStep } from '../../../src/components/ai-chat/card-steps.gts';
import type { Plan } from './backend.ts';

/** A plan, and how far it is. */
export class PlanProgress {
  plan: Plan;
  @tracked state: 'waiting' | 'running' | 'done' | 'failed' | 'declined' =
    'waiting';
  @tracked stepsDone = 0;

  constructor(plan: Plan) {
    this.plan = plan;
  }

  get isSettled() {
    return this.state !== 'waiting' && this.state !== 'running';
  }

  /** Does what it says. It goes on when the user looks at another chat. */
  async run(delay?: number) {
    this.state = 'running';

    try {
      for (const step of this.plan.steps) {
        await runStep(step, delay);
        this.stepsDone++;
      }

      this.state = 'done';
    } catch {
      this.state = 'failed';
    }
  }

  get steps(): CardStep[] {
    return this.plan.steps.map((step, index) => {
      if (index < this.stepsDone) {
        return { ...step, kind: 'succeeded', label: 'Done' };
      }

      if (index === this.stepsDone && this.state === 'running') {
        return { ...step, kind: 'in-progress', label: 'In progress' };
      }

      if (index === this.stepsDone && this.state === 'failed') {
        return { ...step, kind: 'failed', label: 'Failed' };
      }

      return { ...step, kind: 'not-started', label: 'Not started' };
    });
  }
}

export interface PlanCardSignature {
  Element: HTMLDivElement;
  Args: {
    progress: PlanProgress;
    /** Called when the user approves the plan, to run it. */
    onApprove: (progress: PlanProgress) => void;
  };
}

/** Something the assistant only does once the user approves it. */
export default class PlanCard extends Component<PlanCardSignature> {
  titleId = `${guidFor(this)}-title`;

  get status() {
    const { state, plan } = this.args.progress;

    return {
      waiting: 'Nothing changes until you approve it.',
      running: 'Working on it…',
      done: plan.result,
      failed: 'A step failed, so the ones after it did not run.',
      declined: 'Canceled. Nothing changed.',
    }[state];
  }

  get actions() {
    if (this.args.progress.state !== 'waiting') {
      return [];
    }

    return [
      {
        id: 'decline',
        label: 'Cancel',
        kind: 'secondary' as const,
        onClick: this.decline,
      },
      {
        id: 'approve',
        label: 'Approve',
        kind: 'primary' as const,
        onClick: this.approve,
      },
    ];
  }

  approve = () => {
    this.focusTitle();
    this.args.onApprove(this.args.progress);
  };

  decline = () => {
    this.focusTitle();
    this.args.progress.state = 'declined';
  };

  // The buttons go away, and one of them has the focus.
  focusTitle() {
    document.getElementById(this.titleId)?.focus({ preventScroll: true });
  }

  <template>
    <Card @isFlush={{true}} class="ai-chat-example__plan" ...attributes>
      <:header>
        <h3
          id={{this.titleId}}
          class="ai-chat-example__plan-title"
          tabindex="-1"
        >{{@progress.plan.title}}</h3>
      </:header>
      <:body>
        <CardSteps @steps={{@progress.steps}} />
        <p class="ai-chat-example__plan-status" role="status">
          {{~this.status~}}
        </p>
      </:body>
      <:footer><CardFooter @size="md" @actions={{this.actions}} /></:footer>
    </Card>
  </template>
}
