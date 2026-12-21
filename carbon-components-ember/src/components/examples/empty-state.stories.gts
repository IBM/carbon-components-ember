import { expect, fn as spy, waitFor } from 'storybook/test';

import EmptyStateInUI from '#storybook/examples/empty-state/empty-state-in-ui.gts';
import EmptyStateVariants from '#storybook/examples/empty-state/empty-state-variants.gts';
import EmptyStateWithIsometricIllustration from '#storybook/examples/empty-state/empty-state-with-isometric-illustration.gts';
import EmptyStateWithPictogramIllustration from '#storybook/examples/empty-state/empty-state-with-pictogram-illustration.gts';
import EmptyState from '#storybook/examples/empty-state/empty-state.gts';
import IllustrationEmptyState from '#storybook/examples/empty-state/illustration-empty-state.gts';
import preview from '#storybook/preview.ts';

import type { ActionType } from '#storybook/examples/empty-state/actions.ts';
import type { IsometricKey } from '#storybook/examples/empty-state/assets.ts';
import type { EmptyStateSignature } from '#storybook/examples/empty-state/empty-state.gts';
import type { PictogramKey } from '#storybook/examples/empty-state/pictograms.gts';

// Carbon React's `Examples/EmptyState` page: the pattern's recipe and the
// examples that use it. The code is in .storybook/examples/empty-state/, not
// the package.

type StoryArgs = {
  title?: string;
  subtitle?: string;
  subtitleType?: 'default' | 'withTooltip';
  headingAs?: EmptyStateSignature['Args']['headingAs'];
  size?: EmptyStateSignature['Args']['size'];
  actionType?: ActionType;
  illustrationTheme?: 'light' | 'dark';
  illustrationDescription?: string;
  illustrationKey?: IsometricKey;
  pictogramKey?: PictogramKey;
  actionText?: string;
  linkText?: string;
  linkHref?: string;
  placement?: 'left' | 'centre';
  WithTooltipInSubtitle?: boolean;
  WithCustomIllustration?: boolean;
  WithAction?: boolean;
  WithActionIconButton?: boolean;
  WithSecondaryAction?: boolean;
  WithLink?: boolean;
  WithActionAndLink?: boolean;
  onActionClick?: (event: MouseEvent) => void;
};

const HEADINGS = ['h1', 'h2', 'h3', 'h4', 'h5', 'h6'];
const SIZES = ['md', 'sm'];

const WITH_ACTION = {
  description: 'Show a text action button.',
  control: 'boolean',
} as const;
const WITH_ACTION_ICON_BUTTON = {
  description: 'Show an icon action button.',
  control: 'boolean',
} as const;
const WITH_SECONDARY_ACTION = {
  description: 'Show primary and secondary action buttons.',
  control: 'boolean',
} as const;
const WITH_LINK = {
  description: 'Show a documentation link.',
  control: 'boolean',
} as const;
const WITH_ACTION_AND_LINK = {
  description: 'Show an icon action button combined with a documentation link.',
  control: 'boolean',
} as const;

// The six illustration stories share their args and controls.
const illustrationArgTypes = {
  headingAs: { control: 'select', options: HEADINGS },
  illustrationTheme: { control: 'select', options: ['light', 'dark'] },
  size: { control: 'select', options: SIZES },
  WithAction: WITH_ACTION,
  WithActionIconButton: WITH_ACTION_ICON_BUTTON,
  WithSecondaryAction: WITH_SECONDARY_ACTION,
  WithLink: WITH_LINK,
  WithActionAndLink: WITH_ACTION_AND_LINK,
} as const;

