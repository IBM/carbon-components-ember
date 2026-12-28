/**
 * Copyright IBM Corp. 2016, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
import { followTextDirection } from '../-private/text-direction.ts';
import captureElement from '../../modifiers/capture-element.ts';
import { afterRender } from '../../utils/after-render.ts';
import { RenderedValue } from '../../utils/rendered-value.ts';
import { observeResize } from '../../utils/resize-observer.ts';
import { hidesLines, observeContent } from '../../utils/truncation.ts';
import BadgeIndicator from '../-private/badge-indicator.gts';
import RouterLink from '../-private/router-link.gts';
import TruncationTooltip from './-truncation-tooltip.gts';
import { textDefaults } from '../../utils/translator.ts';
import './tab.scss';

import type Owner from '@ember/owner';
import type { RouteArgs } from '../-private/router-link.gts';
import type { IconComponent } from '../icon.gts';
import type TabsBase from './-tabs-base.ts';
import type TabList from './tab-list.gts';
import type TabListVertical from './tab-list-vertical.gts';

export interface TabSignature {
  /** The `<button>`, or a link tab's `<a>`. */
  Element: HTMLButtonElement | HTMLAnchorElement;
  Args: RouteArgs & {
    tabs: TabsBase;
    list: TabList | TabListVertical;
    /**
     * The element to render in place of the `<button>` (or, with `@href`,
     * the `<a>`). It overrides `@route`.
     * @default 'button'
     */
    as?: keyof HTMLElementTagNameMap;
    /**
     * **Experimental**: shows a dot on the tab, as `IconTab`'s
     * `@badgeIndicator`, which Carbon React hands its tab. Not on a disabled
     * tab.
     */
    badgeIndicator?: boolean;
    /** Whether the tab can't be selected. */
    disabled?: boolean;
    /**
     * Makes the tab a link to this URL, as Carbon React's `as` given an `<a>`
     * or a router `Link`; `@route` links it to one of the app's routes.
     * Clicking it selects the tab and follows the link. A disabled tab stays
     * a button.
     */
    href?: string;
    /** A component used to render an icon, e.g. from `carbon-components-ember/icons`. */
    renderIcon?: IconComponent;
    /** A label under the tab's own. Shown only in a `@contained` `TabList`. */
    secondaryLabel?: string;
  };
  Blocks: {
    default: [];
  };
}

export default class Tab extends Component<TabSignature> {
  element?: HTMLElement;
  closedAt?: number;
  @tracked label = '';
  @tracked ignoreHover = false;
  @tracked isTruncated = false;
  // Its list's, which is taller with one.
  hasSecondaryLabel = new RenderedValue<boolean>();

  defaultText = textDefaults<
    'remove-title' | 'remove-label',
    { label: string }
  >(this, 'tab', (id, { label }) =>
    id === 'remove-title'
      ? `Remove ${label} tab`
      : `Press delete to remove ${label} tab`,
  );

  constructor(owner: Owner, args: TabSignature['Args']) {
    super(owner, args);
    // Tabs has read its tabs during this render; register after it.
    afterRender(this, () => {
      // The server runs no modifiers.
      this.hasSecondaryLabel.value = args.secondaryLabel !== undefined;
      args.tabs.registerTab(this);
      registerDestructor(this, () => args.tabs.unregisterTab(this));
    });
  }

  get index() {
    return this.args.tabs.tabs.indexOf(this);
  }

  get isSelected() {
    return this.index === this.args.tabs.selectedIndex;
  }

  get isTabStop() {
    return this.args.tabs.tabStop === this;
  }

  get isLink() {
    const { as, href, route, externalRoute, disabled } = this.args;

    return !as && Boolean(href || route || externalRoute) && !disabled;
  }

  // Typed as the button or link `@as` stands in for, as Button's `@as`.
  get tag() {
    return (this.args.as ?? 'button') as 'a' | 'button';
  }

