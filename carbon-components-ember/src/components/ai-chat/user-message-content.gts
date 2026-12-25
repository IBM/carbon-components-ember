/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { cached } from '@glimmer/tracking';
import { trustHTML } from '@ember/template';
import { modifier } from 'ember-modifier';
import { MarkdownLinks } from './-markdown-links.ts';
import {
  InlineMarkdownError,
  renderInlineMarkdown,
} from './-markdown-render.ts';
import {
  tokenChipText,
  tokenRawValue,
} from './-prompt-line/tiptap/token-chip.ts';
import { splitRunBreaks } from './-split-run-breaks.ts';
import Markdown from './markdown.gts';
import './user-message-content.scss';

import type { TOC } from '@ember/component/template-only';
import type { TrustedHTML } from '@ember/template';
import type { WithBoundArgs } from '@glint/template';
import type { JSONContent } from '@tiptap/core';
import type { MarkdownInlineResult } from './-markdown-render.ts';
import type { TokenChipAttrs } from './-prompt-line/tiptap/token-chip.ts';
import type { MarkdownSignature } from './markdown.gts';

/** Node types that carry only text, so the whole document is plain markdown. */
const TEXTUAL_NODE_TYPES = new Set(['doc', 'paragraph', 'text', 'hardBreak']);

/** Node types drawn as chips by default. */
const CHIP_NODE_TYPES = new Set(['mention', 'command']);

type NodeAttrs = NonNullable<JSONContent['attrs']>;

interface NodeView {
  path: string;
  type: string;
  attrs: NodeAttrs;
  isChip: boolean;
  text: string;
  rawValue: string;
}

interface RunView {
  leading: unknown[];
  html?: TrustedHTML;
  links?: MarkdownInlineResult['links'];
  /** The run as text, when it can't render inline. */
  plain?: string;
  trailing: unknown[];
}

interface Part {
  /** The path of its first inline node, which keys it, as upstream's slot names do. */
  key: string;
  run?: RunView;
  node?: NodeView;
}

interface Block {
  parts?: Part[];
  node?: NodeView;
}

