import { expect } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import Link from '../link.gts';
import Toggletip from '../toggletip.gts';
import ToggletipActions from './toggletip-actions.gts';
import ToggletipLabel from './toggletip-label.gts';
import Information from '../icons/information.ts';
import { NewPopoverAlignments } from '../popover.gts';

import type { ToggletipSignature } from '../toggletip.gts';

type StoryArgs = ToggletipSignature['Args'] & {
  bodyText: string;
  buttonLabel: string;
  buttonText: string;
  labelText: string;
  linkText: string;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Toggletip/Feature Flag',
  component: Toggletip,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a toggletip, so an ancestor doesn't clip it. The flag changes nothing with `@autoAlign` or the `enable-v12-autoalign` flag, which position it that way already and also move it to stay in the viewport. This page turns every flag on, as Carbon React's does.",
      },
    },
    controls: {
      include: [
        'align',
        'bodyText',
        'buttonLabel',
        'buttonText',
        'defaultOpen',
        'labelText',
        'linkText',
      ],
    },
  },
  args: {
    align: 'bottom',
    bodyText:
      'Scroll the container up, down, left or right to observe how the Toggletip will automatically change its position in attempt to stay within the viewport. This works on initial render in addition to on scroll.',
    buttonLabel: 'Show information',
    buttonText: 'Button',
    defaultOpen: true,
    labelText: 'Toggletip label',
    linkText: 'Link action',
  },
  argTypes: {
    align: { control: 'select', options: NewPopoverAlignments },
    bodyText: { control: 'text', table: { category: 'ToggletipContent' } },
    buttonLabel: { control: 'text', table: { category: 'ToggletipButton' } },
    buttonText: { control: 'text', table: { category: 'ToggletipActions' } },
    defaultOpen: { control: 'boolean' },
    labelText: { control: 'text', table: { category: 'ToggletipLabel' } },
    linkText: { control: 'text', table: { category: 'ToggletipActions' } },
  },
});

export const FloatingStyles = meta.story({
  render: (args: StoryArgs) => <template>
    <div>
      <ToggletipLabel>{{args.labelText}}</ToggletipLabel>
      <Toggletip @align={{args.align}} @defaultOpen={{args.defaultOpen}} as |t|>
        <t.Button @label={{args.buttonLabel}}>
          <Information />
        </t.Button>
        <t.Content>
          <p>{{args.bodyText}}</p>
          <ToggletipActions>
            <Link @href="#">{{args.linkText}}</Link>
            <Button @size="sm">{{args.buttonText}}</Button>
          </ToggletipActions>
        </t.Content>
      </Toggletip>
    </div>
  </template>,
});

FloatingStyles.test(
  'gets the flags from FeatureFlags',
  async ({ canvasElement }) => {
    await expect(canvasElement.querySelector('.cds--toggletip')).toHaveClass(
      'cds--popover--auto-align',
    );
  },
);
