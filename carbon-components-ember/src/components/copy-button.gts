import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { task, timeout } from 'ember-concurrency';
import { textDefaults } from '../utils/translator.ts';
import CopyTrigger from './-private/copy-trigger.gts';
import CopyIcon from './icons/copy.ts';
import { LayoutConstraint } from './layout.gts';

import type { ButtonSignature } from './button.gts';
import type { IconButtonSignature } from './icon-button.gts';
import type { PopoverAlignment } from './popover.gts';

export interface CopyButtonSignature {
  Args: {
    /**
     * How the tooltip aligns with the button.
     * @default 'bottom'
     */
    align?: PopoverAlignment;
    /** Button's `@as`, which Carbon React's CopyButton passes on. */
    as?: IconButtonSignature['Args']['as'];
    /** **Experimental**: keeps the tooltip in view. */
    autoAlign?: boolean;
    /** IconButton's `@badgeCount`. */
    badgeCount?: IconButtonSignature['Args']['badgeCount'];
    /** Describes what a danger button does, for assistive technology. */
    dangerDescription?: IconButtonSignature['Args']['dangerDescription'];
    /** Disables the button. */
    disabled?: boolean;
    /**
     * Shown in the tooltip once the button is clicked.
     * @default 'Copied!'
     */
    feedback?: string;
    /**
     * How long the feedback shows, in milliseconds.
     * @default 2000
     */
    feedbackTimeout?: number;
    /** Renders a link to this URL, styled as the button. */
    href?: string;
    /**
     * Names the button, and is its tooltip until the feedback shows. Defaults
     * to `'Copy to clipboard'`.
     * @default 'Copy to clipboard'
     */
    iconDescription?: string;
    /** Button's `@isExpressive`, which Carbon React's CopyButton passes on. */
    isExpressive?: boolean;
    /** Marks a ghost button as selected, with `aria-pressed`. */
    isSelected?: boolean;
    /**
     * The button's kind. Without one it has no kind class and keeps the copy
     * button's own colors, as in Carbon React.
     */
    kind?: ButtonSignature['Args']['kind'];
    /** An icon to render in the button, as Button's `@renderIcon`. */
    renderIcon?: IconButtonSignature['Args']['renderIcon'];
    /** The button's size. */
    size?: ButtonSignature['Args']['size'];
  };
  Element: ButtonSignature['Element'];
}

// As Carbon React's CopyButton.
const SIZE = { default: 'md', max: 'lg' } as const;

/**
 * Carbon React's CopyButton: an icon button whose tooltip shows `@feedback`
 * when it's clicked. It copies nothing itself: copy with the
 * `{{copyToClipboard}}` modifier or an `{{on "click"}}` handler.
 */
export default class CopyButton extends Component<CopyButtonSignature> {
  @tracked didCopy: boolean = false;

  defaultText = textDefaults(this, 'copy-button', {
    feedback: 'Copied!',
    'icon-description': 'Copy to clipboard',
  });

  get align(): PopoverAlignment {
    return this.args.align ?? 'bottom';
  }

  get feedbackTimeout() {
    return this.args.feedbackTimeout ?? 2000;
  }

  get label() {
    return this.didCopy
      ? (this.args.feedback ?? this.defaultText('feedback'))
      : (this.args.iconDescription ?? this.defaultText('icon-description'));
  }

  // As Carbon React: the feedback stays up for its timeout after the
  // pointer leaves.
  get leaveDelayMs() {
    return this.didCopy ? this.feedbackTimeout : 100;
  }

  hideFeedback = task({ restartable: true }, async () => {
    await timeout(this.feedbackTimeout);
    this.didCopy = false;
  });

  // As Carbon React: a click handler that prevents the default skips it.
  showFeedback = (event: MouseEvent) => {
    if (event.defaultPrevented) {
      return;
    }

    this.didCopy = true;
    void this.hideFeedback.perform();
  };

  <template>
    <LayoutConstraint @size={{SIZE}}>
      <CopyTrigger
        @align={{this.align}}
        @as={{@as}}
        @autoAlign={{@autoAlign}}
        @badgeCount={{@badgeCount}}
        @dangerDescription={{@dangerDescription}}
        @disabled={{@disabled}}
        @href={{@href}}
        @isExpressive={{@isExpressive}}
        @isSelected={{@isSelected}}
        @kind={{if @kind @kind ""}}
        @label={{this.label}}
        @leaveDelayMs={{this.leaveDelayMs}}
        @renderIcon={{@renderIcon}}
        @size={{@size}}
        class="cds--copy-btn"
        ...attributes
        {{on "click" this.showFeedback}}
      >
        <CopyIcon @svgClass="cds--snippet__icon" />
      </CopyTrigger>
    </LayoutConstraint>
  </template>
}
