// The Icon library page: every icon, to search by what it shows and to copy
// or download, as in the one on Carbon's website
// (https://carbondesignsystem.com/elements/icons/library/).

import Component from '@glimmer/component';
import { cached, tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { task, timeout } from 'ember-concurrency';
import { modifier } from 'ember-modifier';

import icons from 'virtual:carbon-icons';

// The MCP server's, so people and agents find the same icons.
import { searchIcons } from '../../../carbon-components-ember-mcp/search.mjs';
import DefinitionTooltip from '../../src/components/definition-tooltip.gts';
import Dropdown from '../../src/components/dropdown.gts';
import Checkmark from '../../src/components/icons/checkmark.ts';
import Download from '../../src/components/icons/download.ts';
import Search from '../../src/components/search.gts';

import * as components from '../../src/icons.ts';
import { writeToClipboard } from '../../src/utils/clipboard.ts';

import type Icon from '../../src/components/icon.gts';
import type { CarbonIcon } from 'virtual:carbon-icons';

const ICONS = icons.map((icon) => ({
  ...icon,
  component: (components as unknown as Record<string, typeof Icon>)[icon.name]!,
}));

type Entry = (typeof ICONS)[number];

const ALL = 'All icons';
const CATEGORIES = [...new Set(icons.map(({ category }) => category))].sort();
const BY_CATEGORY = new Map(
  CATEGORIES.map((category) => [
    category,
    ICONS.filter((icon) => icon.category === category),
  ]),
);

/** How many icons to draw at first, and to add near the end of the list. */
const PAGE = 300;

const importOf = ({ name, module }: CarbonIcon) =>
  // `<_4K />` isn't a tag.
  `import ${name.replace(/^_/, 'Icon')} from 'carbon-components-ember/components/icons/${module}';`;

/** `TrashCan` as `Trash` and `Can`, for a long name to wrap between them. */
const wordsOf = (name: string) =>
  name.split(/(?<=[a-z0-9])(?=[A-Z])|(?<=.)(?=_)/);

const count = (length: number) =>
  `${length.toLocaleString('en')} ${length === 1 ? 'icon' : 'icons'}`;

const whenNear = modifier(
  (element: Element, [callback, shown]: [() => void, number]) => {
    // A new observer reports at once, for a window taller than what was added.
    void shown;

    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some(({ isIntersecting }) => isIntersecting)) {
          callback();
        }
      },
      { root: element.parentElement, rootMargin: '0px 0px 1000px' },
    );

    observer.observe(element);

    return () => observer.disconnect();
  },
);

// A new search starts at its best matches, not where the last list was read.
const scrollToTop = modifier(
  (element: Element, [query, category]: [string, string]) => {
    void query;
    void category;

    element.scrollTop = 0;
  },
);

export default class IconLibrary extends Component {
  categories = [ALL, ...CATEGORIES];

  @tracked query = '';
  @tracked category = ALL;
  @tracked limit = PAGE;
  @tracked copied?: Entry;
  @tracked failed?: Entry;

  @cached
  get inCategory() {
    return BY_CATEGORY.get(this.category) ?? [...BY_CATEGORY.values()].flat();
  }

  @cached
  get matches(): Entry[] | undefined {
    const query = this.query.trim();
    const matches = query
      ? (searchIcons(this.inCategory, query) as Entry[])
      : [];

    // It finds whole words (`ai`), or what starts with three letters.
    return matches.length || query.length > 2 ? matches : undefined;
  }

  get found() {
    return this.matches ?? this.inCategory;
  }

  /** The best matches first, or everything by category. */
  get groups(): { category?: string; icons: Entry[] }[] {
    const shown = this.found.slice(0, this.limit);

    return this.matches
      ? [{ icons: shown }]
      : [...Map.groupBy(shown, ({ category }) => category)].map(
          ([category, icons]) => ({ category, icons }),
        );
  }

  get hasMore() {
    return this.found.length > this.limit;
  }

  get summary() {
    if (!this.matches) {
      return count(this.found.length);
    }

    const { length } = this.matches;
    const where = this.category === ALL ? '' : ` in ${this.category}`;

    return length
      ? `${count(length)} for “${this.query.trim()}”${where}`
      : `No icons for “${this.query.trim()}”${where}. Try another word for what it shows, such as “trash”.`;
  }

  search = (event: Event) => {
    this.query = (event.target as HTMLInputElement).value;
    this.limit = PAGE;
  };

