import style from 'ember-style-modifier';
import { expect, fn as spy } from 'storybook/test';

import { skipLabelInName } from '#storybook/a11y.ts';
import preview from '#storybook/preview.ts';
import { pressesRealKeys } from '#storybook/real-keys.ts';
import Button from './button.gts';
import ButtonSkeleton from './button-skeleton.gts';
import Add from './icons/add.ts';
import Notification from './icons/notification.ts';
import guide from './button.guide.md?raw';
import '#storybook/styles/button.css';

import type { ButtonSignature } from './button.gts';

const radiusTokenScale: [string, string][] = [
  ['00', '0'],
  ['02', '0.125rem'],
  ['04', '0.25rem'],
  ['08', '0.5rem'],
  ['16', '1rem'],
  ['24', '1.5rem'],
  ['max', '999999px'],
];

const radiusTokens = radiusTokenScale.map(([name, value]) => ({ name, value }));

const radiusTokenOptions = ['unset', ...radiusTokenScale.map(([name]) => name)];

const radiusTokenMapping: Record<string, string | undefined> = {
  unset: undefined,
  ...Object.fromEntries(radiusTokenScale),
};

interface RadiusValues {
  radius?: string;
  radiusSs?: string;
  radiusSe?: string;
  radiusEs?: string;
  radiusEe?: string;
}

// The `--cds-button-radius*` custom properties a set of values stands for.
const radiusStyle = ({
  radius,
  radiusSs,
  radiusSe,
  radiusEs,
  radiusEe,
}: RadiusValues) => {
  const properties: Record<string, string> = {};

  if (radius != null) {
    properties['--cds-button-radius'] = radius;
  }

  if (radiusSs != null) {
    properties['--cds-button-radius-ss'] = radiusSs;
  }

  if (radiusSe != null) {
    properties['--cds-button-radius-se'] = radiusSe;
  }

  if (radiusEs != null) {
    properties['--cds-button-radius-es'] = radiusEs;
  }

  if (radiusEe != null) {
    properties['--cds-button-radius-ee'] = radiusEe;
  }

  return properties;
};

const radiusArgType = (name: string, description: string) => ({
  name,
  description,
  options: radiusTokenOptions,
  mapping: radiusTokenMapping,
  control: { type: 'select' as const },
  table: { category: 'Radius' },
});

type StoryArgs = ButtonSignature['Args'] &
  RadiusValues & {
    /** Story-only: the button's label. */
    label?: string;
    /** Story-only: called on click, through `{{on "click"}}`. */
    onClick: () => void;
  };

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/Button',
  component: Button,
  parameters: {
    guide,
    docs: {
      description: {
        component:
          'Buttons are used to initialize an action. Pick the emphasis with `@kind` and the size with `@size`. Handle clicks with `{{on "click"}}`, and make a submit button with `type="submit"`, as on a native `<button>`. With `@href` it renders a link styled as a button, and with `@route` (plus `@models` and `@query`) Ember\'s `LinkTo` to one of the app\'s routes.\n\nWith `@hasIconOnly`, it shows only its icon, in a tooltip naming it with `@iconDescription`. For a loading state, show an `InlineLoading` in its place while the work runs, as InlineLoading\'s UX example does.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/button.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/button/usage) | [Accessibility](https://www.carbondesignsystem.com/components/button/accessibility)',
      },
    },
  },
  argTypes: {
    kind: {
      control: 'select',
      options: [
        'primary',
        'secondary',
        'tertiary',
        'ghost',
        'danger',
        'danger--primary',
        'danger--tertiary',
        'danger--ghost',
      ],
    },
    size: {
      control: 'inline-radio',
      options: ['xs', 'sm', 'md', 'lg', 'xl', '2xl'],
    },
  },
  args: {
    label: 'Button',
    onClick: spy(),
  },
  render: (args) => <template>
    <Button
      @kind={{args.kind}}
      @size={{args.size}}
      @disabled={{args.disabled}}
      @isExpressive={{args.isExpressive}}
      @dangerDescription={{args.dangerDescription}}
      {{on "click" args.onClick}}
    >
      {{args.label}}
    </Button>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`Button` triggers an action. `@kind` sets its emphasis, `primary` here, and `@size` its size. Handle the click with `{{on "click"}}`.',
      },
    },
  },
  args: {
    kind: 'primary',
  },
});

