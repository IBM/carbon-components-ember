/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import AILabel from '../ai-label.gts';
import IconButton from '../icon-button.gts';
import Close from '../icons/close.ts';
import TruncatedText from '../truncated-text.gts';
import TearsheetHeaderActions from './tearsheet-header-actions.gts';
import { afterRender } from '../../utils/after-render.ts';
import { textDefaults } from '../../utils/translator.ts';

import type { WithBoundArgs } from '@glint/template';
import type Tearsheet from '../tearsheet.gts';
import type TearsheetHeader from './tearsheet-header.gts';

export interface TearsheetHeaderContentSignature {
  Element: HTMLDivElement;
  Args: {
    /** The Tearsheet it's in: `TearsheetHeader` yields this part bound to it. */
    tearsheet: Tearsheet;
    /** The header it's in: `TearsheetHeader` yields this part bound to it. */
    header: TearsheetHeader;
    /**
     * The tearsheet's main title. A string is cut off after two lines (one
     * once the header collapses), with the whole title in a tooltip. Use the
     * `title` block for markup.
     */
    title?: string;
    /**
     * A label above the title, to keep the context as the title changes from
     * page to page of a task. Use the `label` block for markup.
     */
    label?: string;
    /**
     * A description of the flow, under the title. Use the `description` block
     * for markup.
     */
    description?: string;
  };
  Blocks: {
    /**
     * Content after the title and description, for a custom header, such as
     * a progress indicator.
     */
    default: [];
    /** The title, when it needs more than text. */
    title: [];
    /** The label, when it needs more than text. */
    label: [];
    /** The description, when it needs more than text. */
    description: [];
    /** Content before the title, such as an icon. */
    titleStart: [];
    /** Content after the title, such as an icon. */
    titleEnd: [];
    /**
     * The header's actions, which yields `TearsheetHeaderActions`: its
     * buttons, with the ones that don't fit moved into a menu.
     */
    headerActions: [
      HeaderActions: WithBoundArgs<typeof TearsheetHeaderActions, 'tearsheet'>,
    ];
    /**
     * **Experimental:** an AI label, or any other decorator, shown in the
     * header beside the close button. Yields an `AILabel` already set up for
     * it, which shrinks once the header collapses. Whether it's an AI label
     * is read once, as it renders.
     */
    decorator: [AILabel: WithBoundArgs<typeof AILabel, 'size'>];
  };
}

/**
 * The content of a Tearsheet's header: its label, title and description, its
 * actions, its decorator and its close button.
 */
export default class TearsheetHeaderContent extends Component<TearsheetHeaderContentSignature> {
  defaultText = textDefaults(this, 'tearsheet-header-content', {
    'close-icon-description': 'Close',
  });

  get closeIconDescription() {
    return (
      this.args.header.args.closeIconDescription ||
      this.defaultText('close-icon-description')
    );
  }

  get collapsed() {
    return this.args.tearsheet.fullyCollapsed;
  }

  get hideCloseButton() {
    return this.args.header.args.hideCloseButton ?? false;
  }

  // As v12 does, an AI label stays `sm`; in v11 it shrinks as the header
  // collapses.
  get decoratorSize() {
    return this.args.tearsheet.isV12 || !this.collapsed ? 'sm' : 'xs';
  }

  get closeButtonSize() {
    return this.args.tearsheet.isV12 || this.collapsed ? 'md' : 'lg';
  }

  get titleLines() {
    return this.collapsed ? 1 : 2;
  }

  // Tells the tearsheet what its decorator is, for Carbon's styles.
  registerDecorator = modifier((element: HTMLElement) => {
    const tearsheet = this.args.tearsheet;
    const cancel = afterRender(this, () => {
      tearsheet.decoratorElement = element;
      tearsheet.decorator = element.querySelector('.cds--ai-label')
        ? 'ai-label'
        : 'other';
    });

    return () => {
      cancel();
      // The header content is going, so this waits on the tearsheet instead,
      // and leaves a decorator that took its place alone.
      afterRender(tearsheet, () => {
        if (tearsheet.decoratorElement === element) {
          tearsheet.decoratorElement = undefined;
          tearsheet.decorator = undefined;
        }
      });
    };
  });

  close = (event: Event) => {
    this.args.tearsheet.close(event);
  };

  <template>
    <div class="cds--tearsheet__header-content-wrapper" ...attributes>
      {{~#unless @tearsheet.isSm~}}
        {{~#if (has-block "headerActions")~}}
          <div class="cds--tearsheet__header-actions">
            {{~yield
              (component TearsheetHeaderActions tearsheet=@tearsheet)
              to="headerActions"
            ~}}
          </div>
        {{~/if~}}
      {{~/unless~}}
      {{~#if (has-block "decorator")~}}
        <div
          class="cds--tearsheet__decorator"
          role="complementary"
          {{this.registerDecorator}}
        >
          {{~yield (component AILabel size=this.decoratorSize) to="decorator"~}}
        </div>
      {{~/if~}}
      {{~#unless this.hideCloseButton~}}
        <div class="cds--tearsheet__close-button cds--modal-close-button">
          <IconButton
            class="cds--modal-close"
            @label={{this.closeIconDescription}}
            @align="left"
            @size={{this.closeButtonSize}}
            {{on "click" this.close}}
          >
            <Close @size="20" @svgClass="cds--modal-close__icon" />
          </IconButton>
        </div>
      {{~/unless~}}
      <div class="cds--tearsheet__header-content">
        {{~#if (or @label (has-block "label"))~}}
          <div class="cds--tearsheet__header-label">
            {{~#if (has-block "label")~}}
              {{~yield to="label"~}}
            {{~else~}}
              {{~@label~}}
            {{~/if~}}
          </div>
        {{~/if~}}
        <div class="cds--tearsheet__content__title-wrapper">
          <h2
            class="cds--tearsheet__header-title
              {{if
                (not (or @description (has-block) (has-block 'description')))
                'cds--tearsheet__header-title--no-content-below'
              }}"
            id={{@tearsheet.titleId}}
          >
            {{~#if (has-block "titleStart")~}}
              <span class="cds--tearsheet__title-start">
                {{~yield to="titleStart"~}}
              </span>
            {{~/if~}}
            {{~#if (has-block "title")~}}
              <span class="cds--tearsheet__content__title">
                {{~yield to="title"~}}
              </span>
            {{~else~}}
              <TruncatedText
                class="cds--tearsheet__content__title"
                @id="cds--tearsheet__header-title__truncatedText-{{@tearsheet.id}}"
                @align="bottom"
                @autoAlign={{true}}
                @value={{@title}}
                @lines={{this.titleLines}}
              />
            {{~/if~}}
            {{~#if (has-block "titleEnd")~}}
              <span class="cds--tearsheet__title-end">
                {{~yield to="titleEnd"~}}
              </span>
            {{~/if~}}
          </h2>
        </div>
        <div class="cds--tearsheet__header-description">
          {{~#if (has-block "description")~}}
            {{~yield to="description"~}}
          {{~else~}}
            {{~@description~}}
          {{~/if~}}
        </div>
        {{~#if (has-block)~}}
          <div class="cds--tearsheet__header-content--extra">
            {{~yield~}}
          </div>
        {{~/if~}}
      </div>
      {{~#if @tearsheet.isSm~}}
        {{~#if (has-block "headerActions")~}}
          <div class="cds--tearsheet__header-actions">
            {{~yield
              (component TearsheetHeaderActions tearsheet=@tearsheet)
              to="headerActions"
            ~}}
          </div>
        {{~/if~}}
      {{~/if~}}
    </div>
  </template>
}
