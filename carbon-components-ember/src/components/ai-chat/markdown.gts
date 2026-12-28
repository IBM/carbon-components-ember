/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import { task, timeout } from 'ember-concurrency';
import MarkdownCodeBlock from './-markdown-code-block.gts';
import { MarkdownLinks } from './-markdown-links.ts';
import { keepUserState, morph } from './-markdown-morph.ts';
import { renderMarkdown } from './-markdown-render.ts';
import MarkdownTable from './-markdown-table.gts';
import './markdown.scss';

import type { WithBoundArgs } from '@glint/template';
import type { MarkdownCodeSnippetArgs } from './-markdown-code-block.gts';
import type {
  MarkdownCustomRenderers,
  MarkdownItPlugin,
  MarkdownRenderResult,
  MarkdownRendererCodeBlockArgs,
  MarkdownRendererTableArgs,
} from './-markdown-render.ts';
import type { MarkdownTableLabelArgs } from './-markdown-table.gts';

export type {
  MarkdownCustomRenderers,
  MarkdownItPlugin,
  MarkdownRendererChecklist,
  MarkdownRendererChecklistItemArgs,
  MarkdownRendererChecklistToggleArgs,
  MarkdownRendererCodeBlockArgs,
  MarkdownRendererCodeBlockData,
  MarkdownRendererImageArgs,
  MarkdownRendererImageResult,
  MarkdownRendererLinkArgs,
  MarkdownRendererLinkResult,
  MarkdownRendererTableArgs,
  MarkdownRendererTableData,
  TableCellData,
} from './-markdown-render.ts';

const STREAM_THROTTLE_MS = 100;

export interface MarkdownSignature {
  Element: HTMLDivElement;
  Args: MarkdownCodeSnippetArgs &
    MarkdownTableLabelArgs & {
      /** Direct markdown source input. Always-controlled, always-authoritative. */
      markdown?: string;
      /**
       * Not used: the rendered HTML is always sanitized. Upstream sanitizes it
       * only when `sanitize-html` is set.
       * @default false
       */
      sanitizeHTML?: boolean;
      /**
       * Strip all raw HTML from the parsed markdown.
       * @default false
       */
      removeHTML?: boolean;
      /**
       * Renders at most once every 100ms, for text that arrives a piece at a
       * time.
       * @default false
       */
      streaming?: boolean;
      /**
       * markdown-it plugins, applied after the built-in ones, each a plugin or
       * a `[plugin, options]` tuple. Their output is sanitized as the rest is.
       * Keep the same array between renders: a new one makes a new markdown-it
       * instance.
       */
      markdownItPlugins?: MarkdownItPlugin[];
      /**
       * Changes how links, images and task list checkboxes render, as
       * upstream's `customRenderers`. Upstream's `table` and `codeBlock` are
       * the blocks of the same names. `link`, `image` and `getChecked` run
       * while the markdown renders: they mustn't change tracked state, and the
       * markdown renders again when tracked state they read changes.
       */
      customRenderers?: MarkdownCustomRenderers;
    };
  Blocks: {
    /**
     * Renders each table in place of `Table`, as upstream's
     * `customRenderers.table`. It yields the table's cells, and stays
     * rendered while the content streams. `<Default />` renders the table as
     * it would without the block, for the ones to leave as they are.
     */
    table: [
      table: MarkdownRendererTableArgs,
      Default: WithBoundArgs<
        typeof MarkdownTable,
        'table' | 'renderInline' | 'options'
      >,
    ];
    /**
     * Renders each fenced code block in place of `CodeSnippet`, as upstream's
     * `customRenderers.codeBlock`. It yields the code and its language.
     * `<Default />` renders it as it would without the block.
     */
    codeBlock: [
      codeBlock: MarkdownRendererCodeBlockArgs,
      Default: WithBoundArgs<typeof MarkdownCodeBlock, 'codeBlock' | 'options'>,
    ];
  };
}

interface Rendered extends MarkdownRenderResult {
  markdown: string;
  removeHTML: boolean;
  plugins: MarkdownItPlugin[] | undefined;
  tables: {
    slotName: string;
    host: HTMLElement;
    data: MarkdownRendererTableArgs;
  }[];
  codeBlocks: {
    slotName: string;
    host: HTMLElement;
    data: MarkdownRendererCodeBlockArgs;
  }[];
}

