/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';
import { modifier } from 'ember-modifier';
import ComposedModal from './composed-modal.gts';
import TearsheetBody from './tearsheet/tearsheet-body.gts';
import TearsheetFooter from './tearsheet/tearsheet-footer.gts';
import TearsheetHeader from './tearsheet/tearsheet-header.gts';
import TearsheetInfluencer from './tearsheet/tearsheet-influencer.gts';
import { Presence } from './-private/presence.ts';
import { StackContext } from './tearsheet/-tearsheet-stack.ts';
import { ContextConsumer } from '../utils/context.ts';
import { afterRender } from '../utils/after-render.ts';
import { ScopedFeatureFlags } from '../utils/feature-flags.ts';
import { maxWidth, mediaQuery } from '../utils/media-query.ts';
import { observeResize } from '../utils/resize-observer.ts';

import type { WithBoundArgs } from '@glint/template';
import type { ComposedModalSignature } from './composed-modal.gts';
import type { TearsheetStack } from './tearsheet/-tearsheet-stack.ts';

export interface TearsheetSignature {
  Element: ComposedModalSignature['Element'];
  Args: {
    /** An optional class added to the modal container, not the wrapper. */
    containerClassName?: string;
    /**
     * Whether the tearsheet is open.
     * @default false
     */
    open?: boolean;
    /**
     * Gap from the top of the viewport.
     * @default '88px'
     */
    verticalGap?: string;
    /**
     * Overrides the influencer's default width, `256px`. Accepts any valid
     * CSS length, such as `300px` or `20rem`.
     */
    influencerWidth?: string;
    /** Overrides the summary content's default width, `256px`. */
    summaryContentWidth?: string;
    /**
     * `wide` or `narrow`.
     * @default 'wide'
     */
    variant?: 'wide' | 'narrow';
    /** Names the tearsheet, which otherwise takes its title as its name. */
    ariaLabel?: string;
    /** The element to return focus to once it closes, as `Modal`'s. */
    launcherButtonRef?: ComposedModalSignature['Args']['launcherButtonRef'];
    /**
     * Called when the user asks to close the tearsheet: with its close
     * button, with Escape or with a click outside it. It closes when
     * `@open` becomes `false`, as in Carbon React.
     */
    onClose?: (event: Event) => void;
    /**
     * A CSS selector for the element that gets focus when the tearsheet
     * opens.
     */
    selectorPrimaryFocus?: string;
    /**
     * Keeps the tearsheet in the DOM while it's closed, hidden with CSS, to
     * keep its state or to spare the cost of rendering it again.
     * @default false
     */
    keepMounted?: boolean;
    /**
     * Keeps a click outside the tearsheet from calling `@onClose`, which it
     * otherwise does.
     */
    preventCloseOnClickOutside?: boolean;
  };
  Blocks: {
    /** The header, which yields its content and navigation bar. */
    header: [
      Header: WithBoundArgs<
        typeof TearsheetHeader,
        'tearsheet' | 'modalHeader'
      >,
    ];
    /** A panel at the start of the body, beside it. */
    influencer: [
      Influencer: WithBoundArgs<typeof TearsheetInfluencer, 'tearsheet'>,
    ];
    /** The main content and the summary. */
    body: [Body: WithBoundArgs<typeof TearsheetBody, 'tearsheet'>];
    /** The footer, with its actions. */
    footer: [Footer: WithBoundArgs<typeof TearsheetFooter, 'tearsheet'>];
  };
}

/**
 * A tearsheet: a modal that covers most of the page and takes a task of its
 * own, as Carbon React's. It's a `ComposedModal` that yields its header,
 * influencer, body and footer, each bound to it.
 */
export default class Tearsheet extends Component<TearsheetSignature> {
  featureFlags = new ScopedFeatureFlags(this);
  stackConsumer = new ContextConsumer(StackContext);
  // Carbon names the tearsheet's animations differently from the modals'.
  presence = new Presence(
    () => !!(this.args.keepMounted || this.args.open),
    'cds--tearsheet--presence',
  );

  #narrow = mediaQuery(this, maxWidth('md'));
  id = guidFor(this);
  titleId = `cds--tearsheet__title-${this.id}`;

