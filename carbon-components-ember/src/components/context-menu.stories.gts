import { expect, fn, waitFor, within } from 'storybook/test';

import { skipLabelInName } from '#storybook/a11y.ts';
import preview from '#storybook/preview.ts';
import CodeSnippet from './code-snippet.gts';
import ContextMenu from './context-menu.gts';
import ListItem from './list-item.gts';
import MenuItemDivider from './menu/menu-item-divider.gts';
import UnorderedList from './unordered-list.gts';

import '#storybook/styles/context-menu.css';

// Mirrors Carbon React's useContextMenu stories (`Hooks/useContextMenu`).
// React's hook listens on the document unless it's given an element; here
// `@page` does that, and the yielded `trigger` marks the elements.

interface StoryArgs {
  onClick?: () => void;
  onChange?: (selected: string) => void;
}

const SHARE_WITH = ['None', 'Product team', 'Organization', 'Company'];

const openMenu = () =>
  document.querySelector<HTMLElement>('.cds--menu--open.cds--menu--shown');

const rightClick = (element: Element, clientX: number, clientY: number) => {
  const event = new MouseEvent('contextmenu', {
    bubbles: true,
    cancelable: true,
    clientX,
    clientY,
  });

  element.dispatchEvent(event);

  return event;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Hooks/useContextMenu',
  component: ContextMenu,
  parameters: {
    docs: {
      description: {
        component:
          "`ContextMenu` opens a `Menu` where the user right-clicks, instead of the browser's, as Carbon React's `useContextMenu` hook does. It yields the `Menu` and a `trigger` modifier for the elements that open it: `<ContextMenu as |Menu trigger|>`. It sets the Menu's `@open`, `@x`, `@y` and `@onClose`, and calls its own `@onClose` when the menu closes. The Menu's `@label`, `@size`, `@target` and `class` are yours to set.\n\nReact's hook listens on the whole document unless it's given an element. Pass `@page={{true}}` for that.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/context-menu.gts)",
      },
    },
  },
  args: {
    onClick: fn(),
    onChange: fn(),
  },
});

export const _useContextMenu = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ContextMenu` opens the `Menu` it yields at the pointer when the page is right-clicked, and an item closes it.',
      },
    },
    // As Carbon React's inline CodeSnippets: the code is the button's text,
    // and its label names it.
    a11y: skipLabelInName,
  },
  render: (args: StoryArgs) => <template>
    <div class="context-menu-story__text">
      <h2>Right click anywhere in the story frame</h2>
      <br />
      <p>
        The
        <CodeSnippet @type="inline">&lt;Menu&gt;</CodeSnippet>
        arguments are set by the
        <CodeSnippet @type="inline">&lt;ContextMenu&gt;</CodeSnippet>
        that yields it. This determines the position the menu should have on
        right click and handles opening. Arguments that
        <CodeSnippet @type="inline">&lt;ContextMenu&gt;</CodeSnippet>
        does not set and can be configured by the user are:
      </p>
      <UnorderedList class="context-menu-story__list">
        <ListItem>class</ListItem>
        <ListItem>@label</ListItem>
        <ListItem>@size</ListItem>
        <ListItem>@target</ListItem>
      </UnorderedList>
      <p>
        The
        <CodeSnippet @type="inline">&lt;MenuItem&gt;</CodeSnippet>
        component takes items in its block for a nested menu, although it can
        also be used as a stand alone item, and the
        <CodeSnippet @type="inline">&lt;MenuItemGroup&gt;</CodeSnippet>
        component takes items in its block to group them under a label. The
        other types of menu items (<CodeSnippet
          @type="inline"
        >&lt;MenuItemDivider&gt;</CodeSnippet>,
        <CodeSnippet @type="inline">&lt;MenuItemSelectable&gt;</CodeSnippet>,
        <CodeSnippet @type="inline">&lt;MenuItemRadioGroup&gt;</CodeSnippet>)
        don't take a block. The
        <CodeSnippet @type="inline">&lt;MenuItemRadioGroup&gt;</CodeSnippet>
        accepts an array of items to display as a group of single choice
        selection.
      </p>
    </div>
    <ContextMenu @page={{true}} as |Menu|>
      <Menu @label="Context menu" as |MenuItem|>
        <MenuItem
          @label="Share with"
          as |MenuItem MenuItemSelectable MenuItemRadioGroup|
        >
          <MenuItemRadioGroup
            @label="Share with"
            @items={{SHARE_WITH}}
            @defaultSelectedItem="Product team"
            @onChange={{args.onChange}}
          />
        </MenuItem>
        <MenuItemDivider />
        <MenuItem @label="Cut" @shortcut="⌘X" @onClick={{args.onClick}} />
        <MenuItem @label="Copy" @shortcut="⌘C" @onClick={{args.onClick}} />
        <MenuItem
          @label="Copy path"
          @shortcut="⌥⌘C"
          @onClick={{args.onClick}}
        />
        <MenuItem
          @label="Paste"
          @disabled={{true}}
          @shortcut="⌘V"
          @onClick={{args.onClick}}
        />
        <MenuItem @label="Duplicate" @onClick={{args.onClick}} />
        <MenuItemDivider />
        <MenuItem @label="Rename" @onClick={{args.onClick}} />
        <MenuItem
          @label="Delete"
          @shortcut="⌫"
          @kind="danger"
          @onClick={{args.onClick}}
        />
      </Menu>
    </ContextMenu>
  </template>,
});

_useContextMenu.test(
  'opens the menu wherever the page is right-clicked, and an item closes it',
  async ({ canvasElement, userEvent, args }) => {
    const event = rightClick(canvasElement, 40, 40);

    await expect(event.defaultPrevented).toBe(true);
    await waitFor(() => expect(openMenu()).toBeInTheDocument());

    const { left, top } = openMenu()!.getBoundingClientRect();

    await expect([left, top]).toEqual([40, 40]);

    await userEvent.click(
      within(openMenu()!).getByRole('menuitem', { name: /Cut/ }),
    );
    await expect(args.onClick).toHaveBeenCalledOnce();
    await waitFor(() => expect(openMenu()).toBeNull());
  },
);

export const SpecificElement = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "The yielded `trigger` modifier limits the menu to the element it goes on. A right click elsewhere gets the browser's own menu.",
      },
    },
  },
  render: () => <template>
    <ContextMenu as |Menu trigger|>
      <div class="context-menu-story__element" {{trigger}}>
        Right click this element
      </div>
      <Menu @label="Context menu" as |MenuItem|>
        <MenuItem @label="Edit" />
        <MenuItem @label="Delete" @kind="danger" />
      </Menu>
    </ContextMenu>
  </template>,
});

SpecificElement.test(
  'opens only where its element is right-clicked, and Escape closes it',
  async ({ canvas, canvasElement, userEvent }) => {
    const outside = rightClick(canvasElement, 300, 200);

    await expect(outside.defaultPrevented).toBe(false);
    await expect(openMenu()).toBeNull();

    rightClick(canvas.getByText('Right click this element'), 40, 40);
    await waitFor(() =>
      expect(
        within(openMenu()!).getByRole('menuitem', { name: 'Edit' }),
      ).toHaveFocus(),
    );
    await userEvent.keyboard('{Escape}');
    await waitFor(() => expect(openMenu()).toBeNull());
  },
);