Default.test('calls onClick', async ({ canvas, userEvent, args }) => {
  await userEvent.click(canvas.getByRole('button', { name: 'Button' }));
  await expect(args.onClick).toHaveBeenCalledOnce();
});

Default.test(
  'Enter and Space press it',
  async ({ canvas, userEvent, args }) => {
    if (!pressesRealKeys()) {
      return;
    }

    await userEvent.tab();
    await expect(canvas.getByRole('button', { name: 'Button' })).toHaveFocus();
    await userEvent.keyboard('{Enter}');
    await expect(args.onClick).toHaveBeenCalledOnce();
    await userEvent.keyboard(' ');
    await expect(args.onClick).toHaveBeenCalledTimes(2);
  },
);

export const Secondary = meta.story({
  args: {
    kind: 'secondary',
  },
});

export const Tertiary = meta.story({
  args: {
    kind: 'tertiary',
  },
});

export const Danger = meta.story({
  args: {
    kind: 'danger',
    label: 'Delete',
    dangerDescription: 'Deletes the project',
  },
  parameters: {
    docs: {
      description: {
        story:
          '`@dangerDescription` tells assistive technology what the button does. A danger button runs its click handler right away; ask for confirmation there if the action needs it.',
      },
    },
  },
});

Danger.test('describes what it does', async ({ canvas, userEvent, args }) => {
  // Its name includes the visually hidden description, as in Carbon React.
  const button = canvas.getByRole('button', { name: /Delete$/ });

  await expect(button).toHaveAccessibleDescription('Deletes the project');
  await userEvent.click(button);
  await expect(args.onClick).toHaveBeenCalledOnce();
});

export const DangerTertiary = meta.story({
  args: {
    kind: 'danger--tertiary',
    label: 'Tertiary danger button',
  },
});

export const DangerGhost = meta.story({
  args: {
    kind: 'danger--ghost',
    label: 'Ghost danger button',
  },
});

export const Ghost = meta.story({
  args: {
    kind: 'ghost',
  },
});

export const IconButton = meta.story({
  args: {
    kind: 'primary',
    iconDescription: 'Icon Description',
  },
  parameters: {
    docs: {
      description: {
        story:
          'With `@hasIconOnly`, the button shows only `@renderIcon`, in a tooltip that names it with `@iconDescription`. `@tooltipPosition` and `@tooltipAlignment` place the tooltip.',
      },
    },
  },
  render: (args) => <template>
    <Button
      @kind={{args.kind}}
      @size={{args.size}}
      @disabled={{args.disabled}}
      @hasIconOnly={{true}}
      @renderIcon={{Add}}
      @iconDescription={{args.iconDescription}}
      @tooltipPosition={{args.tooltipPosition}}
      @tooltipAlignment={{args.tooltipAlignment}}
      @autoAlign={{args.autoAlign}}
      @isExpressive={{args.isExpressive}}
      @tooltipDropShadow={{args.tooltipDropShadow}}
      {{on "click" args.onClick}}
    />
  </template>,
});

IconButton.test(
  'is named by its iconDescription',
  async ({ canvas, userEvent, args }) => {
    await userEvent.click(
      canvas.getByRole('button', { name: 'Icon Description' }),
    );
    await expect(args.onClick).toHaveBeenCalledOnce();
  },
);

export const IconButtonWithBadge = meta.story({
  args: {
    iconDescription: 'Notification',
    badgeCount: 4,
    kind: 'ghost',
    size: 'lg',
  },
  parameters: {
    // As Carbon React's: the badge's count shows in the button its label names.
    a11y: skipLabelInName,
    docs: {
      description: {
        story:
          '**Experimental:** `@badgeCount` shows a badge on an icon-only ghost button of size `lg`: a dot for `0`, the count above it.',
      },
    },
  },
  render: (args) => <template>
    <Button
      @kind={{args.kind}}
      @size={{args.size}}
      @hasIconOnly={{true}}
      @renderIcon={{Notification}}
      @iconDescription={{args.iconDescription}}
      @badgeCount={{args.badgeCount}}
      @autoAlign={{args.autoAlign}}
      @disabled={{args.disabled}}
      @isExpressive={{args.isExpressive}}
      @isSelected={{args.isSelected}}
      @tooltipAlignment={{args.tooltipAlignment}}
      @tooltipDropShadow={{args.tooltipDropShadow}}
      @tooltipPosition={{args.tooltipPosition}}
      {{on "click" args.onClick}}
    />
  </template>,
});

