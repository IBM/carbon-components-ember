import { RenderStory } from 'ember-storybook';
import { expect, fn } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Layer from './layer.gts';
import Search from './search.gts';
import SearchSkeleton from './search-skeleton.gts';

import '#storybook/styles/search.css';

import type { TOC } from '@ember/component/template-only';
import type { SearchSignature } from './search.gts';

type Args = SearchSignature['Args'] & {
  /** Story-only: the `<input>`'s `placeholder` attribute. */
  placeholder?: string;
  /** Story-only: the `<input>`'s `type` attribute. */
  type?: string;
  /** Story-only: called on each `input`, through `{{on "input"}}`. */
  onInput: (event: Event) => void;
};

// Carbon React parity gaps (Components/Search):
// - `Expandable`: there is no separate ExpandableSearch (#432); `@expandable`
//   only switches to the expandable toolbar styling, so the field doesn't
//   collapse to its icon.
// - There is no `onExpand` or `tooltipAlignment`.

// Renders a search on the background and on two nested layers, like
// Carbon React's `WithLayer` story template. Each search is a `search`
// landmark, so every copy gets its own label.
const SearchOnLayer = <template>
  <Search
    @labelText="{{@args.labelText}} ({{@layer}})"
    placeholder={{@args.placeholder}}
    @closeButtonLabelText={{@args.closeButtonLabelText}}
    @size={{@args.size}}
    type={{@args.type}}
    @expandable={{@args.expandable}}
    @disabled={{@args.disabled}}
    @onClear={{@args.onClear}}
    {{on "input" @args.onInput}}
  />
</template> satisfies TOC<{
  Args: { args: Args; layer: string };
}>;

const renderOnLayers = (args: Args) => <template>
  <div class="search-story__padded">
    <SearchOnLayer @args={{args}} @layer="background" />
  </div>
  <Layer @withBackground={{true}} class="search-story__padded">
    <SearchOnLayer @args={{args}} @layer="layer 1" />
    <Layer @withBackground={{true}} class="search-story__next-layer">
      <SearchOnLayer @args={{args}} @layer="layer 2" />
    </Layer>
  </Layer>
</template>;

const meta = preview.type<{ args: Args }>().meta({
  title: 'Components/Search',
  component: Search,
  parameters: {
    docs: {
      description: {
        component:
          'Search allows users to enter a term to be used to find specific content, filtering out results that don\'t match.\n\nAttributes go to the `<input>`, so `{{on "input"}}` hears every change with the `input` event, and the term is `event.target.value`; debounce it yourself for an expensive search. Clearing the field with its close button or Escape fires one more `input` event with the empty value, then calls `@onClear`. Pass `@defaultValue` for an uncontrolled field, or `@value` and update it from `{{on "input"}}` to control it.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/search.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/search/usage) | [Accessibility](https://www.carbondesignsystem.com/components/search/accessibility)',
      },
    },
  },
  argTypes: {
    // Deprecated, so hidden, as in Carbon React's stories.
    light: { table: { disable: true } },
    size: { control: 'inline-radio', options: ['xs', 'sm', 'md', 'lg'] },
  },
  args: {
    closeButtonLabelText: 'Clear search input',
    labelText: 'Site search',
    placeholder: 'Placeholder text',
    size: 'md',
    type: 'search',
    onInput: fn(),
    onClear: fn(),
  },
  render: (args: Args) => <template>
    <Search
      @id={{args.id}}
      @className={{args.className}}
      @labelText={{args.labelText}}
      @value={{args.value}}
      @defaultValue={{args.defaultValue}}
      @size={{args.size}}
      @expandable={{args.expandable}}
      @isExpanded={{args.isExpanded}}
      @renderIcon={{args.renderIcon}}
      @disabled={{args.disabled}}
      @closeButtonLabelText={{args.closeButtonLabelText}}
      @onClear={{args.onClear}}
      placeholder={{args.placeholder}}
      type={{args.type}}
      {{on "input" args.onInput}}
    />
  </template>,
  decorators: [
    (Story, context) => <template>
      <div class="search-story__container">
        <RenderStory @story={{Story}} @args={{context.args}} />
      </div>
    </template>,
  ],
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`Search` is a text field with a magnifier and a button that clears it. `@labelText` names the field and `@size` sets its height.',
      },
    },
  },
});

Default.test(
  'reports the term and clears it',
  async ({ canvas, userEvent, args }) => {
    const input = canvas.getByRole('searchbox', { name: 'Site search' });

    await userEvent.type(input, 'carbon');
    // One call per keystroke, as in Carbon React.
    await expect(args.onInput).toHaveBeenCalledTimes(6);
    await expect(args.onInput).toHaveBeenLastCalledWith(
      expect.objectContaining({ target: input }),
    );

    await userEvent.click(
      canvas.getByRole('button', { name: 'Clear search input' }),
    );
    await expect(input).toHaveValue('');
    await expect(args.onInput).toHaveBeenCalledTimes(7);
    await expect(args.onClear).toHaveBeenCalledOnce();
    await expect(input).toHaveFocus();
  },
);

export const Expandable = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@expandable` shows only the magnifier until it is pressed, then expands the field. Pressing outside it collapses it again while it is empty.',
      },
    },
  },
  args: {
    expandable: true,
  },
});

export const WithLayer = meta.story({
  render: renderOnLayers,
});

export const ExpandableWithLayer = Expandable.extend({
  render: renderOnLayers,
  parameters: {
    docs: {
      description: {
        story:
          'The field takes its background from the layer it is on, so it stays visible inside nested layers.',
      },
    },
  },
});

export const WithValue = meta.story({
  args: {
    labelText: 'Search',
    defaultValue: 'my search',
  },
});

WithValue.test('starts with the value', async ({ canvas }) => {
  await expect(canvas.getByRole('searchbox')).toHaveValue('my search');
  await expect(
    canvas.getByRole('button', { name: 'Clear search input' }),
  ).toBeInTheDocument();
});

export const Small = meta.story({
  args: {
    labelText: 'Small search',
    size: 'sm',
  },
});

export const Disabled = meta.story({
  args: {
    labelText: 'Disabled search',
    disabled: true,
  },
});

export const Skeleton = meta.story({
  parameters: {
    controls: { disable: true },
    docs: {
      description: {
        story:
          '`SearchSkeleton` stands in for the component while its content loads. Its own page has controls for its arguments.',
      },
    },
  },
  render: () => <template><SearchSkeleton /></template>,
});
