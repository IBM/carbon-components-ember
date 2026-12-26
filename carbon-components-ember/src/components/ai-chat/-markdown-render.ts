/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

// The parse-then-sanitize pipeline behind `markdown.gts`. Ported from
// @carbon/ai-chat-components' markdown-it setup
// (src/components/markdown/src/markdown-token-tree.ts's `createMarkdownIt`)
// but collapsed to a single `markdown-it .render()` call producing a plain
// HTML string, rather than upstream's token-tree diff + Lit `TemplateResult`
// renderer. Its `customRenderers` types are upstream's
// (markdown-renderer-types.ts).

import MarkdownIt from 'markdown-it';
import DOMPurify from 'dompurify';
import { markdownItAttrs } from './-markdown-it-attrs.ts';
import { markdownItHighlight } from './-markdown-it-highlight.ts';
import { markdownItTaskLists } from './-markdown-it-task-lists.ts';

import type {
  PluginSimple,
  PluginWithOptions,
  PluginWithParams,
  StateCore,
  Token,
} from 'markdown-it';

// DOMPurify removes `annotation`, which holds a formula's source (a math
// plugin's TeX): drop its text with it, rather than show it beside the
// formula. A `<style>` element would style the whole page.
const SANITIZE_OPTIONS = {
  ADD_ATTR: ['target'],
  FORBID_TAGS: ['style'],
  ADD_FORBID_CONTENTS: ['annotation'],
};

let purifier: ReturnType<typeof DOMPurify> | undefined;

// Our own instance, made on first use (there is no `window` when a module
// loads on the server), so its hook never reaches the shared DOMPurify. As
// upstream's sanitizer does, it keeps `target` only as `_blank`, and it
// removes `opener` from `rel`, so a link can't give the page it opens a
// `window.opener`.
function sanitize(html: string): string {
  if (!purifier) {
    purifier = DOMPurify(window);
    purifier.addHook('afterSanitizeAttributes', (node) => {
      if (
        node.hasAttribute('target') &&
        node.getAttribute('target') !== '_blank'
      ) {
        node.removeAttribute('target');
      }

      const rel = node.getAttribute('rel');

      if (rel !== null) {
        const kept = rel
          .split(/\s+/)
          .filter((keyword) => keyword && keyword.toLowerCase() !== 'opener');

        if (kept.length > 0) {
          node.setAttribute('rel', kept.join(' '));
        } else {
          node.removeAttribute('rel');
        }
      }
    });
  }

  return purifier.sanitize(html, SANITIZE_OPTIONS);
}

/**
 * A markdown-it plugin, or a plugin with the options or parameters
 * `MarkdownIt.use` passes it: `[plugin, options]`.
 */
export type MarkdownItPlugin =
  | PluginSimple
  | [PluginWithOptions<unknown>, unknown]
  | [PluginWithParams, ...unknown[]];

/** A table cell, as the `table` block gets it. */
export interface TableCellData {
  /** Plain text of the cell, with markdown syntax stripped. */
  text: string;
  /**
   * The cell's inline markdown-it tokens, or `null` when the cell is plain
   * text: the links, code spans and emphasis that `text` drops.
   */
  tokens: Token[] | null;
}

/** A markdown table, for rendering in place of the default one. */
export interface MarkdownRendererTableData {
  /** The header row's cells, in column order. */
  headers: TableCellData[];
  /** The body rows, each an array of cells in column order. */
  rows: TableCellData[][];
  /** Whether `@streaming` is on. */
  isStreaming: boolean;
  /**
   * Whether the table ends the content while streaming, so the next chunk
   * may still add rows: show a loading state.
   */
  isLoading: boolean;
}

/** What the `table` block yields. */
export interface MarkdownRendererTableArgs extends MarkdownRendererTableData {
  /** The table's `table_open` token. */
  token: Readonly<Token>;
  /**
   * Unique on the page, and the same across renders, streamed chunks
   * included, while the table starts on the same line. Treat it as opaque.
   */
  slotName: string;
}

/** A fenced code block, for rendering in place of the default one. */
export interface MarkdownRendererCodeBlockData {
  /** The language from the fence's info string, or `''`. */
  language: string;
  /** The code in the fence, which may be incomplete while streaming. */
  code: string;
  /** Whether `@streaming` is on. */
  isStreaming: boolean;
}

