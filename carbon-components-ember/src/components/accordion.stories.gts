import { trackedObject } from '@ember/reactive/collections';
import { expect } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import Accordion from './accordion.gts';
import AccordionSkeleton from './accordion-skeleton.gts';
import ButtonSet from './button-set.gts';
import Tag from './tag.gts';
import guide from './accordion.guide.md?raw';
import '#storybook/styles/accordion.css';

const meta = preview.meta({
  title: 'Components/Accordion',
  component: Accordion,
  parameters: {
    guide,
    docs: {
      description: {
        component:
          'An accordion component is an element that organizes content into collapsible sections, enabling users to expand or collapse them for efficient information presentation and navigation.\n\nThe yielded `Item` is already bound to its accordion: pass each one a `@title` and its content as the block. A title with markup goes in its `<:title>` block, with the content in `<:default>`.\n\nEach item opens and closes on its own, as in Carbon React. `@open` opens one from outside, and its heading still toggles it until `@open` changes; `@onHeadingClick` reports whether a click opened it.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/accordion.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/accordion/usage) | [Accessibility](https://www.carbondesignsystem.com/components/accordion/accessibility)',
      },
    },
  },
  args: {
    align: 'end',
    disabled: false,
    isFlush: false,
    ordered: false,
  },
  argTypes: {
    align: { control: 'inline-radio', options: ['start', 'end'] },
  },
  render: (args) => <template>
    <Accordion
      @align={{args.align}}
      @disabled={{args.disabled}}
      @isFlush={{args.isFlush}}
      @ordered={{args.ordered}}
      @size={{args.size}}
      as |Item|
    >
      <Item @title="Choose your plan">
        <p>
          Compare plan features and select the option that best matches your
          team's expected usage.
        </p>
      </Item>
      <Item @title="Add team members">
        <p>
          Invite collaborators by email and assign their workspace roles before
          launch.
        </p>
      </Item>
      <Item @title="Set payment details">
        <p>
          Add billing information and choose whether to receive invoices by
          email.
        </p>
      </Item>
      <Item @title="Review and confirm">
        <p>
          Check your setup summary, then confirm to create the workspace for
          your team.
        </p>
      </Item>
    </Accordion>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`Accordion` yields `Item`, which takes `@title` for its heading and renders its block in the panel.',
      },
    },
  },
});

Default.test(
  'opens and closes each item from its heading, on its own',
  async ({ canvas, userEvent }) => {
    const heading = canvas.getByRole('button', { name: 'Choose your plan' });
    const other = canvas.getByRole('button', { name: 'Add team members' });

    await expect(heading).toHaveAttribute('aria-expanded', 'false');

    await userEvent.click(heading);
    await userEvent.click(other);
    await expect(heading).toHaveAttribute('aria-expanded', 'true');
    await expect(other).toHaveAttribute('aria-expanded', 'true');

    await userEvent.click(heading);
    await userEvent.click(other);
    await expect(heading).toHaveAttribute('aria-expanded', 'false');
    await expect(other).toHaveAttribute('aria-expanded', 'false');
  },
);

export const AlignStart = meta.story({
  args: {
    align: 'start',
  },
  parameters: {
    docs: {
      description: {
        story: '`@align="start"` puts the chevron before the title.',
      },
    },
  },
});

export const Flush = meta.story({
  args: {
    isFlush: true,
  },
});

export const Ordered = meta.story({
  args: {
    ordered: true,
  },
  parameters: {
    docs: {
      description: {
        story: '`@ordered` renders an `<ol>` in place of the `<ul>`.',
      },
    },
  },
});

Ordered.test('renders an ordered list', async ({ canvasElement }) => {
  await expect(canvasElement.querySelector('ol.cds--accordion')).not.toBeNull();
});