  /** Whether the header has collapsed as the main content scrolled. */
  @tracked fullyCollapsed = false;
  /** Registered by the header, the influencer and the header content. */
  @tracked header?: TearsheetHeader;
  @tracked influencer?: TearsheetInfluencer;
  @tracked decorator?: 'ai-label' | 'other';
  /** The element `decorator` describes. */
  decoratorElement?: HTMLElement;
  /** The tearsheet's own element, for its custom properties. */
  @tracked rootElement?: HTMLElement;

  get isSm() {
    return this.#narrow.matches || this.variant === 'narrow';
  }

  get variant() {
    return this.args.variant ?? 'wide';
  }

  get isV12() {
    return this.featureFlags.enabled('enable-v12-release');
  }

  get hideCloseButton() {
    return this.header?.args.hideCloseButton ?? false;
  }

  get disableHeaderCollapse() {
    return this.header?.args.disableHeaderCollapse ?? false;
  }

  get stack() {
    return this.stackConsumer.value;
  }

  get depth() {
    return this.stack?.depth(this.id) ?? 0;
  }

  get stackActivated() {
    return (this.stack?.stack.length ?? 0) > 1;
  }

  get open() {
    return this.args.keepMounted ? !!this.args.open : true;
  }

  watchPresence = modifier((root: HTMLElement) => this.presence.watch(root));

  // Closing is up to `@open`, as in Carbon React.
  close = (event: Event) => {
    this.args.onClose?.(event);

    return false;
  };

  // The stack it's about to leave, which a rerun that finds it still open
  // there calls off: it keeps its place, as Carbon React's joins again only
  // when `open` changes.
  #leaving?: { stack: TearsheetStack; root: HTMLElement; cancel: () => void };