/** What the `codeBlock` block yields. */
export interface MarkdownRendererCodeBlockArgs extends MarkdownRendererCodeBlockData {
  /** The code block's `fence` token. */
  token: Readonly<Token>;
  /** As the table's `slotName`. */
  slotName: string;
}

/** What a `link` renderer gets. */
export interface MarkdownRendererLinkArgs {
  /** The link's `href`, which may be a linkified bare URL. */
  href: string;
  /** The link's `title`, when it has one. */
  title?: string;
  /** The plain text of the link's content, which renders regardless. */
  text: string;
  /** The link's attributes as the markdown sets them, before sanitizing. */
  attributes: Record<string, string>;
  /** The link's `link_open` token. */
  token: Readonly<Token>;
}

/**
 * What a `link` renderer returns. A field left out keeps the default, and
 * `null` keeps them all.
 */
export interface MarkdownRendererLinkResult {
  /** Replaces the `href`. */
  href?: string;
  /** Replaces the default `_blank` target, as with `_self`. */
  target?: string;
  /** Replaces the `rel`. */
  rel?: string;
  /** Merged over the link's attributes, and sanitized. */
  attributes?: Record<string, string>;
  /**
   * Listens for the link's clicks. Call `event.preventDefault()` to stop the
   * browser navigating.
   */
  onClick?: (event: MouseEvent) => void;
}

/** What an `image` renderer gets. */
export interface MarkdownRendererImageArgs {
  /** The image's `src`. */
  src: string;
  /** The image's alternative text, when it has some. */
  alt?: string;
  /** The image's `title`, when it has one. */
  title?: string;
  /**
   * The image's attributes as the markdown sets them, `alt` included, before
   * sanitizing.
   */
  attributes: Record<string, string>;
  /** The image's `image` token. */
  token: Readonly<Token>;
}

/**
 * What an `image` renderer returns. A field left out keeps the default, and
 * `null` keeps them all.
 */
export interface MarkdownRendererImageResult {
  /** Replaces the `src`. */
  src?: string;
  /** Merged over the image's attributes, and sanitized. */
  attributes?: Record<string, string>;
}

/** A task list item, as `getChecked` gets it. */
export interface MarkdownRendererChecklistItemArgs {
  /**
   * The item's line in the source, which stays the same while the lines
   * before it don't change.
   */
  id: string;
  /** The item's text. */
  label: string;
  /** Whether the markdown checks it (`[x]`). */
  checked: boolean;
  /** The checkbox's `task_checkbox_open` token. */
  token: Readonly<Token>;
}

/** What `onToggle` gets when the user checks or unchecks an item. */
export interface MarkdownRendererChecklistToggleArgs {
  /** As the item's `id`. */
  id: string;
  /** The item's text. */
  label: string;
  /** Whether it's checked now. */
  checked: boolean;
}

/** Makes task list checkboxes something the user can check. */
export interface MarkdownRendererChecklist {
  /** Called when the user checks or unchecks an item. */
  onToggle: (args: MarkdownRendererChecklistToggleArgs) => void;
  /**
   * Says whether an item is checked on each render: `undefined` keeps what
   * the user made it, or else what the markdown says.
   */
  getChecked?: (args: MarkdownRendererChecklistItemArgs) => boolean | undefined;
}

/**
 * Changes how links, images and task list checkboxes render, as upstream's
 * `customRenderers`. Tables and code blocks take the `table` and `codeBlock`
 * blocks instead.
 */
export interface MarkdownCustomRenderers {
  /** Changes a link's attributes. The link and its content still render. */
  link?: (args: MarkdownRendererLinkArgs) => MarkdownRendererLinkResult | null;
  /** Changes an image's attributes. */
  image?: (
    args: MarkdownRendererImageArgs,
  ) => MarkdownRendererImageResult | null;
  /** Lets the user check task list items. */
  checklist?: MarkdownRendererChecklist;
}

/** A table or code block that a component or a block renders. */
export type MarkdownSlot =
  | { kind: 'table'; slotName: string; data: MarkdownRendererTableArgs }
  | {
      kind: 'codeBlock';
      slotName: string;
      data: MarkdownRendererCodeBlockArgs;
    };

/** What a link renderer returned that sanitizing would drop. */
export interface MarkdownLinkOverride {
  target?: string;
  onClick?: (event: MouseEvent) => void;
}