  get classes() {
    return [
      'cds--tabs__nav-item cds--tabs__nav-link',
      this.isSelected && 'cds--tabs__nav-item--selected',
      this.args.disabled && 'cds--tabs__nav-item--disabled',
      this.ignoreHover && 'cds--tabs__nav-item--hover-off',
      (this.isLink || this.tag !== 'button') && 'cds--ember-tab',
    ]
      .filter(Boolean)
      .join(' ');
  }

  // Carbon React leaves the icons, the dot and the close button off a tab
  // whose label is cut off.
  get showBadge() {
    return this.args.badgeIndicator && !this.args.disabled && !this.isTruncated;
  }

  get iconLeft() {
    return this.args.tabs.args.dismissable && !this.isTruncated
      ? this.args.renderIcon
      : undefined;
  }

  get iconRight() {
    return this.args.tabs.args.dismissable || this.isTruncated
      ? undefined
      : this.args.renderIcon;
  }

  setElement = (element: HTMLElement) => {
    this.element = element;

    if (!this.#refocus) {
      return;
    }

    this.#refocus = false;
    afterRender(this, () => element.focus({ preventScroll: true }));
  };

  #labelElement?: HTMLElement;

  // The close button and a cut-off label's tooltip name the tab by its label,
  // as React does from a string child. Whitespace collapses as it renders.
  readLabel = modifier((element: HTMLElement) => {
    this.#labelElement = element;

    return afterRender(this, this.refreshLabel);
  });

  // The block's text can change in place, so it's read again where the label
  // shows: on focus, which opens the tooltip, and on hover, for the titles.
  refreshLabel = () => {
    const label =
      this.#labelElement?.textContent?.replace(/\s+/g, ' ').trim() ?? '';

    if (this.label !== label) {
      this.label = label;
    }
  };

  #refocus = false;

  // Cutting a label off moves the tab into a tooltip, as in Carbon React,
  // which renders it again; focus follows it.
  #setTruncated(truncated: boolean) {
    if (this.isTruncated === truncated) {
      return;
    }

