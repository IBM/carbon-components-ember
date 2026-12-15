/** An item in Carbon React's Fluid list box and FluidForm stories. */
export interface FluidListBoxItem {
  id: string;
  text: string;
  disabled?: boolean;
}

/** The items Carbon React's Fluid list box and FluidForm stories list. */
export const items: FluidListBoxItem[] = [
  {
    id: 'option-0',
    text: 'Lorem, ipsum dolor sit amet consectetur adipisicing elit.',
  },
  { id: 'option-1', text: 'Option 1' },
  { id: 'option-2', text: 'Option 2' },
  { id: 'option-3', text: 'Option 3 - a disabled item', disabled: true },
  { id: 'option-4', text: 'Option 4' },
  { id: 'option-5', text: 'Option 5' },
];

export const itemToString = (item: FluidListBoxItem) => item.text;