export interface MarkdownRenderOptions {
  removeHTML: boolean;
  plugins?: MarkdownItPlugin[] | undefined;
  customRenderers?: MarkdownCustomRenderers | undefined;
  streaming?: boolean | undefined;
  /** The slots' names start with it. */
  slotPrefix: string;
  /**
   * Whether a block renders the code blocks, which then wins over a plugin's
   * `fence` rule.
   */
  hasCodeBlock?: boolean;
}

/** A line of markdown, as in a table's cell. */
export interface MarkdownInlineResult {
  /** The sanitized HTML. */
  html: string;
  /** As `MarkdownRenderResult`'s. */
  links: Map<string, MarkdownLinkOverride>;
}

export interface MarkdownRenderResult {
  /** The sanitized HTML. */
  html: string;
  /**
   * Random for each render, so markdown can't claim a slot or a link
   * override: `data-cds-aichat-slot` and `data-cds-aichat-link` start with it.
   */
  key: string;
  slots: MarkdownSlot[];
  links: Map<string, MarkdownLinkOverride>;
  /** The ids of the task list items `getChecked` decided. */
  decided: Set<string>;
  /** Renders a table cell's tokens as the rest of the markdown is. */
  renderInline: (tokens: readonly Token[]) => MarkdownInlineResult;
}

interface RenderEnv {
  key?: string;
  customRenderers?: MarkdownCustomRenderers | undefined;
  streaming?: boolean | undefined;
  slotPrefix?: string;
  hasCodeBlock?: boolean | undefined;
  slots?: MarkdownSlot[];
  links?: Map<string, MarkdownLinkOverride>;
  decided?: Set<string>;
}

type RenderRule = NonNullable<MarkdownIt['renderer']['rules'][string]>;

// The text a reader sees in inline tokens, with a line break as `breakText`.
function plainText(tokens: readonly Token[], breakText = ' '): string {
  return tokens
    .map((token) => {
      switch (token.type) {
        case 'text':
        case 'code_inline':
          return token.content;
        case 'softbreak':
        case 'hardbreak':
          return breakText;
        default:
          return token.children ? plainText(token.children, breakText) : '';
      }
    })
    .join('');
}

// The text between an inline opening token and its closing one.
function textUntil(tokens: Token[], index: number, closeType: string): string {
  const level = tokens[index]!.level;
  let end = index + 1;

  while (
    end < tokens.length &&
    !(tokens[end]!.type === closeType && tokens[end]!.level === level)
  ) {
    end++;
  }

  return plainText(tokens.slice(index + 1, end));
}

function tableData(tokens: Token[], start: number, end: number) {
  const headers: TableCellData[] = [];
  const rows: TableCellData[][] = [];
  let row: TableCellData[] = [];
  let inHead = false;

  for (let index = start; index <= end; index++) {
    const token = tokens[index]!;

    switch (token.type) {
      case 'thead_open':
        inHead = true;
        break;
      case 'thead_close':
        inHead = false;
        break;
      case 'tr_open':
        row = [];
        break;
      case 'tr_close':
        if (!inHead) {
          rows.push(row);
        }

        break;
      case 'th_open':
      case 'td_open':
        (inHead ? headers : row).push({ text: '', tokens: null });
        break;
      case 'inline': {
        const cells = inHead ? headers : row;
        const children = token.children ?? [];

        cells[cells.length - 1] = {
          // As upstream's, a break in a cell stays one.
          text: plainText(children, '\n'),
          tokens: children.some((child) => child.type !== 'text')
            ? children
            : null,
        };
        break;
      }
    }
  }

  return { headers, rows };
}

function slotToken(state: StateCore, name: string): Token {
  const token = new state.Token('cds_aichat_slot', 'div', 0);

  token.block = true;
  token.meta = { name };

  return token;
}