const illustrationArgs = () => ({
  headingAs: 'h3' as const,
  title: 'Empty state title',
  subtitle: 'Description text explaining why this section is empty.',
  illustrationDescription: 'Test alt text',
  onActionClick: spy(),
  WithAction: false,
  WithActionIconButton: false,
  WithSecondaryAction: false,
  WithLink: false,
  WithActionAndLink: false,
});

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Examples/EmptyState',
  parameters: {
    layout: 'fullscreen',
    docs: {
      description: {
        component:
          "The Empty State pattern tells people why a page, table or container has nothing to show: it is empty, something went wrong, or a search found nothing. Carbon has no component for it. The `EmptyState` recipe and the examples on this page are example code to copy, not part of the package: they are in [`.storybook/examples/empty-state/`](https://github.com/IBM/carbon-components-ember/tree/main/carbon-components-ember/.storybook/examples/empty-state), built from `Button`, `Link`, `Tooltip`, `DataTable`, `Tile` and the icons. To copy the recipe, import `Button` and `Link` from the package in place of its relative imports: `import { Button, Link } from 'carbon-components-ember/components';`. Its stylesheet is plain CSS on Carbon's custom properties, so it needs no Sass. The pictogram example also needs `@carbon/pictograms` installed in your app. The empty states under `IBM Products/Patterns/Prebuilt patterns/Empty states` are ready-made components for the same states, from `carbon-components-ember/ibm-products`. See Carbon's [usage guidelines](https://carbondesignsystem.com/patterns/empty-states-pattern/).",
      },
    },
  },
});

export const Default = meta.story({
  parameters: { layout: 'padded' },
  argTypes: {
    subtitleType: {
      name: 'subtitle',
      control: 'select',
      options: ['default', 'withTooltip'],
    },
    headingAs: { control: 'select', options: HEADINGS },
    size: { control: 'select', options: SIZES },
    actionType: { control: 'select', options: ['none', 'text', 'icon'] },
    WithTooltipInSubtitle: {
      description: 'Show subtitle with an inline tooltip.',
      control: 'boolean',
    },
    WithCustomIllustration: {
      description: 'Render with a custom SVG illustration.',
      control: 'boolean',
    },
    WithAction: WITH_ACTION,
    WithActionIconButton: WITH_ACTION_ICON_BUTTON,
    WithSecondaryAction: WITH_SECONDARY_ACTION,
    WithLink: WITH_LINK,
    WithActionAndLink: WITH_ACTION_AND_LINK,
  },
  args: {
    title: 'Start by adding data assets',
    subtitleType: 'default',
    onActionClick: spy(),
    WithTooltipInSubtitle: false,
    WithCustomIllustration: false,
    WithAction: false,
    WithActionIconButton: false,
    WithSecondaryAction: false,
    WithLink: false,
    WithActionAndLink: false,
  },
  render: (args: StoryArgs) => <template>
    <EmptyStateVariants
      @title={{args.title}}
      @subtitleType={{args.subtitleType}}
      @headingAs={{args.headingAs}}
      @size={{args.size}}
      @actionType={{args.actionType}}
      @onActionClick={{args.onActionClick}}
      @WithTooltipInSubtitle={{args.WithTooltipInSubtitle}}
      @WithCustomIllustration={{args.WithCustomIllustration}}
      @WithAction={{args.WithAction}}
      @WithActionIconButton={{args.WithActionIconButton}}
      @WithSecondaryAction={{args.WithSecondaryAction}}
      @WithLink={{args.WithLink}}
      @WithActionAndLink={{args.WithActionAndLink}}
    />
  </template>,
});

export const ErrorEmptyState = meta.story({
  name: 'Error empty state',
  parameters: { layout: 'padded' },
  argTypes: illustrationArgTypes,
  args: illustrationArgs(),
  render: (args: StoryArgs) => <template>
    <IllustrationEmptyState
      @kind="error"
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @headingAs={{args.headingAs}}
      @size={{args.size}}
      @illustrationTheme={{args.illustrationTheme}}
      @illustrationDescription={{args.illustrationDescription}}
      @onActionClick={{args.onActionClick}}
      @WithAction={{args.WithAction}}
      @WithActionIconButton={{args.WithActionIconButton}}
      @WithSecondaryAction={{args.WithSecondaryAction}}
      @WithLink={{args.WithLink}}
      @WithActionAndLink={{args.WithActionAndLink}}
    />
  </template>,
});

export const NoDataEmptyState = meta.story({
  name: 'No data empty state',
  parameters: { layout: 'padded' },
  argTypes: illustrationArgTypes,
  args: illustrationArgs(),
  render: (args: StoryArgs) => <template>
    <IllustrationEmptyState
      @kind="no-data"
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @headingAs={{args.headingAs}}
      @size={{args.size}}
      @illustrationTheme={{args.illustrationTheme}}
      @illustrationDescription={{args.illustrationDescription}}
      @onActionClick={{args.onActionClick}}
      @WithAction={{args.WithAction}}
      @WithActionIconButton={{args.WithActionIconButton}}
      @WithSecondaryAction={{args.WithSecondaryAction}}
      @WithLink={{args.WithLink}}
      @WithActionAndLink={{args.WithActionAndLink}}
    />
  </template>,
});