  clear = () => {
    this.query = '';
    this.limit = PAGE;
  };

  pick = ({ selectedItem }: { selectedItem: string | null }) => {
    this.category = selectedItem ?? ALL;
    this.limit = PAGE;
  };

  showMore = () => {
    this.limit += PAGE;
  };

  copy = task({ restartable: true }, async (icon: Entry) => {
    // Emptied first, or copying an icon again says nothing.
    this.copied = undefined;
    this.failed = undefined;

    try {
      await writeToClipboard(importOf(icon));
      this.copied = icon;
    } catch {
      this.failed = icon;
    }

    await timeout(2000);
    this.copied = undefined;
    this.failed = undefined;
  });

  download = (icon: Entry, event: Event) => {
    const svg = (event.currentTarget as Element)
      .closest('li')!
      .querySelector('svg')!;
    const link = document.createElement('a');

    link.href = `data:image/svg+xml,${encodeURIComponent(new XMLSerializer().serializeToString(svg))}`;
    link.download = `${icon.module}.svg`;
    link.click();
  };

  isCopied = (icon: Entry) => icon === this.copied;

  isFailed = (icon: Entry) => icon === this.failed;

  <template>
    <div class="icon-library-story__page">
      <header class="icon-library-story__header">
        <h1 class="cds--type-heading-04">Icon library</h1>
        <p class="cds--type-body-01">
          Select an icon to copy its import, or download it as an SVG.
        </p>
        <div class="icon-library-story__filters">
          <Search
            @size="lg"
            @labelText="Search icons"
            @value={{this.query}}
            @onClear={{this.clear}}
            placeholder="Search by descriptors like “add”, or “check”"
            {{on "input" this.search}}
          />
          <Dropdown
            class="icon-library-story__category"
            @size="lg"
            @titleText="Category"
            @hideLabel={{true}}
            @label="Category"
            @items={{this.categories}}
            @selectedItem={{this.category}}
            @onChange={{this.pick}}
          />
        </div>
        <p class="cds--type-label-01" role="status">{{this.summary}}</p>
        <p class="cds--visually-hidden" role="status">
          {{~if this.copied (concat "Copied " (importOf this.copied))~}}
          {{~if this.failed (concat "Couldn’t copy " (importOf this.failed))~}}
        </p>
      </header>

      <div
        class="icon-library-story__results"
        {{scrollToTop this.query this.category}}
      >
        {{#each this.groups key="category" as |group|}}
          {{#if group.category}}
            <h2
              class="icon-library-story__heading cds--type-heading-compact-01"
            >{{group.category}}</h2>
          {{/if}}
          <ul class="icon-library-story__list">
            {{#each group.icons key="name" as |icon|}}
              <li class="icon-library-story__item">
                <button
                  type="button"
                  class="icon-library-story__copy"
                  aria-label="Copy the import of {{icon.name}}"
                  {{on "click" (fn this.copy.perform icon)}}
                >
                  <icon.component @size={{32}} />
                  <span class="icon-library-story__name cds--type-label-01">
                    {{~#each (wordsOf icon.name) key="@index" as |word|~}}
                      {{word}}<wbr />
                    {{~/each~}}
                  </span>
                </button>
                {{#if (this.isCopied icon)}}
                  {{! The status above says it to a screen reader. }}
                  <span
                    class="icon-library-story__copied cds--type-label-01"
                    aria-hidden="true"
                  ><Checkmark /> Copied</span>
                {{else if (this.isFailed icon)}}
                  <span
                    class="icon-library-story__copied cds--type-label-01"
                    aria-hidden="true"
                  >Couldn’t copy</span>
                {{/if}}
                <button
                  type="button"
                  class="icon-library-story__download"
                  aria-label="Download {{icon.module}}.svg"
                  title="Download SVG"
                  {{on "click" (fn this.download icon)}}
                >
                  <Download />
                </button>
                {{#if icon.deprecated}}
                  <p class="icon-library-story__deprecated cds--type-label-01">
                    <DefinitionTooltip
                      @autoAlign={{true}}
                      @definition={{icon.deprecated}}
                      @openOnHover={{true}}
                    >Deprecated</DefinitionTooltip>
                  </p>
                {{/if}}
              </li>
            {{/each}}
          </ul>
        {{/each}}
        {{#if this.hasMore}}
          <div {{whenNear this.showMore this.limit}}></div>
        {{/if}}
      </div>
    </div>
  </template>
}