/**
 * Renders markdown as sanitized, Carbon-styled HTML.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-markdown`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/markdown).
 *
 * ### Dependencies
 *
 * Adds `markdown-it` and `dompurify` as real runtime dependencies, matching
 * upstream's own parse-then-sanitize pipeline (rather than accepting
 * pre-rendered HTML and pushing sanitization onto the caller) - the same
 * call already made for `DatePicker`'s `flatpickr` and `Carousel`'s
 * `@carbon/utilities`. The three built-in markdown-it plugins upstream
 * vendors under its own `plugins/` folder (`markdown-it-attrs`,
 * `markdown-it-highlight`, `markdown-it-task-lists`) are ported as source
 * (`-markdown-it-attrs.ts` etc.), not added as npm dependencies - they
 * aren't published packages upstream depends on, they're upstream's own
 * (in `markdown-it-attrs`'s case, forked-and-restricted) files at that path.
 *
 * ### Sanitization is unconditional, not upstream-faithful
 *
 * Upstream's actual default configuration (`sanitize-html="false"` +
 * `html: true` in its `MarkdownIt` construction) renders raw HTML found in
 * the markdown source completely unsanitized - a real XSS hole for
 * untrusted (user- or LLM-generated) chat content. This port always runs
 * parsed output through DOMPurify before injecting it, regardless of
 * `@sanitizeHTML`; see `-markdown-render.ts`'s `renderMarkdown` for the
 * full reasoning. It removes `<style>` elements too: upstream's shadow root
 * keeps their rules inside the component, which light DOM can't. `@removeHTML`
 * is unaffected and matches upstream exactly (it disables raw-HTML parsing at
 * the markdown-it level, on top of the sanitizer that always runs anyway). A
 * plugin's output and a `link` or `image` renderer's attributes are sanitized
 * too, as upstream's are when it sanitizes.
 *
 * ### Extending it
 *
 * `@markdownItPlugins` and `@customRenderers` are upstream's. Upstream's
 * `table` and `codeBlock` renderers return an element (React's a node), so
 * here they're blocks. Each table or code block, the default ones too, renders
 * in a host element that stays the same while it starts on the same line, so
 * it isn't rendered again from scratch for each streamed chunk. Where
 * upstream's renderer returns `null` for the default, the block renders the
 * `<Default />` it's given.
 *
 * ### Task lists
 *
 * Checkboxes (`- [ ] foo`) render read-only (`disabled`) unless
 * `@customRenderers.checklist` lets the user check them.
 *
 * Upstream's fallback to light-DOM text content as the initial markdown
 * source (when `markdown` is never set as a property) isn't reproduced
 * - this port's `@markdown` is the only source, always.
 */
export default class Markdown extends Component<MarkdownSignature> {
  @tracked private displayedMarkdown = this.args.markdown ?? '';
  // What `displayedMarkdown` holds, read without tracking it.
  #displayed = this.displayedMarkdown;
  private lastRenderedAt = 0;
  #prefix = `cds-aichat-markdown-${guidFor(this)}`;
  #hosts = new Map<string, HTMLElement>();
  // Every host made, so a host that's no longer used is never updated as
  // markdown's own content.
  #allHosts = new WeakSet<Node>();
  #mounted?: Rendered;
  #links = new MarkdownLinks();

  // Whether a block rendered `node`, as with a Markdown in a table block.
  #isInBlock(node: Node, element: HTMLElement): boolean {
    let current: Node | null = node;

    while (current && current !== element) {
      if (this.#allHosts.has(current)) {
        return true;
      }

      current = current.parentNode;
    }