export const NoTagsEmptyState = meta.story({
  name: 'No tags empty state',
  parameters: { layout: 'padded' },
  argTypes: illustrationArgTypes,
  args: illustrationArgs(),
  render: (args: StoryArgs) => <template>
    <IllustrationEmptyState
      @kind="no-tags"
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @headingAs={{args.headingAs}}
      @size={{args.size}}
      @illustrationTheme={{args.illustrationTheme}}
      @illustrationDescription={{args.illustrationDescription}}
      @onActionClick={{args.onActionClick}}
      @WithAction={{args.WithAction}}
      @WithActionIconButton={{args.WithActionIconButton}}
      @WithSecondaryAction={{args.WithSecondaryAction}}
      @WithLink={{args.WithLink}}
      @WithActionAndLink={{args.WithActionAndLink}}
    />
  </template>,
});

export const NotFoundEmptyState = meta.story({
  name: 'Not found empty state',
  parameters: { layout: 'padded' },
  argTypes: illustrationArgTypes,
  args: illustrationArgs(),
  render: (args: StoryArgs) => <template>
    <IllustrationEmptyState
      @kind="not-found"
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @headingAs={{args.headingAs}}
      @size={{args.size}}
      @illustrationTheme={{args.illustrationTheme}}
      @illustrationDescription={{args.illustrationDescription}}
      @onActionClick={{args.onActionClick}}
      @WithAction={{args.WithAction}}
      @WithActionIconButton={{args.WithActionIconButton}}
      @WithSecondaryAction={{args.WithSecondaryAction}}
      @WithLink={{args.WithLink}}
      @WithActionAndLink={{args.WithActionAndLink}}
    />
  </template>,
});

export const NotificationsEmptyState = meta.story({
  name: 'Notifications empty state',
  parameters: { layout: 'padded' },
  argTypes: illustrationArgTypes,
  args: illustrationArgs(),
  render: (args: StoryArgs) => <template>
    <IllustrationEmptyState
      @kind="notification"
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @headingAs={{args.headingAs}}
      @size={{args.size}}
      @illustrationTheme={{args.illustrationTheme}}
      @illustrationDescription={{args.illustrationDescription}}
      @onActionClick={{args.onActionClick}}
      @WithAction={{args.WithAction}}
      @WithActionIconButton={{args.WithActionIconButton}}
      @WithSecondaryAction={{args.WithSecondaryAction}}
      @WithLink={{args.WithLink}}
      @WithActionAndLink={{args.WithActionAndLink}}
    />
  </template>,
});

export const UnauthorizedEmptyState = meta.story({
  name: 'Unauthorized empty state',
  parameters: { layout: 'padded' },
  argTypes: illustrationArgTypes,
  args: illustrationArgs(),
  render: (args: StoryArgs) => <template>
    <IllustrationEmptyState
      @kind="unauthorized"
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @headingAs={{args.headingAs}}
      @size={{args.size}}
      @illustrationTheme={{args.illustrationTheme}}
      @illustrationDescription={{args.illustrationDescription}}
      @onActionClick={{args.onActionClick}}
      @WithAction={{args.WithAction}}
      @WithActionIconButton={{args.WithActionIconButton}}
      @WithSecondaryAction={{args.WithSecondaryAction}}
      @WithLink={{args.WithLink}}
      @WithActionAndLink={{args.WithActionAndLink}}
    />
  </template>,
});

export const emptyStateIsometric = meta.story({
  name: 'Empty State unit with isometric illustration',
  parameters: {
    layout: 'padded',
    docs: {
      description: {
        story:
          'Use an isometric SVG illustration to communicate a visually rich empty state. Swap `@illustration` with the `src` of any image.',
      },
    },
  },
  args: {
    illustrationKey: 'No data',
    size: 'md',
    title: 'Get started by adding an asset',
    subtitle:
      'Unlock product insights by adding assets from your system or cloud environment.',
    actionText: 'Add asset',
    linkText: 'Learn more',
    linkHref: 'https://carbondesignsystem.com/patterns/empty-states-pattern/',
  },
  argTypes: {
    illustrationKey: {
      name: 'illustration type',
      description: 'Isometric illustration to display.',
      control: 'select',
      options: [
        'No data',
        'Not found',
        'Unauthorized',
        'Error',
        'Notification',
      ],
    },
    size: { control: 'select', options: SIZES },
  },
  render: (args: StoryArgs) => <template>
    <EmptyStateWithIsometricIllustration
      @illustrationKey={{args.illustrationKey}}
      @size={{args.size}}
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @actionText={{args.actionText}}
      @linkText={{args.linkText}}
      @linkHref={{args.linkHref}}
    />
  </template>,
});

