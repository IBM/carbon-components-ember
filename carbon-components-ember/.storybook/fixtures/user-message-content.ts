import type { JSONContent } from '@tiptap/core';

/** Text only. A document without chips or custom nodes renders as markdown. */
export const textContent: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        { type: 'text', text: 'Please **review** the draft and send notes' },
      ],
    },
  ],
};

/** Text with a mention chip. Without a `node` block it shows the chip. */
export const chipContent: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [
        { type: 'text', text: 'Ask ' },
        {
          type: 'mention',
          attrs: { id: 'u1', label: 'Jane Smith', value: 'Jane Smith' },
        },
        { type: 'text', text: ' to **review** the draft by Friday' },
      ],
    },
  ],
};

/** A host-owned `tileChip` block node, the second block of the document (path `1`). */
export const tileChip = {
  label: 'Summarize thread',
  description: 'Condense the current conversation into a short recap.',
};

export const customNodeContent: JSONContent = {
  type: 'doc',
  content: [
    {
      type: 'paragraph',
      content: [{ type: 'text', text: 'Run this action:' }],
    },
    { type: 'tileChip', attrs: { ...tileChip } },
  ],
};
