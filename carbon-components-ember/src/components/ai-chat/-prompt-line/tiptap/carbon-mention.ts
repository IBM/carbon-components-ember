/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Mention from '@tiptap/extension-mention';
import { Plugin, PluginKey } from '@tiptap/pm/state';
import { isHostOrigin } from './origin-meta.ts';
import {
  registerSuggestionCommand,
  unregisterSuggestionCommand,
} from './active-suggestion.ts';
import { CarbonTokenNodeView } from './token-chip.ts';
import { getTokenHosts } from './token-hosts.ts';
import { dispatchTriggerChange } from './trigger-utils.ts';
import { isEqual } from '../../../-private/list-box/items.ts';

import type { Editor, Range } from '@tiptap/core';
import type { Node as PMNode } from '@tiptap/pm/model';
import type { Transaction } from '@tiptap/pm/state';
import type { SuggestionItem, TriggerSuggestionConfig } from './types.ts';

/**
 * Ported from `@carbon/ai-chat-components`' `tiptap/carbon-mention.ts`.
 * `carbonMention` and `carbonCommand` factories, wrapping
 * `@tiptap/extension-mention` with carbon-specific: chip rendering via
 * `CarbonTokenNodeView`, extra
 * schema attrs (`value`, `data`, `trigger`) layered on `Mention`'s default
 * `id`/`label`, direct `cds-aichat-trigger-change` dispatch from the
 * suggestion-render lifecycle, and `onSelect`/`onRemove` callbacks fired when
 * a token node enters or leaves the doc by a user edit (a pick, undo, redo
 * or delete). Cut from upstream: `mentionSuggestionChar`'s
 * separate schema attr (upstream's own `trigger` attr already carries this,
 * once `showTriggerInChip` resolves it — keeping both was redundant).
 *
 * Each chat supports one mention trigger and one command trigger, because
 * Tiptap resolves extensions by name. `carbonCommand` defaults
 * `showTriggerInChip` to on, `carbonMention` to off — either default can be
 * overridden per-config or per-item (`SuggestionItem.showTriggerInChip`
 * wins when set).
 *
 * Importing this module (directly, or via `build-extensions.ts`) pulls in a
 * real `@tiptap/extension-mention` — do this only from a lazily-loaded
 * module (e.g. behind a dynamic `import()`, the same way `rich-controller.ts`
 * itself is reached), never from `PromptLine.gts` or the components barrel,
 * or Tiptap lands in the main bundle for every consumer.
 */

interface BuildOptions {
  defaultName: 'mention' | 'command';
  defaultPluginKeyName: string;
}

function buildTriggerExtension(
  config: TriggerSuggestionConfig,
  build: BuildOptions,
) {
  const name = build.defaultName;
  const pluginKey = new PluginKey(`${build.defaultPluginKeyName}_${name}`);

  return Mention.extend({
    name,

    addAttributes() {
      const parent = (this.parent?.() ?? {}) as Record<string, unknown>;

      return {
        ...parent,
        value: { default: null },
        // Host custom fields, held in editor state only: they never reach the
        // HTML, where the default rendering would write "[object Object]".
        data: { default: null, renderHTML: () => ({}) },
        trigger: { default: null },
      };
    },

    addNodeView() {
      return ({ node, editor }: { node: PMNode; editor: Editor }) =>
        new CarbonTokenNodeView(
          node,
          attrsToItem(node.attrs),
          getTokenHosts(editor),
        );
    },

    addProseMirrorPlugins() {
      const parentPlugins = this.parent?.() ?? [];
      const { onRemove, onSelect } = config;

      if (!onRemove && !onSelect) {
        return parentPlugins;
      }

      // Fire `onRemove` / `onSelect` once per token node of this type that
      // leaves or enters the doc via a USER edit (a pick, delete, undo or
      // redo). `appendTransaction` records whether the batch was host-origin;
      // the view's `update` runs the diff once the state is applied, so the
      // callbacks never run inside `apply`. Host-origin batches (a
      // controlled `@content` sync, `clearContent()`, `insertContent()`) are
      // skipped.
      let lastBatchIsHost = false;

      const lifecyclePlugin = new Plugin({
        key: new PluginKey(`${name}_lifecycle`),
        appendTransaction(transactions) {
          // A later call gets only what other plugins appended, which counts
          // as host-origin when the transaction it was appended to does.
          lastBatchIsHost = transactions.some((tr) => {
            const root = tr.getMeta('appendedTransaction') as
              Transaction | undefined;

            return isHostOrigin(tr) || (!!root && isHostOrigin(root));
          });

          return null;
        },
        view: () => ({
          update(view, prevState) {
            if (view.state.doc === prevState.doc || lastBatchIsHost) {
              return;
            }

            if (onRemove) {
              for (const item of diffRemovedTokens(
                prevState.doc,
                view.state.doc,
                name,
              )) {
                onRemove(item);
              }
            }

            if (onSelect) {
              for (const item of diffAddedTokens(
                prevState.doc,
                view.state.doc,
                name,
              )) {
                onSelect(item);
              }
            }
          },
        }),
      });

      return [...parentPlugins, lifecyclePlugin];
    },
  }).configure({
    HTMLAttributes: { 'data-token-type': name },
    suggestion: {
      char: config.trigger,
      pluginKey,
      startOfLine: config.triggerPosition === 'start',
      items: ({ query }) => resolveItems(config, query),
      command: ({ editor, range, props }) => {
        const item = props as SuggestionItem;

        editor
          .chain()
          .focus()
          .insertContentAt(range, [
            {
              type: name,
              attrs: {
                id: item.id,
                label: item.label,
                value: item.value ?? item.label,
                trigger: resolveShowTriggerInChip(
                  item,
                  config,
                  build.defaultName === 'command',
                )
                  ? config.trigger
                  : null,
                data: stripPresentationFields(item),
              },
            },
            { type: 'text', text: ' ' },
          ])
          .run();
      },
      render: () => {
        let lastQuery: string | null = null;

        return {
          onStart: (props) => {
            registerSuggestionCommand(props.editor, pluginKey, props.command);
            emitTrigger(props.editor, name, props.query, props.range, () => {
              lastQuery = props.query;
            });
          },
          onUpdate: (props) => {
            registerSuggestionCommand(props.editor, pluginKey, props.command);

            if (props.query === lastQuery) {
              return;
            }

            lastQuery = props.query;
            emitTrigger(props.editor, name, props.query, props.range);
          },
          onExit: (props) => {
            lastQuery = null;
            unregisterSuggestionCommand(props.editor, pluginKey);
            dispatchTriggerChange(props.editor, null, name);
          },
          onKeyDown: () => false,
        };
      },
    },
  });
}