export const Controlled = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "Each item's `@open` comes from the story's state, which its `@onHeadingClick` keeps in step, so the buttons outside open or close every item, as in Carbon React.",
      },
    },
  },
  render: (args) => {
    const open = trackedObject({
      plan: false,
      members: false,
      payment: false,
      review: false,
    });

    const setAll = (value: boolean) => {
      open.plan = open.members = open.payment = open.review = value;
    };

    const keep =
      (id: keyof typeof open) =>
      ({ isOpen }: { isOpen: boolean }) => {
        open[id] = isOpen;
      };

    return <template>
      <ButtonSet class="accordion-story__controls" as |Button|>
        <Button
          class="accordion-story__control"
          {{on "click" (fn setAll true)}}
        >Open all</Button>
        <Button
          class="accordion-story__control"
          {{on "click" (fn setAll false)}}
        >Close all</Button>
      </ButtonSet>
      <Accordion
        @align={{args.align}}
        @disabled={{args.disabled}}
        @isFlush={{args.isFlush}}
        @ordered={{args.ordered}}
        @size={{args.size}}
        as |Item|
      >
        <Item
          @title="Choose your plan"
          @open={{open.plan}}
          @onHeadingClick={{keep "plan"}}
        >
          <p>Compare plan features and select the option that best matches your
            team's expected usage.</p>
        </Item>
        <Item
          @title="Add team members"
          @open={{open.members}}
          @onHeadingClick={{keep "members"}}
        >
          <p>Invite collaborators by email and assign their workspace roles
            before launch.</p>
        </Item>
        <Item
          @title="Set payment details"
          @open={{open.payment}}
          @onHeadingClick={{keep "payment"}}
        >
          <p>Add billing information and choose whether to receive invoices by
            email.</p>
        </Item>
        <Item
          @title="Review and confirm"
          @open={{open.review}}
          @onHeadingClick={{keep "review"}}
        >
          <p>Check your setup summary, then confirm to create the workspace for
            your team.</p>
        </Item>
      </Accordion>
    </template>;
  },
});

Controlled.test(
  'opens and closes every item from outside, after a heading did',
  async ({ canvas, userEvent }) => {
    const heading = canvas.getByRole('button', { name: 'Review and confirm' });
    const openAll = canvas.getByRole('button', { name: 'Open all' });

    await userEvent.click(openAll);
    await expect(heading).toHaveAttribute('aria-expanded', 'true');
    await userEvent.click(heading);
    await expect(heading).toHaveAttribute('aria-expanded', 'false');
    await userEvent.click(openAll);
    await expect(heading).toHaveAttribute('aria-expanded', 'true');
    await userEvent.click(canvas.getByRole('button', { name: 'Close all' }));
    await expect(heading).toHaveAttribute('aria-expanded', 'false');
  },
);

export const AllOpen = meta.story({
  parameters: {
    docs: {
      description: {
        story: '`@open={{true}}` on every item opens them all.',
      },
    },
  },
  render: (args) => <template>
    <Accordion
      @align={{args.align}}
      @disabled={{args.disabled}}
      @isFlush={{args.isFlush}}
      @ordered={{args.ordered}}
      as |Item|
    >
      <Item @title="Choose your plan" @open={{true}}>
        <p>
          Compare plan features and select the option that best matches your
          team's expected usage.
        </p>
      </Item>
      <Item @title="Add team members" @open={{true}}>
        <p>
          Invite collaborators by email and assign their workspace roles before
          launch.
        </p>
      </Item>
      <Item @title="Set payment details" @open={{true}}>
        <p>
          Add billing information and choose whether to receive invoices by
          email.
        </p>
      </Item>
      <Item @title="Review and confirm" @open={{true}}>
        <p>
          Check your setup summary, then confirm to create the workspace for
          your team.
        </p>
      </Item>
    </Accordion>
  </template>,
});

export const Disabled = meta.story({
  args: {
    disabled: true,
  },
});

Disabled.test('disables every heading', async ({ canvas }) => {
  for (const heading of canvas.getAllByRole('button')) {
    await expect(heading).toBeDisabled();
    await expect(heading).toHaveAttribute('aria-expanded', 'false');
  }
});

// Ember-only: Carbon React's `title` takes a node, which here is the
// `<:title>` block.
export const TitleWithMarkup = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          'A title with markup, such as a tag beside its text, goes in the `<:title>` block, and the content in `<:default>`.',
      },
    },
  },
  render: (args) => <template>
    <Accordion
      @align={{args.align}}
      @disabled={{args.disabled}}
      @isFlush={{args.isFlush}}
      @ordered={{args.ordered}}
      as |Item|
    >
      <Item>
        <:title>Production <Tag @size="sm" @type="green">Live</Tag></:title>
        <:default>
          <p>Serves every request from the main region.</p>
        </:default>
      </Item>
      <Item>
        <:title>Staging <Tag @size="sm" @type="gray">Paused</Tag></:title>
        <:default>
          <p>Takes no traffic until it is resumed.</p>
        </:default>
      </Item>
    </Accordion>
  </template>,
});

TitleWithMarkup.test(
  'names each heading by its title block',
  async ({ canvas }) => {
    await expect(
      canvas.getByRole('button', { name: 'Production Live' }),
    ).toBeInTheDocument();
  },
);

export const WithLayer = Default.extend({
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story: '`Accordion` on the background and inside two nested `Layer`s.',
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
          '`AccordionSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template>
    <div class="accordion-story__container">
      <AccordionSkeleton @open={{true}} @count={{4}} />
    </div>
  </template>,
});
