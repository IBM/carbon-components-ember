import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import FormLabel from './form-label.gts';
import ActionableNotification from './notification/actionable-notification.gts';
import Toggletip from './toggletip.gts';
import Information from './icons/information.ts';

import '#storybook/styles/form-label.css';

import type { FormLabelSignature } from './form-label.gts';
import type { PopoverAlignment } from './popover.gts';

// Mirrors Carbon React's `Components/FormLabel` stories (`Default`,
// `WithToggletip`). `label` (the yielded text) and `align` (the Toggletip's
// alignment) are story-only args.
const meta = preview
  .type<{
    args: FormLabelSignature['Args'] & {
      label: string;
      align?: PopoverAlignment;
    };
  }>()
  .meta({
    title: 'Components/FormLabel',
    component: FormLabel,
    parameters: {
      docs: {
        description: {
          component:
            '`FormLabel` renders a standalone `<label>` element styled to match the rest of the Carbon form controls. It is useful when you need a label that is not already built into a form control, such as when labeling a custom or composite widget.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/form-label.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/form/usage) | [Accessibility](https://www.carbondesignsystem.com/components/form/accessibility)',
        },
      },
    },
    args: {
      label: 'Form label',
    },
    render: (args) => <template>
      <FormLabel @id={{args.id}}>{{args.label}}</FormLabel>
    </template>,
  });

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "`FormLabel` renders a standalone `<label>` with the form controls' label styles. `@id` is the `id` of the control it labels, its `for`.",
      },
    },
  },
});

export const WithToggletip = meta.story({
  args: {
    label: 'Form label with Toggletip',
    align: 'bottom',
  },
  parameters: {
    docs: {
      description: {
        story:
          'Place a `Toggletip` (or `Tooltip`) beside a `FormLabel`, not inside it.',
      },
    },
  },
  render: (args) => <template>
    <div class="form-label-story__wrapper form-label-story__row">
      <FormLabel @id={{args.id}}>{{args.label}}</FormLabel>
      <Toggletip @align={{args.align}} as |t|>
        <t.Button @label="Show information">
          <Information />
        </t.Button>
        <t.Content>
          This can be used to provide more information about a field.
        </t.Content>
      </Toggletip>
    </div>
    <ActionableNotification
      @kind="info"
      @hideCloseButton={{true}}
      @lowContrast={{true}}
      @inline={{true}}
      @title="Accessibility note"
      @actionButtonLabel="Accessibility button note on form labels"
      class="form-label-story__notification"
      aria-label="Accessibility note on form labels"
    >
      <p>
        <strong>Note:</strong>
        It is not recommended to include interactive items, such as links or
        tooltips, inside a form label for accessibility reasons. For this
        reason, we place the tooltip and toggletip as sibling components rather
        than children. You can read more about this
        <a
          href="https://developer.mozilla.org/en-US/docs/Web/HTML/Element/label#accessibility_concerns"
        >here</a>
        and
        <a
          href="https://css-tricks.com/html-inputs-and-labels-a-love-story/#aa-dont-put-interactive-elements-inside-labels"
        >here</a>.
      </p>
    </ActionableNotification>
  </template>,
});

WithToggletip.test(
  'opens the toggletip next to the label',
  async ({ canvas, userEvent }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Show information' }),
    );
    await expect(
      canvas.getByText(
        'This can be used to provide more information about a field.',
      ),
    ).toBeVisible();
  },
);

export const AssociatedWithInput = meta.story({
  args: {
    id: 'my-input',
    label: 'Name',
  },
  parameters: {
    docs: {
      description: {
        story:
          'Pass `@id` to associate the label with a form control via the `for` attribute.',
      },
    },
  },
  // FormLabel's `@id` is the `for` of its label, so it has to match the
  // input's `id`; ember/template-no-duplicate-id counts `@id` as an id.
  render: (args) => <template>
    <FormLabel @id={{args.id}}>{{args.label}}</FormLabel>
    {{! eslint-disable-next-line ember/template-no-duplicate-id }}
    <input id={{args.id}} class="cds--text-input" type="text" />
  </template>,
});

AssociatedWithInput.test(
  'names the input it is associated with',
  async ({ canvas }) => {
    await expect(canvas.getByRole('textbox', { name: 'Name' })).toBeVisible();
  },
);