function emitTrigger(
  editor: Editor,
  type: string,
  query: string,
  range: Range,
  postEmit?: () => void,
): void {
  dispatchTriggerChange(editor, { type, query, triggerOffset: range.from });
  postEmit?.();
}

/**
 * Collect the attrs of every node named `name` in `doc`, grouped by id and
 * kept in document order, so chips with the same id stay apart in a diff.
 */
function collectTokenAttrsById(
  doc: PMNode,
  name: string,
): Map<string, Record<string, unknown>[]> {
  const byId = new Map<string, Record<string, unknown>[]>();

  doc.descendants((node) => {
    if (node.type.name !== name) {
      return;
    }

    const attrs = node.attrs as Record<string, unknown>;
    const id = String(attrs['id']);
    const bucket = byId.get(id);

    if (bucket) {
      bucket.push(attrs);
    } else {
      byId.set(id, [attrs]);
    }
  });

  return byId;
}

/** Reconstruct a {@link SuggestionItem} from a token node's attrs. */
function attrsToItem(attrs: Record<string, unknown>): SuggestionItem {
  // `insertContent()` takes a raw node spec, so a host can put a string or an
  // array here; spreading either would yield index keys.
  const raw = attrs['data'];
  const data = (
    raw && typeof raw === 'object' && !Array.isArray(raw) ? raw : {}
  ) as Record<string, unknown>;

  return {
    ...data,
    id: String(attrs['id']),
    label: attrs['label'] as string,
    value: (attrs['value'] ?? undefined) as string | undefined,
  };
}

/** `diffAddedTokens` reversed: the items of the token nodes `after` dropped. */
function diffRemovedTokens(
  before: PMNode,
  after: PMNode,
  name: string,
): SuggestionItem[] {
  return diffAddedTokens(after, before, name);
}

/**
 * The items of the token nodes named `name` that `after` has and `before`
 * doesn't, one per node. A node counts as the same only if all its attrs
 * are, so a token whose data changed is removed and added.
 */
function diffAddedTokens(
  before: PMNode,
  after: PMNode,
  name: string,
): SuggestionItem[] {
  const beforeById = collectTokenAttrsById(before, name);
  const afterById = collectTokenAttrsById(after, name);
  const added: SuggestionItem[] = [];

  for (const [id, afterAttrs] of afterById) {
    const unmatched = [...(beforeById.get(id) ?? [])];

    for (const attrs of afterAttrs) {
      const match = unmatched.findIndex((beforeAttrs) =>
        isEqual(beforeAttrs, attrs),
      );

      if (match === -1) {
        added.push(attrsToItem(attrs));
      } else {
        unmatched.splice(match, 1);
      }
    }
  }

  return added;
}

async function resolveItems(
  config: TriggerSuggestionConfig,
  query: string,
): Promise<SuggestionItem[]> {
  const minQueryLength = config.minQueryLength ?? 0;

  if (query.length < minQueryLength) {
    return [];
  }

  if (typeof config.items === 'function') {
    return Promise.resolve(config.items(query));
  }

  if (!query) {
    return config.items;
  }

  const lower = query.toLowerCase();

  return config.items.filter((item) =>
    item.label.toLowerCase().includes(lower),
  );
}

/**
 * Resolve whether a selected item's chip should be prefixed with the
 * trigger character: the item's own `showTriggerInChip` wins when set, then
 * the config's, then the command/mention default.
 */
export function resolveShowTriggerInChip(
  item: SuggestionItem,
  config: Pick<TriggerSuggestionConfig, 'showTriggerInChip'>,
  isCommand: boolean,
): boolean {
  return item.showTriggerInChip ?? config.showTriggerInChip ?? isCommand;
}

const PRESENTATION_FIELDS = new Set<keyof SuggestionItem>([
  'id',
  'label',
  'value',
  'avatar',
  'description',
  'disabled',
  'showTriggerInChip',
]);

function stripPresentationFields(
  item: SuggestionItem,
): Record<string, unknown> {
  return Object.fromEntries(
    Object.entries(item).filter(
      ([key]) => !PRESENTATION_FIELDS.has(key as keyof SuggestionItem),
    ),
  );
}

export function carbonMention(config: TriggerSuggestionConfig) {
  return buildTriggerExtension(config, {
    defaultName: 'mention',
    defaultPluginKeyName: 'carbonMentionSuggestion',
  });
}

export function carbonCommand(config: TriggerSuggestionConfig) {
  return buildTriggerExtension(config, {
    defaultName: 'command',
    defaultPluginKeyName: 'carbonCommandSuggestion',
  });
}