export const emptyStatePictogram = meta.story({
  name: 'Empty State unit with pictogram illustration',
  parameters: {
    layout: 'padded',
    docs: {
      description: {
        story:
          "Use a Carbon pictogram, or any icon component, for a leaner illustration style in the `icon-primary` colour. `@illustration` takes a component as well as an image's `src`.",
      },
    },
  },
  args: {
    pictogramKey: 'First use',
    size: 'md',
    title: 'Get started by adding an asset',
    subtitle:
      'Unlock product insights by adding assets from your system or cloud environment.',
    actionText: 'Add asset',
    linkText: 'Learn more',
    linkHref: 'https://carbondesignsystem.com/patterns/empty-states-pattern/',
  },
  argTypes: {
    pictogramKey: {
      name: 'pictogram type',
      description: 'Carbon pictogram to display.',
      control: 'select',
      options: [
        'First use',
        'Error',
        'Warning',
        'Success',
        'No access',
        'Prerequisites',
        'Retry',
        'Offline',
        'Maintenance',
        'Unavailable',
        'Search',
        'Filtered',
      ],
    },
    size: { control: 'select', options: SIZES },
  },
  render: (args: StoryArgs) => <template>
    <EmptyStateWithPictogramIllustration
      @pictogramKey={{args.pictogramKey}}
      @size={{args.size}}
      @title={{args.title}}
      @subtitle={{args.subtitle}}
      @actionText={{args.actionText}}
      @linkText={{args.linkText}}
      @linkHref={{args.linkHref}}
    />
  </template>,
});

export const emptyStateInUI = meta.story({
  name: 'Empty State in a UI',
  parameters: {
    docs: {
      description: {
        story:
          'Three empty states in context: inside a `DataTable` when a search finds nothing (search for text the table does not hold), inside a tall `Tile`, and inside wide ones. Toggle `placement` between `left` and `centre`.',
      },
      // The page has a fixed header, which needs a frame of its own here.
      story: { inline: false, iframeHeight: '760px' },
    },
  },
  args: { placement: 'left' },
  argTypes: {
    placement: {
      control: 'radio',
      options: ['left', 'centre'],
      description:
        'Alignment of every empty state relative to its own container.',
    },
  },
  render: (args: StoryArgs) => <template>
    <EmptyStateInUI @placement={{args.placement}} />
  </template>,
});

emptyStateInUI.test(
  'the skip link goes to the page content',
  async ({ canvas, canvasElement }) => {
    const href = canvas
      .getByRole('link', { name: 'Skip to main content' })
      .getAttribute('href');

    await expect(href).toBe('#main-content');
    await expect(canvasElement.querySelector(href!)).toHaveClass(
      'cds--content',
    );
  },
);

emptyStateInUI.test(
  'a search with no match shows the not found empty state, which clears it',
  async ({ canvas, userEvent }) => {
    const search = canvas.getByRole('searchbox');

    await expect(canvas.getAllByRole('row')).toHaveLength(4);
    await userEvent.type(search, 'no such asset');
    await expect(
      await canvas.findByRole('heading', {
        name: 'No results match the current search',
      }),
    ).toBeVisible();
    await expect(canvas.getAllByRole('row')).toHaveLength(1);

    await userEvent.click(canvas.getByRole('button', { name: 'Clear search' }));
    await expect(search).toHaveValue('');
    await expect(canvas.getAllByRole('row')).toHaveLength(4);
    await expect(
      canvas.queryByText('No results match the current search'),
    ).toBeNull();
  },
);