export const WithIcon = meta.story({
  parameters: {
    docs: {
      description: {
        story: '`@renderIcon` shows an icon after the label.',
      },
    },
  },
  render: (args) => <template>
    <Button
      @kind={{args.kind}}
      @size={{args.size}}
      @renderIcon={{Add}}
      {{on "click" args.onClick}}
    >
      {{args.label}}
    </Button>
  </template>,
});

export const Link = meta.story({
  args: {
    href: 'https://carbondesignsystem.com/components/button/usage/',
    label: 'Button usage',
  },
  parameters: {
    docs: {
      description: {
        story:
          'With `@href`, the button is a link. With `@disabled` as well, it renders a disabled `<button>` instead.',
      },
    },
  },
  render: (args) => <template>
    <Button
      @kind={{args.kind}}
      @size={{args.size}}
      @href={{args.href}}
      @disabled={{args.disabled}}
    >
      {{args.label}}
    </Button>
  </template>,
});

export const Sizes = meta.story({
  render: (args) => <template>
    <div class="button-story__stack">
      <Button @size="xs" {{on "click" args.onClick}}>Extra small</Button>
      <Button @size="sm" {{on "click" args.onClick}}>Small</Button>
      <Button @size="md" {{on "click" args.onClick}}>Medium</Button>
      <Button @size="lg" {{on "click" args.onClick}}>Large</Button>
      <Button @size="xl" {{on "click" args.onClick}}>Extra large</Button>
      <Button @size="2xl" {{on "click" args.onClick}}>2XL</Button>
    </div>
  </template>,
});

