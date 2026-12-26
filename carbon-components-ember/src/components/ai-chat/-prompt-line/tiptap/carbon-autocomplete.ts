/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { Extension } from '@tiptap/core';
import { PluginKey } from '@tiptap/pm/state';
import Suggestion from '@tiptap/suggestion';
import {
  registerSuggestionCommand,
  unregisterSuggestionCommand,
} from './active-suggestion.ts';
import { getRawText } from '../text-utils.ts';
import { dispatchTriggerChange } from './trigger-utils.ts';

import type { JSONContent, Range } from '@tiptap/core';
import type { Node as ProseMirrorNode } from '@tiptap/pm/model';
import type { AutocompleteConfig, SuggestionItem } from './types.ts';
import type { SuggestionProps } from '@tiptap/suggestion';

/**
 * Ported from `@carbon/ai-chat-components`' `tiptap/carbon-autocomplete.ts`.
 * Its query gives a chip its text, where upstream's has `\0`, and a selection
 * keeps the chips before it, where upstream's turns them into text. Wraps
 * `@tiptap/suggestion` directly (no `Mention` node) — selection inserts plain
 * text rather than a schema node. Activates whenever the input has any
 * non-empty trailing word.
 */

/**
 * A trigger character that autocomplete stands down for, so a co-installed
 * mention or command picker wins while its trigger is active.
 */
export interface ExcludedTrigger {
  /** The character to stand down for, e.g. `"@"` or `"/"`. */
  char: string;
  /** `'anywhere'` stands down for any word starting with it; `'start'` only at the start of the line. */
  position: 'anywhere' | 'start';
}

/**
 * Takes upstream's list of triggers to stand down for. `onSelect` is called
 * with the item `selectSuggestion()` inserts, which upstream's list does.
 */
export function carbonAutocomplete(
  excludeTriggers: ExcludedTrigger[] = [],
  { onSelect }: Pick<AutocompleteConfig, 'onSelect'> = {},
): Extension {
  const pluginKey = new PluginKey('carbonAutocompleteSuggestion');

  return Extension.create({
    name: 'carbonAutocomplete',

    addProseMirrorPlugins() {
      const editor = this.editor;
      let lastQuery: string | null = null;

      return [
        Suggestion<SuggestionItem>({
          editor,
          char: '',
          pluginKey,
          allowedPrefixes: null,
          findSuggestionMatch: ({ $position }) => {
            const text = $position.parent.textBetween(
              0,
              $position.parentOffset,
              '\n',
              '\0',
            );

            if (!text || text.length === 0) {
              return null;
            }

            // Stand down for an excluded trigger when it starts the trailing word.
            const trailing = /\S+$/.exec(text);

            if (trailing) {
              const trailingWord = trailing[0];

              for (const excluded of excludeTriggers) {
                if (!trailingWord.startsWith(excluded.char)) {
                  continue;
                }

                if (excluded.position === 'anywhere') {
                  return null;
                }

                if (text === trailingWord) {
                  return null;
                }
              }
            }

            // The whole paragraph is the query, so spaces are included. A chip
            // in it is its text, where upstream passes on textBetween's `\0`.
            const query = getRawText(
              $position.parent
                .cut(0, $position.parentOffset)
                .toJSON() as JSONContent,
            );

            return {
              range: {
                from: $position.start(),
                to: $position.start() + $position.parentOffset,
              },
              query,
              text: query,
            };
          },
          command: ({ editor: ed, range, props }) => {
            const item = props as SuggestionItem;
            const insert = afterChips(
              ed.state.doc,
              range,
              item.value ?? item.label,
            );
            const chain = ed.chain().focus();

            // ProseMirror rejects an empty text node.
            if (insert.text) {
              chain.insertContentAt(insert.range, [
                { type: 'text', text: insert.text },
              ]);
            } else {
              chain.deleteRange(insert.range);
            }

            chain.run();
            onSelect?.(item);
          },
          render: () => {
            // Any text is its query, so it mustn't hold a send back.
            const register = (props: SuggestionProps<SuggestionItem>) =>
              registerSuggestionCommand(
                props.editor,
                pluginKey,
                props.command,
                { holdsSend: false },
              );

            return {
              onStart: (props) => {
                register(props);
                lastQuery = props.query;
                dispatchTriggerChange(props.editor, {
                  type: 'autocomplete',
                  query: props.query,
                  triggerOffset: props.range.from,
                });
              },
              onUpdate: (props) => {
                register(props);

                if (props.query === lastQuery) {
                  return;
                }

                lastQuery = props.query;
                dispatchTriggerChange(props.editor, {
                  type: 'autocomplete',
                  query: props.query,
                  triggerOffset: props.range.from,
                });
              },
              onExit: (props) => {
                lastQuery = null;
                unregisterSuggestionCommand(props.editor, pluginKey);
                dispatchTriggerChange(props.editor, null, 'autocomplete');
              },
              onKeyDown: () => false,
            };
          },
        }),
      ];
    },
  });
}

/**
 * Where a suggestion goes so the chips before the cursor stay: over the text
 * after the last one. A suggestion that completes the whole query, chips'
 * text included (in any case), gives only what follows them. Chips are the
 * nodes `getRawText` gives the text of, so a hard break isn't one.
 */
function afterChips(
  doc: ProseMirrorNode,
  range: Range,
  text: string,
): { range: Range; text: string } {
  let chipEnd = range.from;

  doc.nodesBetween(range.from, range.to, (node, pos) => {
    if (!node.isText && isChip(node)) {
      chipEnd = pos + node.nodeSize;
    }
  });

  if (chipEnd === range.from) {
    return { range, text };
  }

  const before = getRawText(
    doc
      .resolve(range.from)
      .parent.cut(0, chipEnd - range.from)
      .toJSON() as JSONContent,
  );

  // Lowercasing can change a string's length, so compare the same length.
  if (text.slice(0, before.length).toLowerCase() === before.toLowerCase()) {
    return {
      range: { from: chipEnd, to: range.to },
      text: text.slice(before.length),
    };
  }

  // Keep the space between the chip and the text it replaces. A hard break
  // takes a position, so it needs a character here.
  const space = doc.textBetween(chipEnd, range.to, '\n', '\n').search(/\S|$/);

  return { range: { from: chipEnd + space, to: range.to }, text };
}

function isChip(node: ProseMirrorNode): boolean {
  const { value, label } = node.attrs as Record<string, unknown>;

  return typeof value === 'string' || typeof label === 'string';
}
