import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Checkbox from './checkbox.gts';
import FormGroup from './form-group.gts';
import Stack from './stack.gts';
import '#storybook/styles/form-group.css';

// Mirrors Carbon React's `Components/FormGroup` stories (`Default`), plus the
// disabled and invalid examples from the docs-app page.
const meta = preview.meta({
  title: 'Components/FormGroup',
  component: FormGroup,
  parameters: {
    docs: {
      description: {
        component:
          '`FormGroup` renders a `<fieldset>` with a `<legend>`, used to group related form controls together under a shared heading.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/form-group.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/form/usage) | [Accessibility](https://www.carbondesignsystem.com/components/form/accessibility)',
      },
    },
  },
  args: {
    legendId: 'form-group-1',
    legendText: 'Contact preferences',
    disabled: false,
    invalid: false,
    message: false,
    messageText: 'Form group message',
  },
  render: (args) => <template>
    <FormGroup
      @legendId={{args.legendId}}
      @legendText={{args.legendText}}
      @disabled={{args.disabled}}
      @invalid={{args.invalid}}
      @message={{args.message}}
      @messageText={{args.messageText}}
      class="form-group-story__form-group"
    >
      <Stack @gap={{3}}>
        <Checkbox @id="form-group-email" @labelText="Email" />
        <Checkbox @id="form-group-phone" @labelText="Phone" />
        <Checkbox @id="form-group-text-message" @labelText="Text message" />
      </Stack>
    </FormGroup>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`FormGroup` renders a `<fieldset>` with a `<legend>` from `@legendText`, to group related controls under one heading.',
      },
    },
  },
});

Default.test('labels the group with its legend', async ({ canvas }) => {
  const group = canvas.getByRole('group', { name: 'Contact preferences' });

  await expect(group).toBeEnabled();
  await expect(canvas.getAllByRole('checkbox')).toHaveLength(3);
});

export const Disabled = meta.story({
  args: {
    legendText: 'Disabled FormGroup',
    disabled: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          'Passing `@disabled={{true}}` disables the `<fieldset>`, which disables every form control nested inside of it.',
      },
    },
    a11y: {
      config: {
        // WCAG 1.4.3 exempts inactive (disabled) controls from contrast
        // minimums.
        rules: [{ id: 'color-contrast', enabled: false }],
      },
    },
  },
});

Disabled.test('disables every nested control', async ({ canvas }) => {
  for (const checkbox of canvas.getAllByRole('checkbox')) {
    await expect(checkbox).toBeDisabled();
  }
});

export const Invalid = meta.story({
  args: {
    legendText: 'Invalid FormGroup',
    invalid: true,
    message: true,
    messageText: 'A valid value is required',
  },
  parameters: {
    docs: {
      description: {
        story:
          'Passing `@invalid={{true}}` marks the `<fieldset>` as invalid via `data-invalid`. `@message={{true}}` renders `@messageText` below the group’s contents, commonly used to surface a validation message.',
      },
    },
  },
});

Invalid.test('shows the message', async ({ canvas }) => {
  await expect(canvas.getByText('A valid value is required')).toBeVisible();
});