export const Disabled = Default.extend({
  args: {
    disabled: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          "`@disabled` turns the button off, so it can't be focused or pressed.",
      },
    },
  },
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`ButtonSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template><ButtonSkeleton /></template>,
});

// Hidden, for screenshots, as in Carbon React.
export const Radius = meta.story({
  tags: ['!dev', '!autodocs'],
  args: {
    radius: 'max',
    radiusSs: 'unset',
    radiusSe: 'unset',
    radiusEs: 'unset',
    radiusEe: 'unset',
  },
  argTypes: {
    radius: radiusArgType(
      '--cds-button-radius',
      'Sets every corner. Per-corner properties win when set.',
    ),
    radiusSs: radiusArgType('--cds-button-radius-ss', 'Start-start corner'),
    radiusSe: radiusArgType('--cds-button-radius-se', 'Start-end corner'),
    radiusEs: radiusArgType('--cds-button-radius-es', 'End-start corner'),
    radiusEe: radiusArgType('--cds-button-radius-ee', 'End-end corner'),
  },
  parameters: {
    controls: {
      include: [
        'disabled',
        'iconDescription',
        'isExpressive',
        'kind',
        'size',
        // Storybook matches these against the controls' names.
        '--cds-button-radius',
        '--cds-button-radius-ss',
        '--cds-button-radius-se',
        '--cds-button-radius-es',
        '--cds-button-radius-ee',
      ],
    },
  },
  render: (args) => <template>
    <div class="button-story__radius-stack">
      <div class="button-story__radius-group">
        <span class="button-story__radius-label">Custom</span>
        <div class="button-story__radius-row" {{style (radiusStyle args)}}>
          <Button
            @kind={{args.kind}}
            @size={{args.size}}
            @disabled={{args.disabled}}
            @isExpressive={{args.isExpressive}}
            @renderIcon={{args.renderIcon}}
            {{on "click" args.onClick}}
          >
            Button
          </Button>
          <Button
            @kind={{args.kind}}
            @size={{args.size}}
            @disabled={{args.disabled}}
            @isExpressive={{args.isExpressive}}
            @hasIconOnly={{true}}
            @renderIcon={{if args.renderIcon args.renderIcon Add}}
            @iconDescription={{if
              args.iconDescription
              args.iconDescription
              "Add"
            }}
            {{on "click" args.onClick}}
          />
        </div>
      </div>
      <div class="button-story__radius-group">
        <span class="button-story__radius-label">All corners · text</span>
        <div class="button-story__radius-row">
          {{#each radiusTokens as |token|}}
            <div {{style (radiusStyle (hash radius=token.value))}}>
              <Button
                @kind={{args.kind}}
                @size={{args.size}}
                @disabled={{args.disabled}}
                @isExpressive={{args.isExpressive}}
                @renderIcon={{args.renderIcon}}
                {{on "click" args.onClick}}
              >
                {{token.name}}
              </Button>
            </div>
          {{/each}}
        </div>
      </div>
      <div class="button-story__radius-group">
        <span class="button-story__radius-label">All corners · icon-only</span>
        <div class="button-story__radius-row">
          {{#each radiusTokens as |token|}}
            <div {{style (radiusStyle (hash radius=token.value))}}>
              <Button
                @kind={{args.kind}}
                @size={{args.size}}
                @disabled={{args.disabled}}
                @isExpressive={{args.isExpressive}}
                @hasIconOnly={{true}}
                @renderIcon={{if args.renderIcon args.renderIcon Add}}
                @iconDescription={{token.name}}
                {{on "click" args.onClick}}
              />
            </div>
          {{/each}}
        </div>
      </div>
      <div class="button-story__radius-group">
        <span class="button-story__radius-label">Joined split (Combo Button)</span>
        <div class="button-story__radius-joined">
          <div
            {{style
              (radiusStyle (hash radius="999999px" radiusSe="0" radiusEe="0"))
            }}
          >
            <Button
              @kind={{args.kind}}
              @size={{args.size}}
              @disabled={{args.disabled}}
              @isExpressive={{args.isExpressive}}
              {{on "click" args.onClick}}
            >Primary action</Button>
          </div>
          <div
            {{style
              (radiusStyle (hash radius="999999px" radiusSs="0" radiusEs="0"))
            }}
          >
            <Button
              @kind={{args.kind}}
              @size={{args.size}}
              @disabled={{args.disabled}}
              @isExpressive={{args.isExpressive}}
              @hasIconOnly={{true}}
              @renderIcon={{if args.renderIcon args.renderIcon Add}}
              @iconDescription="More"
              {{on "click" args.onClick}}
            />
          </div>
        </div>
      </div>
      <div class="button-story__radius-group">
        <span class="button-story__radius-label">Last action end-end (AI Label
          footer)</span>
        <div
          class="button-story__radius-joined"
          {{style (radiusStyle (hash radius="0"))}}
        >
          <Button
            @kind="ghost"
            @size={{args.size}}
            @disabled={{args.disabled}}
            @isExpressive={{args.isExpressive}}
            {{on "click" args.onClick}}
          >Cancel</Button>
          <div {{style (radiusStyle (hash radiusEe="calc(0.5rem - 1px)"))}}>
            <Button
              @kind={{args.kind}}
              @size={{args.size}}
              @disabled={{args.disabled}}
              @isExpressive={{args.isExpressive}}
              {{on "click" args.onClick}}
            >Confirm</Button>
          </div>
        </div>
      </div>
      <div class="button-story__radius-group">
        <span class="button-story__radius-label">Nested override</span>
        <div
          class="button-story__radius-row"
          {{style (radiusStyle (hash radius="0"))}}
        >
          <Button
            @kind={{args.kind}}
            @size={{args.size}}
            @disabled={{args.disabled}}
            @isExpressive={{args.isExpressive}}
            {{on "click" args.onClick}}
          >Page</Button>
          <div {{style (radiusStyle (hash radius="999999px"))}}>
            <Button
              @kind={{args.kind}}
              @size={{args.size}}
              @disabled={{args.disabled}}
              @isExpressive={{args.isExpressive}}
              {{on "click" args.onClick}}
            >Hero</Button>
          </div>
        </div>
      </div>
    </div>
  </template>,
});
