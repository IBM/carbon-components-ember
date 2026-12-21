import type { fn } from 'storybook/test';
import type { Value } from '../../src/components/radio-tile.gts';

type Spy = ReturnType<typeof fn>;

/** The args of Carbon React's Tile stories, across its kinds of tile. */
export interface TileStoryArgs {
  clicked?: boolean;
  disabled?: boolean;
  href?: string;
  rel?: string;
  selected?: boolean;
  tabIndex?: number;
  title?: string;
  hasRoundedCorners?: boolean;
  legend?: string;
  name?: string;
  required?: boolean;
  defaultSelected?: Value;
  valueSelected?: Value;
  onChange?: Spy;
  onClick: Spy;
  onKeyDown: Spy;
  onKeyUp: Spy;
  expanded?: boolean;
  tileCollapsedIconText?: string;
  tileCollapsedLabel?: string;
  tileExpandedIconText?: string;
  tileExpandedLabel?: string;
  tileMaxHeight?: number;
  tilePadding?: number;
}

/** Carbon React's `ClickableTile` args, without the deprecated `light`. */
export const CLICKABLE_ARGS = {
  clicked: false,
  disabled: false,
  href: 'https://www.carbondesignsystem.com/',
  rel: '',
  title: '',
};

/** Carbon React's `SelectableTile` args, without the deprecated `light`. */
export const SELECTABLE_ARGS = {
  disabled: false,
  selected: false,
  tabIndex: 0,
  title: 'Selectable tile',
};

/** Carbon React's `ExpandableTile` args, without the deprecated `light`. */
export const EXPANDABLE_ARGS = {
  expanded: false,
  tileCollapsedIconText: 'Interact to expand tile',
  tileCollapsedLabel: '',
  tileExpandedIconText: 'Interact to collapse tile',
  tileExpandedLabel: '',
  tileMaxHeight: 0,
  tilePadding: 0,
};

/** The tiles of Carbon React's `MultiSelect` stories. */
export const MULTI_SELECT_TILES = [
  { id: 'selectable-tile-1', label: 'Option 1' },
  { id: 'selectable-tile-2', label: 'Option 2' },
  { id: 'selectable-tile-3', label: 'Option 3' },
];