// eslint-disable-next-line ember/template-require-splattributes -- renders a node's text, with no element of its own
const NodeFallback: TOC<{ Args: { node: NodeView } }> = <template>
  {{~#if @node.isChip~}}
    <span
      class="cds-aichat--token"
      contenteditable="false"
      data-token-type={{@node.type}}
      data-token-context="historical"
      data-raw-value={{@node.rawValue}}
    ><span>{{@node.text}}</span></span>
  {{~else~}}
    {{@node.text}}
  {{~/if~}}
</template>;

const applyLinks = modifier(
  (element: HTMLElement, [links]: [RunView['links']]) => {
    if (links) {
      new MarkdownLinks().apply(element, links);
    }
  },
);

export interface UserMessageContentSignature {
  Element: HTMLDivElement;
  Args: {
    /** The sent user message to render, as a document of text and other nodes. */
    content?: JSONContent;
    /**
     * Changes how the text's links, images and task list checkboxes render, as
     * `Markdown`'s. Upstream's `table` and `codeBlock` are the blocks of the
     * same names.
     */
    customRenderers?: MarkdownSignature['Args']['customRenderers'];
    /**
     * markdown-it plugins for the text, as `Markdown`'s. Keep the same array
     * between renders: a new one makes a new markdown-it instance.
     */
    markdownItPlugins?: MarkdownSignature['Args']['markdownItPlugins'];
  };
  Blocks: {
    /** Renders each table of a document with only text, as `Markdown`'s. */
    table: MarkdownSignature['Blocks']['table'];
    /** Renders each code block of a document with only text, as `Markdown`'s. */
    codeBlock: MarkdownSignature['Blocks']['codeBlock'];
    /**
     * Content for a node that isn't text, such as a mention, command or
     * host-owned custom node, in document order. `path` is the node's place:
     * `${blockIndex}` for a block node, `${paragraphIndex}.${inlineIndex}`
     * for an inline one. Yield `Default` for the node's fallback, a chip for
     * a `mention` or `command` and its `label` or `value` for any other.
     * Without the block every node shows its fallback. An inline node's
     * content sits in a paragraph, so it must be phrasing content (a `span`,
     * not a `div` or a `Tile`); only a block node, whose path has no dot,
     * can hold block content.
     */
    node: [
      node: {
        path: string;
        type: string;
        attrs: NodeAttrs;
        Default: WithBoundArgs<typeof NodeFallback, 'node'>;
      },
    ];
  };
}

/**
 * Renders a sent user message, which may include text, chips and host-owned
 * custom nodes. It fills the default block of a `MessageItemShell`.
 *
 * A document with only text renders through `Markdown`. A document with chips
 * or custom nodes renders each paragraph inline, so text and chips share one
 * wrapping line. HTML in the text shows as escaped source, and what the
 * markdown renders is sanitized.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-user-message-content`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/user-message-content).
 */
export default class UserMessageContent extends Component<UserMessageContentSignature> {
  @cached
  get isPureText() {
    return this.args.content ? isPureTextualDoc(this.args.content) : false;
  }

  get markdown() {
    return this.args.content ? flattenTextualDoc(this.args.content) : '';
  }

  // The template keys blocks and parts by their place, so new text keeps a
  // node's content, as upstream's slots keep theirs.
  @cached
  get blocks(): Block[] {
    return (this.args.content?.content ?? []).map((block, blockIndex) =>
      block.type === 'paragraph'
        ? { parts: this.#paragraphParts(block, blockIndex) }
        : { node: nodeView(block, `${blockIndex}`) },
    );
  }

  #paragraphParts(paragraph: JSONContent, blockIndex: number): Part[] {
    const parts: Part[] = [];
    let run = '';
    let runKey = '';

    const flush = (isLast: boolean) => {
      if (run) {
        parts.push({
          key: runKey,
          run: this.#runView(run, parts.length === 0, isLast),
        });
        run = '';
      }
    };

    (paragraph.content ?? []).forEach((node, inlineIndex) => {
      const path = `${blockIndex}.${inlineIndex}`;

      if (node.type === 'text' && typeof node.text === 'string') {
        runKey = run ? runKey : path;
        run += node.text;
      } else if (node.type === 'hardBreak') {
        runKey = run ? runKey : path;
        run += '\n';
      } else {
        flush(false);
        parts.push({ key: path, node: nodeView(node, path) });
      }
    });
    flush(true);

    return parts;
  }

  // The inline renderer drops newlines at the edge of a run, so they come back as breaks.
  #runView(run: string, isFirst: boolean, isLast: boolean): RunView {
    const { leading, body, trailing } = splitRunBreaks(run, isFirst, isLast);

    const view: RunView = {
      leading: Array.from(leading),
      trailing: Array.from(trailing),
    };

    if (body) {
      // A run the renderer rejects, such as one that reads as a heading, shows
      // as plain text so none of it is lost.
      try {
        const { html, links } = renderInlineMarkdown(body, {
          removeHTML: true,
          plugins: this.args.markdownItPlugins,
          customRenderers: this.args.customRenderers,
        });

        view.html = trustHTML(html);
        view.links = links;
      } catch (error) {
        if (!(error instanceof InlineMarkdownError)) {
          throw error;
        }

        view.plain = body;
      }
    }

    return view;
  }

  <template>
    {{#if @content}}
      <div
        class="cds-aichat-user-message-content"
        ...attributes
      >{{~! no whitespace around the text wrapper ~}}<div
          class="cds-aichat-user-message-content__text"
        >
          <div role="heading" aria-level="2">
            {{~#if this.isPureText~}}
              {{~#if (has-block "codeBlock")~}}
                <Markdown
                  @markdown={{this.markdown}}
                  @removeHTML={{true}}
                  @markdownItPlugins={{@markdownItPlugins}}
                  @customRenderers={{@customRenderers}}
                >
                  <:table as |table Default|>
                    {{~#if (has-block "table")~}}
                      {{~yield table Default to="table"~}}
                    {{~else~}}
                      <Default />
                    {{~/if~}}
                  </:table>
                  <:codeBlock as |codeBlock Default|>
                    {{~yield codeBlock Default to="codeBlock"~}}
                  </:codeBlock>
                </Markdown>
              {{~else~}}
                {{~! Without a "codeBlock" block, so a plugin's "fence" rule applies. ~}}
                <Markdown
                  @markdown={{this.markdown}}
                  @removeHTML={{true}}
                  @markdownItPlugins={{@markdownItPlugins}}
                  @customRenderers={{@customRenderers}}
                >
                  <:table as |table Default|>
                    {{~#if (has-block "table")~}}
                      {{~yield table Default to="table"~}}
                    {{~else~}}
                      <Default />
                    {{~/if~}}
                  </:table>
                </Markdown>
              {{~/if~}}
            {{~else~}}
              <div class="cds-aichat-user-message-content__content">
                {{#each this.blocks key="@index" as |block|}}
                  {{#if block.parts}}
                    <p>
                      {{~#each block.parts key="key" as |part|~}}
                        {{~#if part.run~}}
                          {{~#each part.run.leading key="@index"}}<br
                            />{{/each~}}
                          {{~#if part.run.html~}}
                            <span
                              class="cds-aichat-inline-markdown"
                              {{applyLinks part.run.links}}
                            >{{~part.run.html~}}</span>
                          {{~else if part.run.plain~}}
                            <span
                              class="cds-aichat-user-message-content__plain"
                            >{{~part.run.plain~}}</span>
                          {{~/if~}}
                          {{~#each part.run.trailing key="@index"}}<br
                            />{{/each~}}
                        {{~else if part.node~}}
                          {{~#if (has-block "node")~}}
                            {{~yield
                              (hash
                                path=part.node.path
                                type=part.node.type
                                attrs=part.node.attrs
                                Default=(component NodeFallback node=part.node)
                              )
                              to="node"
                            ~}}
                          {{~else~}}
                            <NodeFallback @node={{part.node}} />
                          {{~/if~}}
                        {{~/if~}}
                      {{~/each~}}
                    </p>
                  {{else if block.node}}
                    <div class="cds-aichat-user-message-content__block">
                      {{#if (has-block "node")}}
                        {{yield
                          (hash
                            path=block.node.path
                            type=block.node.type
                            attrs=block.node.attrs
                            Default=(component NodeFallback node=block.node)
                          )
                          to="node"
                        }}
                      {{else}}
                        <NodeFallback @node={{block.node}} />
                      {{/if}}
                    </div>
                  {{/if}}
                {{/each}}
              </div>
            {{~/if~}}
          </div>
        </div>{{~! ~}}
      </div>
    {{/if}}
  </template>
}

function nodeView(node: JSONContent, path: string): NodeView {
  const attrs = node.attrs ?? {};
  const type = node.type ?? '';
  const isChip = CHIP_NODE_TYPES.has(type);

  return {
    path,
    type,
    attrs,
    isChip,
    text: isChip
      ? tokenChipText(attrs as TokenChipAttrs)
      : String(attrs['label'] ?? attrs['value'] ?? ''),
    rawValue: tokenRawValue(attrs as TokenChipAttrs),
  };
}

function isPureTextualDoc(content: JSONContent): boolean {
  const stack: JSONContent[] = [content];

  while (stack.length) {
    const node = stack.pop()!;

    if (node.type && !TEXTUAL_NODE_TYPES.has(node.type)) {
      return false;
    }

    stack.push(...(node.content ?? []));
  }

  return true;
}

function flattenTextualDoc(content: JSONContent): string {
  const lines: string[] = [];

  for (const block of content.content ?? []) {
    if (block.type === 'paragraph') {
      lines.push(joinTextualInline(block.content ?? []));
    } else if (block.type === 'text' && block.text) {
      lines.push(block.text);
    }
  }

  return lines.join('\n\n');
}

function joinTextualInline(nodes: JSONContent[]): string {
  let out = '';

  for (const node of nodes) {
    if (node.type === 'hardBreak') {
      out += '\n';
    } else if (node.type === 'text' && typeof node.text === 'string') {
      out += node.text;
    }
  }

  return out;
}