// Replaces each table and fenced code block with a slot. As upstream's, a
// plugin's `fence` rule renders the code blocks, unless a block does.
function renderSlots(state: StateCore, hasPluginFence: boolean): void {
  const env = state.env as RenderEnv;
  const { slotPrefix } = env;

  if (slotPrefix === undefined) {
    return;
  }

  const hasCodeSlots = Boolean(env.hasCodeBlock) || !hasPluginFence;
  const { tokens } = state;
  const slots: MarkdownSlot[] = [];
  const result: Token[] = [];
  const isStreaming = !!env.streaming;

  for (let index = 0; index < tokens.length; index++) {
    const token = tokens[index]!;
    // A token a plugin made may have no line.
    const line = token.map ? token.map[0] : `i${index}`;

    if (token.type === 'table_open') {
      let end = index;

      while (end < tokens.length - 1 && tokens[end]!.type !== 'table_close') {
        end++;
      }

      const slotName = `${slotPrefix}-table-${line}`;

      slots.push({
        kind: 'table',
        slotName,
        data: {
          ...tableData(tokens, index, end),
          isStreaming,
          // Upstream's checks that the table is its parent's last child; this
          // checks that it ends the content, so a table in a quote that more
          // content follows is done.
          isLoading:
            isStreaming &&
            tokens.slice(end + 1).every((after) => after.nesting === -1),
          token,
          slotName,
        },
      });
      result.push(slotToken(state, `${env.key}:${slotName}`));
      index = end;
    } else if (token.type === 'fence' && hasCodeSlots) {
      const slotName = `${slotPrefix}-codeBlock-${line}`;

      slots.push({
        kind: 'codeBlock',
        slotName,
        data: {
          language: token.info.trim().split(/\s+/)[0] ?? '',
          code: token.content,
          isStreaming,
          token,
          slotName,
        },
      });
      result.push(slotToken(state, `${env.key}:${slotName}`));
    } else {
      result.push(token);
    }
  }

  state.tokens = result;
  env.slots = slots;
}

// A copy, as rendering a link or an image sets its attributes.
function copyToken(token: Token): Token {
  const copy = Object.create(Object.getPrototypeOf(token) as object) as Token;

  return Object.assign(copy, token, {
    attrs: token.attrs?.map((attribute) => [...attribute]) ?? null,
  });
}

function attributesOf(token: Token): Record<string, string> {
  return Object.fromEntries(token.attrs ?? []);
}

