import { trackedObject } from '@ember/reactive/collections';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import ArrowRight from '../icons/arrow-right.ts';
import Download from '../icons/download.ts';
import Edit from '../icons/edit.ts';
import Launch from '../icons/launch.ts';
import Maximize from '../icons/maximize.ts';
import TrashCan from '../icons/trash-can.ts';
import View from '../icons/view.ts';
import Card from './card.gts';
import CardFooter from './card-footer.gts';

import style from 'ember-style-modifier';
import '#storybook/styles/ai-chat/card-footer.css';

import type { CardFooterSignature, CardFooterAction } from './card-footer.gts';

// Upstream has no stories file of its own for `cds-aichat-card-footer`: it's
// the `CardFooter` story in `Components/Card` (card/__stories__/
// card.stories.js), which the Card page mirrors. This is the component's own
// page, with every preset and the states upstream's story doesn't show.

// Upstream's stories give every action the same payload.
const payload = { test: 'value' };

// upstream card/__stories__/story-data.js `cardFooterPresets` and
// `previewCardFooterPresets`.
const PRESETS: Record<string, CardFooterAction[] | undefined> = {
  'primary danger buttons': [
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
    { id: 'danger', label: 'Danger', kind: 'danger', payload },
  ],
  'ghost button with icon': [
    {
      id: 'docs',
      label: 'View carbon docs',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
  ],
  'secondary button': [
    {
      id: 'secondary',
      label: 'Secondary',
      kind: 'secondary',
      icon: Launch,
      payload,
    },
  ],
  '3 ghost buttons vertical': [
    {
      id: 'docs1',
      label: 'View Carbon Docs 1',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
    {
      id: 'docs2',
      label: 'View Carbon Docs 2',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
    {
      id: 'docs3',
      label: 'View Carbon Docs 3',
      kind: 'ghost',
      icon: Launch,
      payload,
    },
  ],
  'primary button': [
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
  ],
  'primary button with icon': [
    {
      id: 'primary-icon',
      label: 'Primary',
      kind: 'primary',
      icon: ArrowRight,
      payload,
    },
  ],
  'danger button': [{ id: 'danger', label: 'Danger', kind: 'danger', payload }],
  'ghost button': [{ id: 'ghost', label: 'Ghost', kind: 'ghost', payload }],
  'secondary primary buttons': [
    { id: 'secondary', label: 'Secondary', kind: 'secondary', payload },
    { id: 'primary', label: 'Primary', kind: 'primary', payload },
  ],
  '2 ghost icon buttons': [
    {
      id: 'ghost 1',
      label: '',
      kind: 'ghost',
      tooltipText: 'Download',
      icon: Download,
      payload,
    },
    {
      id: 'ghost 2',
      label: '',
      kind: 'ghost',
      tooltipText: 'Maximize',
      icon: Maximize,
      payload,
    },
  ],
  '1 ghost button with icon': [
    {
      id: 'docs',
      label: 'View details',
      kind: 'ghost',
      icon: Maximize,
      payload,
    },
  ],
  '1 ghost button with disabled state': [
    {
      id: 'docs',
      label: 'View details',
      kind: 'ghost',
      icon: Maximize,
      disabled: true,
      payload,
    },
  ],
  '1 ghost button with viewing state': [
    {
      id: 'docs',
      label: 'Viewing',
      kind: 'ghost',
      icon: View,
      isViewing: true,
      payload,
    },
  ],
  none: undefined,
};

const MAX_WIDTHS = {
  unset: 'none',
  sm: '291px',
  md: '438px',
  lg: '535px',
} as const;

type StoryArgs = CardFooterSignature['Args'] & {
  /** Story-only: preset `@actions`. */
  footerActions?: string;
  /** Story-only: max width of the story wrapper. */
  maxWidth?: keyof typeof MAX_WIDTHS;
  /** Story-only: sets `--cds-aichat-border-radius: 8px` on the footer. */
  borderRadius?: boolean;
};

const wrapperStyle = (maxWidth: StoryArgs['maxWidth']) => ({
  maxWidth: MAX_WIDTHS[maxWidth ?? 'unset'],
});
const presetFor = (name: string | undefined) =>
  name ? PRESETS[name] : undefined;

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'AI Chat/Card/Card Footer',
  component: CardFooter,
  parameters: {
    docs: {
      description: {
        component: `\`CardFooter\` renders a row of action buttons for a
\`Card\`'s \`<:footer>\` block, driven entirely by an \`@actions\` array
rather than yielded content. When every action's \`label\` is empty, it
switches to a row of icon-only ghost buttons instead of labeled buttons —
matching upstream's own derivation. Each action's \`kind\` maps onto this
addon's \`Button\` component (\`'primary'\`, \`'secondary'\`, \`'tertiary'\`,
\`'ghost'\`, or \`'danger'\`); \`@onAction\` is called with the clicked action
whenever a button is pressed.`,
      },
    },
  },
  argTypes: {
    footerActions: { control: 'select', options: Object.keys(PRESETS) },
    size: { control: 'radio', options: ['md', 'lg'] },
    maxWidth: { control: 'radio', options: Object.keys(MAX_WIDTHS) },
  },
  args: {
    footerActions: 'primary danger buttons',
    size: 'lg',
    maxWidth: 'sm',
    borderRadius: false,
    onAction: fn(),
  },
  // Annotated: otherwise `args` has only the component's own.
  render: (args: StoryArgs) => <template>
    <div {{style (wrapperStyle args.maxWidth)}}>
      <CardFooter
        class={{if args.borderRadius "ai-chat-card-footer-story__rounded"}}
        @size={{args.size}}
        @actions={{presetFor args.footerActions}}
        @onAction={{args.onAction}}
      />
    </div>
  </template>,
});

// The export can't be `CardFooter`, the component's name; `name` keeps the
// story's.
export const CardFooterStory = meta.story({ name: 'Card Footer' });

CardFooterStory.test(
  'calls @onAction with the clicked action',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Primary' }));
    await expect(args.onAction).toHaveBeenCalledWith(
      expect.objectContaining({ id: 'primary', payload: { test: 'value' } }),
    );
  },
);

