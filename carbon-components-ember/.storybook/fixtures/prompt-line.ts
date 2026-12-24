import Book from '../../src/components/icons/book.ts';
import ChartLine from '../../src/components/icons/chart-line.ts';
import DataBase from '../../src/components/icons/data-base.ts';
import Help from '../../src/components/icons/help.ts';
import Language from '../../src/components/icons/language.ts';
import Person from '../../src/components/icons/person.ts';

import type { SuggestionItem } from '../../src/components/ai-chat/-prompt-line/tiptap/types.ts';

export const MENTION_ITEMS: SuggestionItem[] = [
  {
    id: 'u1',
    label: 'Jane Smith',
    description: 'Design Lead',
    avatar: Person,
  },
  {
    id: 'u2',
    label: 'Bob Chen',
    description: 'Frontend Engineer',
    avatar: Book,
  },
  {
    id: 'u3',
    label: 'Alice Park',
    description: 'Product Manager',
    avatar: ChartLine,
  },
  {
    id: 'u4',
    label: 'Carlos Rivera',
    description: 'Backend Engineer',
    avatar: DataBase,
  },
  {
    id: 'u5',
    label: 'Dana Williams',
    description: 'QA Engineer',
    avatar: Help,
  },
];

export const COMMAND_ITEMS: SuggestionItem[] = [
  {
    id: 'summarize',
    label: 'summarize',
    description: 'Summarize the conversation',
    avatar: Book,
  },
  {
    id: 'translate',
    label: 'translate',
    description: 'Translate to another language',
    avatar: Language,
  },
  {
    id: 'clear',
    label: 'clear',
    description: 'Clear the conversation',
    avatar: DataBase,
  },
  {
    id: 'help',
    label: 'help',
    description: 'Show available commands',
    avatar: Help,
  },
];

export function filterItems(items: SuggestionItem[], query: string) {
  if (!query) {
    return items;
  }

  const lower = query.toLowerCase();

  return items.filter((item) => item.label.toLowerCase().includes(lower));
}