function createMarkdownIt(
  html: boolean,
  plugins: readonly MarkdownItPlugin[],
): MarkdownIt {
  const md = new MarkdownIt('commonmark', {
    html,
    breaks: true,
    linkify: true,
  })
    .enable('table')
    .enable('strikethrough')
    .enable('linkify')
    .use(markdownItAttrs)
    .use(markdownItHighlight)
    .use(markdownItTaskLists);
  const defaultFence = md.renderer.rules.fence;

  // As upstream's, after the built-in plugins.
  for (const plugin of plugins) {
    if (Array.isArray(plugin)) {
      const [use, ...params] = plugin;

      md.use(use as PluginWithParams, ...params);
    } else {
      md.use(plugin);
    }
  }

  // The rules below go on after the plugins', wrapping any they set, so
  // `customRenderers` and the defaults still apply.
  const hasPluginFence = md.renderer.rules.fence !== defaultFence;

  md.core.ruler.push('cds_aichat_slots', (state) =>
    renderSlots(state, hasPluginFence),
  );

  md.renderer.rules['cds_aichat_slot'] = (tokens, index) =>
    `<div data-cds-aichat-slot="${md.utils.escapeHtml(
      (tokens[index]!.meta as { name: string }).name,
    )}"></div>\n`;

  // Carbon's checkbox, for the `cds-checkbox` element upstream renders. It's
  // read-only unless `customRenderers.checklist` lets the user check it.
  md.renderer.rules['task_checkbox_open'] = (
    tokens,
    index,
    _options,
    env: RenderEnv,
  ) => {
    const token = tokens[index]!;
    const id = token.attrGet('data-cds-aichat-checklist-id') ?? '';
    const checklist = env.customRenderers?.checklist;
    let checked = token.attrGet('checked') === 'true';
    const override = checklist?.getChecked?.({
      id,
      label: textUntil(tokens, index, 'task_checkbox_close'),
      checked,
      token,
    });

    if (typeof override === 'boolean') {
      checked = override;
      env.decided?.add(id);
    }

    const escapedId = md.utils.escapeHtml(id);
    const inputId = `${env.key}-task-${escapedId}`;

    // The open and close tokens are around the item's text, which the label takes.
    return `<input type="checkbox" id="${inputId}" class="cds--checkbox cds-aichat-markdown__checkbox" data-cds-aichat-checklist-id="${escapedId}"${checked ? ' checked' : ''}${checklist ? '' : ' disabled'}><label for="${inputId}" class="cds--checkbox-label"><span class="cds--checkbox-label-text">`;
  };

  md.renderer.rules['task_checkbox_close'] = () => '</span></label>';

  const renderToken: RenderRule = (tokens, index, options, _env, self) =>
    self.renderToken(tokens, index, options);

  // As upstream's renderer does: a link opens in a new tab, unless a `link`
  // renderer says otherwise.
  const renderLinkOpen = md.renderer.rules.link_open ?? renderToken;

  md.renderer.rules.link_open = (
    tokens,
    index,
    options,
    env: RenderEnv,
    self,
  ) => {
    const token = tokens[index]!;
    const result = env.customRenderers?.link?.({
      href: token.attrGet('href') ?? '',
      title: token.attrGet('title') ?? undefined,
      text: textUntil(tokens, index, 'link_close'),
      attributes: attributesOf(token),
      token,
    });

    token.attrSet('target', '_blank');

    if (result) {
      const { target = result.attributes?.['target'], onClick } = result;

      for (const [name, value] of Object.entries(result.attributes ?? {})) {
        if (name !== 'target') {
          token.attrSet(name, value);
        }
      }

      if (result.href !== undefined) {
        token.attrSet('href', result.href);
      }

      if (result.rel !== undefined) {
        token.attrSet('rel', result.rel);
      }

      // The sanitizer keeps only a `_blank` target, and no handlers, so the
      // link gets these once it's sanitized.
      if ((target !== undefined || onClick) && env.links) {
        const id = `${env.key}-${env.links.size}`;

        env.links.set(id, { target, onClick });
        token.attrSet('data-cds-aichat-link', id);
      }
    }

    return renderLinkOpen(tokens, index, options, env, self);
  };

  const renderImage = md.renderer.rules.image ?? renderToken;

  // As upstream's, an `image` renderer renders a plain `<img>`, in place of a
  // plugin's.
  md.renderer.rules.image = (tokens, index, options, env: RenderEnv, self) => {
    const token = tokens[index]!;
    const renderer = env.customRenderers?.image;

    if (!renderer) {
      return renderImage(tokens, index, options, env, self);
    }

    const alt = self.renderInlineAsText(token.children ?? [], options, env);

    token.attrSet('alt', alt);

    const result = renderer({
      src: token.attrGet('src') ?? '',
      alt: alt || undefined,
      title: token.attrGet('title') ?? undefined,
      attributes: attributesOf(token),
      token,
    });

    if (result) {
      for (const [name, value] of Object.entries(result.attributes ?? {})) {
        token.attrSet(name, value);
      }

      if (result.src !== undefined) {
        token.attrSet('src', result.src);
      }
    }

    return self.renderToken(tokens, index, options);
  };

  return md;
}

const NO_PLUGINS: MarkdownItPlugin[] = [];
const htmlEnabledInstances = new WeakMap<
  readonly MarkdownItPlugin[],
  MarkdownIt
>();
const htmlDisabledInstances = new WeakMap<
  readonly MarkdownItPlugin[],
  MarkdownIt
>();

// One instance for each set of plugins, as upstream's: a new array makes a
// new instance.
function getMarkdownIt(
  removeHTML: boolean,
  plugins: readonly MarkdownItPlugin[] = NO_PLUGINS,
): MarkdownIt {
  const instances = removeHTML ? htmlDisabledInstances : htmlEnabledInstances;
  let md = instances.get(plugins);

  if (!md) {
    md = createMarkdownIt(!removeHTML, plugins);
    instances.set(plugins, md);
  }

  return md;
}

function randomKey(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(8));

  return Array.from(bytes, (byte) => byte.toString(16).padStart(2, '0')).join(
    '',
  );
}

/**
 * Parses `markdown` and returns sanitized HTML, safe to inject, with the
 * tables and code blocks to render in their slots and the link overrides to
 * apply once it's in the page.
 *
 * Unlike upstream, sanitization is **unconditional** - it does not depend
 * on a `sanitizeHTML`-equivalent flag. Upstream's own default
 * (`sanitizeHTML: false` combined with `html: true`) renders raw HTML found
 * in the markdown source completely unsanitized; that's a real XSS hole for
 * the kind of untrusted (user- or LLM-generated) chat-transcript content
 * this widget exists to render, so this port always runs the parsed output
 * through DOMPurify regardless of what the caller passes. `removeHTML`
 * still matches upstream exactly: it disables raw-HTML parsing at the
 * markdown-it level entirely (`html: false`), so `<tag>` sequences in the
 * source render as literal escaped text instead of being parsed as markup
 * in the first place.
 */
