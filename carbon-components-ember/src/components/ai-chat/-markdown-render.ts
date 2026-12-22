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
// renderer - see `markdown.gts`'s class doc for why that streaming/diffing
// machinery and its `cds-aichat-table`/`cds-aichat-code-snippet` embeds
// aren't reproduced here.

import MarkdownIt from 'markdown-it';
import DOMPurify from 'dompurify';
import { markdownItAttrs } from './-markdown-it-attrs.ts';
import { markdownItHighlight } from './-markdown-it-highlight.ts';
import { markdownItTaskLists } from './-markdown-it-task-lists.ts';

const SANITIZE_OPTIONS = { ADD_ATTR: ['target'] };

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

function createMarkdownIt(html: boolean): MarkdownIt {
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

  // Upstream's task-lists plugin (`-markdown-it-task-lists.ts`) stamps
  // `task_checkbox_open`/`task_checkbox_close` tokens with tag
  // `cds-checkbox` for its own Lit custom element. This port has no
  // `cds-checkbox` equivalent (and no `checklist.onToggle` callback to wire
  // one up to - see `markdown.gts`'s class doc), so render them as plain,
  // read-only `<input type="checkbox">` instead of letting markdown-it's
  // generic tag-based fallback emit an unstyled, meaningless
  // `<cds-checkbox>` element.
  md.renderer.rules['task_checkbox_open'] = (tokens, index) => {
    const checked = tokens[index]!.attrGet('checked') === 'true';

    // The open/close tokens bracket the item's text, so wrapping it in a
    // `<label>` names the checkbox.
    return `<label><input type="checkbox" class="cds-aichat-markdown__checkbox"${checked ? ' checked' : ''} disabled>`;
  };

  md.renderer.rules['task_checkbox_close'] = () => '</label>';

  // As upstream's renderer does: a link opens in a new tab.
  const renderLinkOpen =
    md.renderer.rules.link_open ??
    ((tokens, index, options, _env, self) =>
      self.renderToken(tokens, index, options));

  md.renderer.rules.link_open = (tokens, index, options, env, self) => {
    const token = tokens[index]!;

    token.attrSet('target', '_blank');

    return renderLinkOpen(tokens, index, options, env, self);
  };

  return md;
}

let htmlEnabledInstance: MarkdownIt | undefined;
let htmlDisabledInstance: MarkdownIt | undefined;

function getMarkdownIt(removeHTML: boolean): MarkdownIt {
  if (removeHTML) {
    return (htmlDisabledInstance ??= createMarkdownIt(false));
  }

  return (htmlEnabledInstance ??= createMarkdownIt(true));
}

/**
 * Parses `markdown` and returns sanitized HTML, safe to inject via
 * `trustHTML()`.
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
export function renderMarkdown(markdown: string, removeHTML: boolean): string {
  const md = getMarkdownIt(removeHTML);
  const rawHtml = md.render(markdown);

  return sanitize(rawHtml);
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
 *
 * As upstream's, it accepts one inline paragraph. Source with blocks (a
 * heading, list, quote or code fence, or a blank line between paragraphs) or
 * output that isn't phrasing content throws an `InlineMarkdownError`.
 */
export function renderInlineMarkdown(
  markdown: string,
  removeHTML: boolean,
): string {
  const source = markdown.replace(/^[\r\n]+|[\r\n]+$/g, '');
  const md = getMarkdownIt(removeHTML);
  const env = {};
  const tokens = md.parse(source, env);

  if (tokens.length === 0) {
    if (/\S/.test(source)) {
      throw new InlineMarkdownError('Source with no content to render inline.');
    }

    return source.replace(/[\r\n]/g, '');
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

  return `${/^[\t ]*/.exec(source)![0]}${html}${/[\t ]*$/.exec(source)![0]}`;
}