emptyStateInUI.test(
  'a search filters the rows across every column',
  async ({ canvas, userEvent }) => {
    await userEvent.type(canvas.getByRole('searchbox'), 'dns');
    await expect(canvas.getAllByRole('row')).toHaveLength(2);
    await expect(canvas.getByText('Load Balancer 2')).toBeVisible();
  },
);

ErrorEmptyState.test('loads its illustration', async ({ canvas }) => {
  const image = canvas.getByRole<HTMLImageElement>('img', {
    name: 'Test alt text',
  });

  await waitFor(() => expect(image.naturalWidth).toBeGreaterThan(0));
});

ErrorEmptyState.test(
  'illustrationTheme picks the dark illustration',
  { args: { illustrationTheme: 'dark' } },
  async ({ canvas }) => {
    await expect(
      canvas.getByRole('img', { name: 'Test alt text' }),
    ).toHaveAttribute('src', expect.stringContaining('error-dark.svg'));
  },
);

Default.test(
  'has no buttons or link until an arg adds them',
  async ({ canvas }) => {
    await expect(canvas.queryByRole('button')).toBeNull();
    await expect(canvas.queryByRole('link')).toBeNull();
  },
);

Default.test(
  'WithAction adds a tertiary button, which calls onActionClick',
  { args: { WithAction: true, onActionClick: spy() } },
  async ({ canvas, userEvent, args }) => {
    const action = canvas.getByRole('button', { name: 'Create new' });

    await expect(canvas.getAllByRole('button')).toHaveLength(1);
    await expect(action).toHaveClass('cds--btn--tertiary');
    await expect(action.querySelector('svg')).toBeNull();

    await userEvent.click(action);
    await expect(args.onActionClick).toHaveBeenCalledOnce();
  },
);

Default.test(
  'WithActionIconButton adds a button with an icon',
  { args: { WithActionIconButton: true, onActionClick: spy() } },
  async ({ canvas, userEvent, args }) => {
    const action = canvas.getByRole('button', { name: 'Create new' });

    await expect(action.querySelector('svg.cds--btn__icon')).not.toBeNull();

    await userEvent.click(action);
    await expect(args.onActionClick).toHaveBeenCalledOnce();
  },
);

Default.test(
  'WithSecondaryAction adds a ghost button next to the action, and both call onActionClick',
  { args: { WithSecondaryAction: true, onActionClick: spy() } },
  async ({ canvas, userEvent, args }) => {
    const action = canvas.getByRole('button', { name: 'Create new' });
    const secondary = canvas.getByRole('button', { name: 'Learn more' });

    await expect(action).toHaveClass('cds--btn--tertiary');
    await expect(secondary).toHaveClass('cds--btn--ghost');

    await userEvent.click(action);
    await userEvent.click(secondary);
    await expect(args.onActionClick).toHaveBeenCalledTimes(2);
  },
);

Default.test(
  'WithLink adds a link that opens in a new tab',
  { args: { WithLink: true } },
  async ({ canvas }) => {
    const link = canvas.getByRole('link', { name: 'View documentation' });

    await expect(link).toHaveAttribute(
      'href',
      'https://www.carbondesignsystem.com',
    );
    await expect(link).toHaveAttribute('target', '_blank');
    await expect(canvas.queryByRole('button')).toBeNull();
  },
);

Default.test(
  'WithActionAndLink adds an icon button and a link in the same tab',
  { args: { WithActionAndLink: true } },
  async ({ canvas }) => {
    const link = canvas.getByRole('link', { name: 'View documentation' });

    await expect(link).not.toHaveAttribute('target');
    await expect(
      canvas
        .getByRole('button', { name: 'Create new' })
        .querySelector('svg.cds--btn__icon'),
    ).not.toBeNull();
  },
);

Default.test(
  'WithTooltipInSubtitle puts a tooltip in the subtitle, which opens on hover',
  { args: { WithTooltipInSubtitle: true } },
  async ({ canvas, canvasElement, userEvent }) => {
    const tooltip =
      'Facts and statistics collected together for reference or analysis';

    await expect(canvas.getByText('here')).toBeVisible();
    await expect(canvas.queryByRole('tooltip')).toBeNull();

    await userEvent.hover(
      canvasElement.querySelector('.cds--tooltip-trigger__wrapper')!,
    );
    await expect(await canvas.findByRole('tooltip')).toHaveTextContent(tooltip);
  },
);