export function renderMarkdown(
  markdown: string,
  options: MarkdownRenderOptions,
): MarkdownRenderResult {
  const md = getMarkdownIt(options.removeHTML, options.plugins);
  const key = randomKey();
  const links = new Map<string, MarkdownLinkOverride>();
  const decided = new Set<string>();
  const env: RenderEnv = {
    key,
    customRenderers: options.customRenderers,
    streaming: options.streaming,
    slotPrefix: options.slotPrefix,
    hasCodeBlock: options.hasCodeBlock,
    links,
    decided,
  };
  const html = sanitize(md.render(markdown, env));

  return {
    html,
    key,
    slots: env.slots ?? [],
    links,
    decided,
    renderInline: (tokens) => {
      const cellLinks = new Map<string, MarkdownLinkOverride>();
      const cellHTML = md.renderer.renderInline(
        tokens.map(copyToken),
        md.options,
        { ...env, links: cellLinks },
      );

      return { html: sanitize(cellHTML), links: cellLinks };
    },
  };
}

/** Thrown for source or output that can't sit in an inline paragraph. */
export class InlineMarkdownError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'InlineMarkdownError';
  }
}

// Ported from upstream's `inline-validation.ts`: the elements that are
// phrasing content, which is all a paragraph can hold.
const PHRASING = new Set(
  'a abbr audio b bdi bdo br button canvas cite code data datalist del dfn em embed i iframe img input ins kbd label map mark meter noscript object output picture progress q ruby rp rt s samp select small span strong sub sup textarea time u var video wbr'.split(
    ' ',
  ),
);

function isInlineOutput(html: string): boolean {
  const template = document.createElement('template');

  template.innerHTML = html;

  return [...template.content.querySelectorAll('*')].every(
    (element) =>
      PHRASING.has(element.localName) &&
      element.namespaceURI === 'http://www.w3.org/1999/xhtml' &&
      !element.hasAttribute('is'),
  );
}

/**
 * As `renderMarkdown`, for text that sits in a line: no wrapping paragraph,
 * and no newlines at its edges, which the caller restores as it needs them.
 * The caller also applies the link overrides once it's in the page.
 *
 * As upstream's, it accepts one inline paragraph. Source with blocks (a
 * heading, list, quote or code fence, or a blank line between paragraphs) or
 * output that isn't phrasing content throws an `InlineMarkdownError`.
 */
export function renderInlineMarkdown(
  markdown: string,
  options: Pick<
    MarkdownRenderOptions,
    'removeHTML' | 'plugins' | 'customRenderers'
  >,
): MarkdownInlineResult {
  const source = markdown.replace(/^[\r\n]+|[\r\n]+$/g, '');
  const md = getMarkdownIt(options.removeHTML, options.plugins);
  const links = new Map<string, MarkdownLinkOverride>();
  const env: RenderEnv = {
    key: randomKey(),
    customRenderers: options.customRenderers,
    links,
  };
  const tokens = md.parse(source, env);

  if (tokens.length === 0) {
    if (/\S/.test(source)) {
      throw new InlineMarkdownError('Source with no content to render inline.');
    }

    return { html: source.replace(/[\r\n]/g, ''), links };
  }

  if (
    tokens.map((token) => token.type).join() !==
    'paragraph_open,inline,paragraph_close'
  ) {
    throw new InlineMarkdownError('Only one inline paragraph is accepted.');
  }

  // As upstream's, the paragraph renders from this parse, so its references
  // and annotations apply. The parse trims it; its edge spaces go back on.
  const html = sanitize(
    md.renderer.renderInline(tokens[1]!.children ?? [], md.options, env),
  );

  if (!isInlineOutput(html)) {
    throw new InlineMarkdownError('The output is not phrasing content.');
  }

  return {
    html: `${/^[\t ]*/.exec(source)![0]}${html}${/[\t ]*$/.exec(source)![0]}`,
    links,
  };
}
