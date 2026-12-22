import type { CitationWithRanges } from '../../src/components/ai-chat/conversational-search-shell.gts';

// Upstream's `conversational-search/__stories__/story-data.js`.

export const citedAnswer =
  'Carbon provides reusable components, design tokens, and accessibility guidance for building consistent products.';

export interface StoryCitation extends CitationWithRanges {
  title: string;
  text: string;
  url?: string;
}

// Ranges index into `citedAnswer`.
export const citations: StoryCitation[] = [
  {
    title: 'Carbon components',
    text: 'Carbon offers a library of reusable components built to the design system.',
    url: 'https://carbondesignsystem.com/components/overview/components/',
    ranges: [{ start: 16, end: 35 }],
  },
  {
    title: 'Design tokens',
    text: 'Tokens store the color, type, and spacing values that every Carbon component uses. Change a token, and every component that reads it follows. Themes swap token values so the same components render in light and dark modes without code changes. Use tokens instead of hard-coded values to keep your product in step with Carbon.',
    ranges: [{ start: 37, end: 50 }],
  },
  {
    title: 'Accessibility',
    text: 'Carbon components meet WCAG 2.1 AA.',
    ranges: [{ start: 56, end: 78 }],
  },
];

export const markdownBody =
  'Tokens store **color**, **type**, and **spacing** values.\n\n- Themes swap token values.\n- Components read tokens.';