Default.test(
  'the subtitle tooltip opens when a keyboard focuses its trigger',
  { args: { WithTooltipInSubtitle: true } },
  async ({ canvas, userEvent }) => {
    const tooltip =
      'Facts and statistics collected together for reference or analysis';

    await userEvent.tab();
    await expect(canvas.getByRole('button', { name: tooltip })).toHaveFocus();
    await expect(await canvas.findByRole('tooltip')).toHaveTextContent(tooltip);
  },
);

Default.test(
  'a subtitle type of withTooltip does the same',
  { args: { subtitleType: 'withTooltip' } },
  async ({ canvas }) => {
    await expect(canvas.getByText('here')).toBeVisible();
    await expect(
      canvas.getByRole('tooltip', { hidden: true }),
    ).toBeInTheDocument();
  },
);

Default.test(
  'has no subtitle without a subtitle type',
  { args: { subtitleType: undefined } },
  async ({ canvas, canvasElement }) => {
    await expect(
      canvas.getByRole('heading', { name: 'Start by adding data assets' }),
    ).toBeVisible();
    await expect(
      canvasElement.querySelector('.cds--empty-state__subtitle'),
    ).toBeNull();
  },
);

Default.test(
  'size sm and headingAs change the heading and the subtitle',
  { args: { size: 'sm', headingAs: 'h1' } },
  async ({ canvas, canvasElement }) => {
    await expect(canvas.getByRole('heading', { level: 1 })).toHaveClass(
      'cds--empty-state__heading--sm',
    );
    await expect(
      canvasElement.querySelector('.cds--empty-state__subtitle'),
    ).toHaveClass('cds--empty-state__subtitle--sm');
  },
);

Default.test(
  'WithCustomIllustration shows its image, described as Test alt text',
  { args: { WithCustomIllustration: true } },
  async ({ canvas }) => {
    await expect(
      canvas.getByRole('img', { name: 'Test alt text' }),
    ).toHaveAttribute(
      'src',
      expect.stringContaining('custom-illustration.svg'),
    );
  },
);

Default.test(
  'an action and a secondary action take a kind, and the default block comes last',
  {
    render: () => <template>
      <EmptyState
        @title="Nothing here"
        @action={{hash text="Save" kind="primary"}}
        @secondaryAction={{hash text="Cancel" kind="secondary"}}
        @link={{hash text="Docs" href="#docs"}}
      >
        <p>More to know</p>
      </EmptyState>
    </template>,
  },
  async ({ canvas, canvasElement }) => {
    await expect(canvas.getByRole('button', { name: 'Save' })).toHaveClass(
      'cds--btn--primary',
    );
    await expect(canvas.getByRole('button', { name: 'Cancel' })).toHaveClass(
      'cds--btn--secondary',
    );
    await expect(
      canvasElement.querySelector('.cds--empty-state__content')!
        .lastElementChild,
    ).toHaveTextContent('More to know');
    await expect(
      canvas.getByRole('link', { name: 'Docs' }).nextElementSibling,
    ).toBe(canvas.getByText('More to know'));
  },
);

emptyStateIsometric.test(
  'draws the illustration as an image named by the title',
  async ({ canvas, args }) => {
    const image = canvas.getByRole<HTMLImageElement>('img', {
      name: args.title,
    });

    await expect(image).toHaveAttribute(
      'src',
      expect.stringContaining('no-data-light.svg'),
    );
    await waitFor(() => expect(image.naturalWidth).toBeGreaterThan(0));
  },
);

emptyStatePictogram.test(
  'draws the pictogram as an svg image named by the title',
  async ({ canvas, args }) => {
    const pictogram = canvas.getByRole('img', { name: args.title });

    await expect(pictogram.tagName).toBe('svg');
    await expect(pictogram).toHaveClass('cds--empty-state__illustration--md');
    await expect(
      canvas.getByRole('button', { name: 'Add asset' }),
    ).toBeVisible();
    await expect(
      canvas.getByRole('link', { name: 'Learn more' }),
    ).toBeVisible();
  },
);

emptyStatePictogram.test(
  'size sm draws a smaller pictogram',
  { args: { pictogramKey: 'Error', size: 'sm' } },
  async ({ canvas, args }) => {
    await expect(canvas.getByRole('img', { name: args.title })).toHaveClass(
      'cds--empty-state__illustration--sm',
    );
  },
);