    this.#refocus = !!this.element && this.element === document.activeElement;
    this.isTruncated = truncated;
  }

  // Where a label beside an icon was cut off. Without the icon it may fit,
  // so it's tried with the icon again only once one of these changes.
  #cutOff?: {
    width: number;
    text: string | null;
    icon: unknown;
    size: unknown;
  };

  // A vertical list clamps the label to two lines (one at `sm`); Carbon
  // React shows a clamped one in a tooltip, without the icons. Measured when
  // the label renders and as it or the list resizes, as React measures on
  // mount and resize, and as its text changes.
  measureLabel = modifier(
    (
      element: HTMLElement,
      [vertical, icon, size]: [boolean, unknown, unknown],
    ) => {
      if (!vertical) {
        return;
      }

      const list = element.closest('[role="tablist"]');

      const measure = () => {
        const width = list?.clientWidth ?? 0;
        const text = element.textContent;
        const cutOff = this.#cutOff;

        if (cutOff) {
          if (
            width <= cutOff.width &&
            text === cutOff.text &&
            icon === cutOff.icon &&
            size === cutOff.size
          ) {
            return;
          }

          this.#cutOff = undefined;
          this.#setTruncated(false);

          return;
        }

        const truncated = hidesLines(element);

        if (truncated && icon) {
          this.#cutOff = { width, text, icon, size };
        }

        this.#setTruncated(truncated);
      };

      // A cut-off label is only as wide as its text, so the list's own size
      // tells when it has more room.
      const unobserve = [element, ...(list ? [list] : [])].map((observed) =>
        observeResize(observed, measure),
      );

      unobserve.push(observeContent(element, measure));

      return () => {
        for (const stop of unobserve) {
          stop();
        }
      };
    },
  );

  select = () => {
    if (this.args.disabled || this.index < 0) {
      return;
    }

    this.args.tabs.setSelectedIndex(this.index);
  };

  close = (event: Event) => {
    event.stopPropagation();
    const { tabs, disabled } = this.args;

    if (!tabs.args.dismissable || disabled) {
      return;
    }

    this.closedAt = this.index;
    tabs.args.onTabCloseRequest?.(this.index);
  };

  handleKeydown = (event: KeyboardEvent) => {
    if (event.key === 'Delete' && this.args.tabs.args.dismissable) {
      this.close(event);
    } else if (event.key === ' ' && this.isLink) {
      // A link clicks only on Enter; Space selects a tab too.
      event.preventDefault();
      this.element?.click();
    }
  };

  // A dismissable contained tab doesn't highlight while its close button is hovered.
  hoverCloseButton = (event: Event) => {
    if (!this.args.list.contained) {
      return;
    }

    event.stopPropagation();
    this.ignoreHover = true;
  };

  leaveCloseButton = () => {
    if (this.args.list.contained) {
      this.ignoreHover = false;
    }
  };

  <template>
    <TruncationTooltip
      @truncated={{this.isTruncated}}
      @label={{this.label}}
      as |tooltipTrigger|
    >
      {{~#if this.isLink~}}
        <RouterLink
          @href={{@href}}
          @route={{@route}}
          @externalRoute={{@externalRoute}}
          @models={{@models}}
          @query={{@query}}
          title={{if this.isTruncated this.label}}
          ...attributes
          aria-controls="{{@tabs.baseId}}-tabpanel-{{this.index}}"
          aria-selected="{{if this.isSelected 'true' 'false'}}"
          id="{{@tabs.baseId}}-tab-{{this.index}}"
          {{! eslint-disable-next-line ember/template-require-context-role -- the TabList or TabListVertical rendering this is the role="tablist" }}
          role="tab"
          class={{this.classes}}
          tabindex={{if this.isTabStop "0" "-1"}}
          {{captureElement this.setElement}}
          {{this.hasSecondaryLabel.follow (not (eq @secondaryLabel undefined))}}
          {{@list.rovingFocus.item}}
          {{@list.watchTab}}
          {{tooltipTrigger}}
          {{on "click" this.select}}
          {{on "keydown" this.handleKeydown}}
          {{on "focusin" this.refreshLabel}}
          {{on "pointerenter" this.refreshLabel}}
        >
          <div class="cds--tabs__nav-item-label-wrapper">
            {{#if this.iconLeft}}
              <div class="cds--tabs__nav-item--icon-left">
                <this.iconLeft @size="16" />
              </div>
            {{/if}}
            <span
              class="cds--tabs__nav-item-label"
              dir="auto"
              {{followTextDirection}}
              {{this.readLabel}}
              {{this.measureLabel @list.vertical @renderIcon @list.args.size}}
            >
              {{~yield~}}
            </span>
            {{#if this.iconRight}}
              <div class="cds--tabs__nav-item--icon">
                <this.iconRight @size="16" />
              </div>
            {{/if}}
          </div>
          {{#if (and @list.hasSecondaryLabelTabs @secondaryLabel)}}
            <div
              class="cds--tabs__nav-item-secondary-label"
              title={{@secondaryLabel}}
              dir="auto"
              {{followTextDirection}}
            >
              {{~@secondaryLabel~}}
            </div>
          {{/if}}
          {{#if this.showBadge}}
            <BadgeIndicator />
          {{/if}}
        </RouterLink>
      {{~else~}}
        {{#let (element this.tag) as |Tag|~}}
          <Tag
            title={{if this.isTruncated this.label}}
            ...attributes
            aria-controls="{{@tabs.baseId}}-tabpanel-{{this.index}}"
            aria-selected="{{if this.isSelected 'true' 'false'}}"
            aria-disabled={{if @disabled "true"}}
            disabled={{@disabled}}
            id="{{@tabs.baseId}}-tab-{{this.index}}"
            {{! eslint-disable-next-line ember/template-require-context-role -- the TabList or TabListVertical rendering this is the role="tablist" }}
            role="tab"
            class={{this.classes}}
            tabindex={{if this.isTabStop "0" "-1"}}
            type="button"
            href={{if @as @href}}
            {{captureElement this.setElement}}
            {{this.hasSecondaryLabel.follow
              (not (eq @secondaryLabel undefined))
            }}
            {{@list.rovingFocus.item disabled=@disabled}}
            {{@list.watchTab}}
            {{tooltipTrigger}}
            {{on "click" this.select}}
            {{on "keydown" this.handleKeydown}}
            {{on "focusin" this.refreshLabel}}
            {{on "pointerenter" this.refreshLabel}}
          >
            <div class="cds--tabs__nav-item-label-wrapper">
              {{#if this.iconLeft}}
                <div class="cds--tabs__nav-item--icon-left">
                  <this.iconLeft @size="16" />
                </div>
              {{/if}}
              <span
                class="cds--tabs__nav-item-label"
                dir="auto"
                {{followTextDirection}}
                {{this.readLabel}}
                {{this.measureLabel @list.vertical @renderIcon @list.args.size}}
              >
                {{~yield~}}
              </span>
              {{#if this.iconRight}}
                <div class="cds--tabs__nav-item--icon">
                  <this.iconRight @size="16" />
                </div>
              {{/if}}
            </div>
            {{#if (and @list.hasSecondaryLabelTabs @secondaryLabel)}}
              <div
                class="cds--tabs__nav-item-secondary-label"
                title={{@secondaryLabel}}
                dir="auto"
                {{followTextDirection}}
              >
                {{~@secondaryLabel~}}
              </div>
            {{/if}}
            {{#if this.showBadge}}
              <BadgeIndicator />
            {{/if}}
          </Tag>
        {{~/let}}
      {{~/if~}}
    </TruncationTooltip>
    {{#unless this.isTruncated}}
      {{! A sibling of the tab, not inside it: a button in a tab would be invalid. Rendered for every tab even when not dismissable, visually hidden, as Carbon React does: Carbon's tab CSS selects it (the contained selected tab's separator). }}
      <div
        class={{if
          @tabs.args.dismissable
          "cds--tabs__nav-item--close"
          "cds--tabs__nav-item--close--hidden"
        }}
      >
        {{! It is aria-hidden and tabindex -1, so assistive tech and the tab order only see the tabs. }}
        <button
          title={{this.defaultText "remove-title" (hash label=this.label)}}
          aria-hidden={{if
            (and this.isSelected @tabs.args.dismissable)
            "false"
            "true"
          }}
          aria-disabled={{if @disabled "true"}}
          class="{{if
              @tabs.args.dismissable
              'cds--tabs__nav-item--close-icon'
              'cds--visually-hidden'
            }}
            {{if this.isSelected 'cds--tabs__nav-item--close-icon--selected'}}
            {{if @disabled 'cds--tabs__nav-item--close-icon--disabled'}}"
          disabled={{@disabled}}
          tabindex="-1"
          type="button"
          {{on "click" this.close}}
          {{on "pointerenter" this.refreshLabel}}
          {{on "mouseover" this.hoverCloseButton}}
          {{on "mouseleave" this.leaveCloseButton}}
        >
          <svg
            focusable="false"
            preserveAspectRatio="xMidYMid meet"
            xmlns="http://www.w3.org/2000/svg"
            fill="currentColor"
            width="16"
            height="16"
            viewBox="0 0 32 32"
            aria-hidden={{if
              (and this.isSelected @tabs.args.dismissable)
              "false"
              "true"
            }}
            aria-label={{this.defaultText
              "remove-label"
              (hash label=this.label)
            }}
            role="img"
          >
            <path
              d="M17.4141 16 24 9.4141 22.5859 8 16 14.5859 9.4143 8 8 9.4141 14.5859 16 8 22.5859 9.4143 24 16 17.4141 22.5859 24 24 22.5859 17.4141 16z"
            ></path>
          </svg>
        </button>
      </div>
    {{/unless}}
  </template>
}