  // Tells a surrounding `StackProvider` about the tearsheet while it's open.
  joinStack = modifier((root: HTMLElement, [open]: [boolean | undefined]) => {
    const stack = this.stack;
    const leaving = this.#leaving;

    this.#leaving = undefined;

    if (!open || !stack) {
      return;
    }

    const id = this.id;
    let cancel: (() => void) | undefined;

    if (leaving?.stack === stack && leaving.root === root) {
      leaving.cancel();
    } else {
      cancel = afterRender(this, () => stack.notify(id, true, root));
    }

    return () => {
      cancel?.();
      // The tearsheet may be going, so this waits on the stack instead.
      this.#leaving = {
        stack,
        root,
        cancel: afterRender(stack, () => {
          this.#leaving = undefined;
          stack.notify(id, false, null);
        }),
      };
    };
  });

  // Where the tearsheet is in the stack, for Carbon's styles.
  styleStack = modifier((root: HTMLElement) => {
    const stack = this.stack;

    if (!stack || stack.stack.length === 0) {
      return;
    }

    root.style.setProperty('--stack-depth', String(stack.depth(this.id)));
    root.style.setProperty(
      '--block-size-change',
      stack.blockSizeChange(this.id),
    );
    root.style.setProperty(
      '--scale-factor',
      String(stack.scaleFactor(this.id)),
    );
  });

  // The custom properties Carbon's styles read, once the tearsheet has a
  // size, and again as it changes.
  styleVars = modifier(
    (
      root: HTMLElement,
      [
        isSm,
        v12,
        hideCloseButton,
        decorator,
        influencerWidth,
        summaryContentWidth,
        verticalGap,
        fullyCollapsed,
      ]: [
        boolean,
        boolean,
        boolean,
        string | undefined,
        string | undefined,
        string | undefined,
        string | undefined,
        boolean,
      ],
    ) => {
      void hideCloseButton;
      void decorator;
      void fullyCollapsed;

      // `initial` gives Carbon's default, where a tearsheet inside another
      // would take the outer one's value.
      const set = (name: string, value: string | undefined) => {
        root.style.setProperty(name, value || 'initial');
      };

      set('--tearsheet-influencer-width', influencerWidth);
      set('--tearsheet-summary-content-width', summaryContentWidth);
      set('--tearsheet-vertical-gap', verticalGap);

      // The header's actions set it while their menu shows.
      if (!root.style.getPropertyValue('--tearsheet-header-title-grid-width')) {
        set('--tearsheet-header-title-grid-width', undefined);
      }

      // This tearsheet's header, not one of a tearsheet inside it.
      const header = () =>
        [...root.querySelectorAll<HTMLElement>('.cds--tearsheet__header')].find(
          (element) => element.closest('.cds--tearsheet') === root,
        );

      const measure = () => {
        const aiLabel = header()?.querySelector<HTMLElement>(
          '.cds--tearsheet__decorator .cds--ai-label',
        );
        let offset: number;

        if (v12) {
          // Each element there is takes its width and an 8px gap.
          const closeButton = header()?.querySelector<HTMLElement>(
            '.cds--tearsheet__close-button',
          );
          const aiLabelWidth = aiLabel?.offsetWidth ?? 0;
          const closeButtonWidth = closeButton?.offsetWidth ?? 0;

          offset =
            (aiLabelWidth > 0 ? aiLabelWidth + 8 : 0) +
            (closeButtonWidth > 0 ? closeButtonWidth + 8 : 0);
        } else {
          // 24 is for the close button.
          offset = (aiLabel?.clientWidth ?? 0) + 24 + (isSm ? 8 : 0);
        }

        root.style.setProperty(
          '--tearsheet-header-action-offset',
          `${offset}px`,
        );
      };

      // Once the dialog is shown, before its first frame, then as it, the
      // header's decorator or its close button resizes.
      const stops = [observeResize(root, measure)];
      const cancel = afterRender(this, () => {
        measure();
        header()
          ?.querySelectorAll<HTMLElement>(
            '.cds--tearsheet__decorator, .cds--tearsheet__close-button',
          )
          .forEach((element) => stops.push(observeResize(element, measure)));
      });

      return () => {
        cancel();
        stops.forEach((stop) => stop());
      };
    },
  );

  captureRoot = modifier((root: HTMLElement) => {
    const cancel = afterRender(this, () => (this.rootElement = root));

    return () => {
      cancel();
      afterRender(this, () => {
        if (this.rootElement === root) {
          this.rootElement = undefined;
          // It opens again expanded, as Carbon React's renders afresh.
          this.fullyCollapsed = false;
        }
      });
    };
  });

  <template>
    {{~this.featureFlags.marker~}}
    {{~this.stackConsumer.marker~}}
    {{~#if this.presence.isPresent~}}
      <ComposedModal
        class="cds--tearsheet
          {{if (eq this.variant 'wide') 'cds--tearsheet--wide'}}
          {{if (eq this.variant 'narrow') 'cds--tearsheet--narrow'}}
          {{if (gt this.depth 0) 'cds--tearsheet--stacked'}}
          {{if this.stackActivated 'cds--tearsheet--stack-activated'}}
          {{if (eq this.decorator 'ai-label') 'cds--tearsheet--has-ai-label'}}
          {{if (eq this.decorator 'other') 'cds--tearsheet--has-decorator'}}
          {{if @keepMounted 'cds--tearsheet--keep-mounted'}}"
        @containerClassName="cds--tearsheet__container
          {{@containerClassName}}"
        @isFullWidth={{true}}
        @launcherButtonRef={{@launcherButtonRef}}
        @onClose={{this.close}}
        @open={{this.open}}
        @preventCloseOnClickOutside={{@preventCloseOnClickOutside}}
        @selectorPrimaryFocus={{@selectorPrimaryFocus}}
        @size={{if (eq this.variant "narrow") "sm"}}
        aria-label={{@ariaLabel}}
        aria-labelledby={{unless @ariaLabel this.titleId}}
        data-tearsheet-exiting={{if this.presence.isExiting "true"}}
        ...attributes
        {{this.watchPresence}}
        {{this.captureRoot}}
        {{this.joinStack @open}}
        {{this.styleStack}}
        {{this.styleVars
          this.isSm
          this.isV12
          this.hideCloseButton
          this.decorator
          @influencerWidth
          @summaryContentWidth
          @verticalGap
          this.fullyCollapsed
        }}
        as |ModalHeader ModalBody|
      >
        {{yield
          (component TearsheetHeader tearsheet=this modalHeader=ModalHeader)
          to="header"
        }}
        <ModalBody
          @level={{0}}
          class="cds--tearsheet__body-layout
            {{if
              (and this.influencer (not this.isSm))
              'cds--tearsheet__body-layout--has-influencer'
            }}"
        >
          {{~yield
            (component TearsheetInfluencer tearsheet=this)
            to="influencer"
          ~}}
          {{~yield (component TearsheetBody tearsheet=this) to="body"~}}
          {{~yield (component TearsheetFooter tearsheet=this) to="footer"~}}
        </ModalBody>
      </ComposedModal>
    {{~/if~}}
  </template>
}