    return false;
  }

  #show(value: string) {
    if (value !== this.#displayed) {
      this.#displayed = value;
      this.displayedMarkdown = value;
    }
  }

  renderContent = (
    markdown: string,
    removeHTML: boolean | undefined,
    plugins: MarkdownItPlugin[] | undefined,
    customRenderers: MarkdownCustomRenderers | undefined,
    streaming: boolean | undefined,
    hasCodeBlock: boolean,
  ): Rendered => {
    const source = { markdown, removeHTML: removeHTML ?? false, plugins };
    const result = renderMarkdown(markdown, {
      removeHTML: source.removeHTML,
      plugins,
      customRenderers,
      streaming,
      slotPrefix: this.#prefix,
      hasCodeBlock,
    });
    // A host stays the same while its slot does, so the block in it does.
    const hosts = new Map<string, HTMLElement>();

    const hostFor = (slotName: string) => {
      let host = this.#hosts.get(slotName);

      if (!host) {
        host = document.createElement('div');
        // Where `markdown.scss`'s rules stop.
        host.className = 'cds-aichat-markdown__slot';
        this.#allHosts.add(host);
      }

      hosts.set(slotName, host);

      return host;
    };

    const rendered: Rendered = {
      ...result,
      ...source,
      tables: [],
      codeBlocks: [],
    };

    for (const slot of result.slots) {
      if (slot.kind === 'table') {
        rendered.tables.push({ ...slot, host: hostFor(slot.slotName) });
      } else {
        rendered.codeBlocks.push({ ...slot, host: hostFor(slot.slotName) });
      }
    }

    this.#hosts = hosts;

    return rendered;
  };

  private renderAfter = task(async (value: string, ms: number) => {
    await timeout(ms);
    this.lastRenderedAt = Date.now();
    this.#show(value);
  });

  // Re-runs whenever `@markdown`/`@streaming` change (ember-modifier tracks
  // its own positional args and re-invokes on change, tearing down the
  // previous call's returned cleanup first). Without `@streaming`, mirrors
  // the arg straight through; with it, throttles to at most once per
  // 100ms, leading + trailing - matching upstream's own `scheduleRender`
  // throttle, which exists to avoid reparsing/re-rendering on every token
  // of a fast streaming append.
  throttle = modifier<{
    Element: Element;
    Args: { Positional: [string | undefined, boolean | undefined] };
  }>((_element, [markdown, streaming]) => {
    const value = markdown ?? '';

    if (!streaming) {
      this.#show(value);

      return;
    }

    const elapsed = Date.now() - this.lastRenderedAt;

    if (elapsed >= STREAM_THROTTLE_MS) {
      this.lastRenderedAt = Date.now();
      this.#show(value);
    } else {
      void this.renderAfter.perform(value, STREAM_THROTTLE_MS - elapsed);
    }

    return () => void this.renderAfter.cancelAll();
  });

  // Brings the content up to date in place, so what stays keeps its focus
  // and state, moves each block's host into its slot, and gives links what a
  // `link` renderer returned that sanitizing drops.
  mount = modifier((element: HTMLElement, [rendered]: [Rendered]) => {
    if (rendered === this.#mounted) {
      return;
    }

    const previous = this.#mounted;
    // Then what was there before still is, in the same place.
    const appended =
      previous !== undefined &&
      rendered.markdown.startsWith(previous.markdown) &&
      rendered.removeHTML === previous.removeHTML &&
      rendered.plugins === previous.plugins;

    this.#mounted = rendered;

    const template = document.createElement('template');

    template.innerHTML = rendered.html;

    const hostsByName = new Map(
      [...rendered.tables, ...rendered.codeBlocks].map((slot) => [
        `${rendered.key}:${slot.slotName}`,
        slot.host,
      ]),
    );
    const hosts = new Map<Node, Element>();

    for (const placeholder of template.content.querySelectorAll(
      '[data-cds-aichat-slot]',
    )) {
      const host = hostsByName.get(
        placeholder.getAttribute('data-cds-aichat-slot')!,
      );

      if (host) {
        hosts.set(placeholder, host);
      } else {
        placeholder.removeAttribute('data-cds-aichat-slot');
      }
    }

    keepUserState(
      element,
      appended,
      (node) => this.#isInBlock(node, element),
      (item) => {
        const id = item.getAttribute('data-cds-aichat-checklist-id');

        return id !== null && rendered.decided.has(id);
      },
      () =>
        morph(element, template.content, hosts, (node) =>
          this.#allHosts.has(node),
        ),
    );

    this.#links.apply(element, rendered.links);
  });

  // Tells `@customRenderers.checklist` when the user checks an item.
  listenForToggles = modifier((element: HTMLElement) => {
    const onChange = (event: Event) => {
      const checkbox = event.target;
      const onToggle = this.args.customRenderers?.checklist?.onToggle;

      if (
        !(checkbox instanceof HTMLInputElement) ||
        !checkbox.matches('.cds-aichat-markdown__checkbox') ||
        this.#isInBlock(checkbox, element) ||
        !onToggle
      ) {
        return;
      }

      onToggle({
        id: checkbox.getAttribute('data-cds-aichat-checklist-id') ?? '',
        label: checkbox.closest('li')?.textContent?.trim() ?? '',
        checked: checkbox.checked,
      });
    };

    element.addEventListener('change', onChange);

    return () => element.removeEventListener('change', onChange);
  });

  <template>
    {{#let
      (this.renderContent
        this.displayedMarkdown
        @removeHTML
        @markdownItPlugins
        @customRenderers
        @streaming
        (has-block "codeBlock")
      )
      as |rendered|
    ~}}
      <div
        class="cds-aichat-markdown"
        {{this.throttle @markdown @streaming}}
        {{this.mount rendered}}
        {{this.listenForToggles}}
        ...attributes
      ></div>
      {{~#each rendered.tables key="slotName" as |slot|~}}
        {{~#in-element slot.host insertBefore=null~}}
          {{~#let
            (component
              MarkdownTable
              table=slot.data
              renderInline=rendered.renderInline
              options=this.args
            )
            as |Default|
          ~}}
            {{~#if (has-block "table")~}}
              {{~yield slot.data Default to="table"~}}
            {{~else~}}
              <Default />
            {{~/if~}}
          {{~/let~}}
        {{~/in-element~}}
      {{~/each~}}
      {{~#each rendered.codeBlocks key="slotName" as |slot|~}}
        {{~#in-element slot.host insertBefore=null~}}
          {{~#let
            (component MarkdownCodeBlock codeBlock=slot.data options=this.args)
            as |Default|
          ~}}
            {{~#if (has-block "codeBlock")~}}
              {{~yield slot.data Default to="codeBlock"~}}
            {{~else~}}
              <Default />
            {{~/if~}}
          {{~/let~}}
        {{~/in-element~}}
      {{~/each~}}
    {{~/let}}
  </template>
}