CardFooterStory.test(
  'a danger action is styled as danger and calls @onAction directly',
  async ({ canvas, userEvent, args }) => {
    const danger = canvas.getByRole('button', { name: 'Danger' });

    await expect(danger).toHaveClass('cds--btn--danger');
    await userEvent.click(danger);
    await expect(args.onAction).toHaveBeenCalledWith(
      expect.objectContaining({ id: 'danger', kind: 'danger' }),
    );
  },
);

export const IconButtons = meta.story({
  args: { footerActions: '2 ghost icon buttons' },
});

export const DisabledAction = meta.story({
  args: { footerActions: '1 ghost button with disabled state' },
  parameters: {
    a11y: {
      config: {
        // WCAG 1.4.3 exempts inactive (disabled) controls from contrast
        // minimums.
        rules: [{ id: 'color-contrast', enabled: false }],
      },
    },
  },
});

export const ViewingAction = DisabledAction.extend({
  args: { footerActions: '1 ghost button with viewing state' },
});

export const InACard = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'Labeled actions and icon-only actions (no `label`; each icon button is wrapped in a `Tooltip` using `tooltipText`) inside a `Card`, reporting the last action.',
      },
    },
  },
  render: (args) => {
    const state = trackedObject({ last: '(none yet)' });

    const handleAction = (action: CardFooterAction) => {
      state.last = action.label || action.id;
      args.onAction?.(action);
    };

    const labeledActions: CardFooterAction[] = [
      { id: 'accept', label: 'Accept', kind: 'primary' },
      { id: 'reject', label: 'Reject', kind: 'secondary' },
    ];
    const iconActions: CardFooterAction[] = [
      { id: 'edit', label: '', icon: Edit, tooltipText: 'Edit' },
      {
        id: 'delete',
        label: '',
        icon: TrashCan,
        tooltipText: 'Delete',
        kind: 'danger',
      },
    ];

    return <template>
      <div class="ai-chat-card-footer-story__row">
        <Card @isFlush={{true}} class="ai-chat-card-footer-story__card">
          <:body>
            <div class="ai-chat-card-footer-story__body">
              <h5>Confirm action</h5>
              Do you want to proceed?
            </div>
          </:body>
          <:footer>
            <CardFooter
              @actions={{labeledActions}}
              @onAction={{handleAction}}
            />
          </:footer>
        </Card>
        <Card @isFlush={{true}} class="ai-chat-card-footer-story__card">
          <:body>
            <div class="ai-chat-card-footer-story__body">
              <h5>Icon actions</h5>
              Actions with no label render as icon-only buttons.
            </div>
          </:body>
          <:footer>
            <CardFooter @actions={{iconActions}} @onAction={{handleAction}} />
          </:footer>
        </Card>
      </div>
      <p>last action: <output>{{state.last}}</output></p>
    </template>;
  },
});

InACard.test(
  'reports labeled and icon-only actions',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(canvas.getByRole('button', { name: 'Accept' }));
    await expect(canvas.getByRole('status')).toHaveTextContent('Accept');
    await expect(args.onAction).toHaveBeenLastCalledWith(
      expect.objectContaining({ id: 'accept' }),
    );

    // The icon-only buttons have no accessible name (see the a11y todo):
    // Accept, Reject, then Edit, Delete.
    await userEvent.click(canvas.getAllByRole('button')[2]!);
    await expect(canvas.getByRole('status')).toHaveTextContent('edit');
    await expect(args.onAction).toHaveBeenLastCalledWith(
      expect.objectContaining({ id: 'edit' }),
    );
  },
);
