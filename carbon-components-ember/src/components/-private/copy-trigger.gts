import Component from '@glimmer/component';
import IconButton from '../icon-button.gts';

import type { ButtonSignature } from '../button.gts';
import type { IconButtonSignature } from '../icon-button.gts';
import type { ButtonBaseSignature } from './button-base.gts';

export interface CopyTriggerSignature {
  Element: IconButtonSignature['Element'];
  Args: {
    align: IconButtonSignature['Args']['align'];
    as?: IconButtonSignature['Args']['as'];
    autoAlign?: boolean;
    badgeCount?: IconButtonSignature['Args']['badgeCount'];
    dangerDescription?: IconButtonSignature['Args']['dangerDescription'];
    disabled?: boolean;
    href?: IconButtonSignature['Args']['href'];
    isExpressive?: IconButtonSignature['Args']['isExpressive'];
    isSelected?: IconButtonSignature['Args']['isSelected'];
    /**
     * The button's style.
     * @default 'primary'
     */
    kind?: ButtonBaseSignature['Args']['kind'];
    /** The tooltip, which names the button. */
    label: string;
    /** How long the tooltip stays after the pointer leaves. */
    leaveDelayMs: number;
    /** Text a live region announces, for feedback only the tooltip shows. */
    announce?: string;
    renderIcon?: IconButtonSignature['Args']['renderIcon'];
    size?: ButtonSignature['Args']['size'];
  };
  Blocks: {
    default: [];
  };
}

// Carbon React's Copy, for Copy and CopyButton: an icon button named by its
// tooltip, which stays open on a click to show the feedback.
export default class CopyTrigger extends Component<CopyTriggerSignature> {
  // Wider than IconButton's types, as Carbon React's CopyButton passes them
  // on: IconButton hands them to ButtonBase, where `''` leaves the kind class
  // out.
  get kind() {
    return this.args.kind as IconButtonSignature['Args']['kind'];
  }

  get size() {
    return this.args.size as IconButtonSignature['Args']['size'];
  }

  <template>
    <IconButton
      class="cds--copy"
      @align={{@align}}
      @as={{@as}}
      @autoAlign={{@autoAlign}}
      @badgeCount={{@badgeCount}}
      @closeOnActivation={{false}}
      @dangerDescription={{@dangerDescription}}
      @disabled={{@disabled}}
      @href={{@href}}
      @isExpressive={{@isExpressive}}
      @isSelected={{@isSelected}}
      @kind={{this.kind}}
      @label={{@label}}
      @leaveDelayMs={{@leaveDelayMs}}
      @renderIcon={{@renderIcon}}
      @size={{this.size}}
      ...attributes
    >
      {{~yield~}}
    </IconButton>{{#unless (eq @announce undefined)}}<span
        class="cds--visually-hidden"
        aria-live="polite"
      >{{@announce}}</span>{{/unless}}
  </template>
}
