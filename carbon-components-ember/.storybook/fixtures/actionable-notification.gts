import ActionableNotification from '../../src/components/notification/actionable-notification.gts';

import type { ActionableNotificationSignature } from '../../src/components/notification/actionable-notification.gts';

// What Carbon React's Actionable notification pages share: the kinds its
// control offers, and a render that passes every argument.

type Args = ActionableNotificationSignature['Args'];

export const ACTIONABLE_NOTIFICATION_ARG_TYPES = {
  kind: {
    control: 'select',
    options: [
      'error',
      'info',
      'info-square',
      'success',
      'warning',
      'warning-alt',
    ],
  },
} as const;

export const renderActionableNotification = (args: Args) => <template>
  <ActionableNotification
    @actionButtonLabel={{args.actionButtonLabel}}
    @ariaLabel={{args.ariaLabel}}
    @caption={{args.caption}}
    @closeOnEscape={{args.closeOnEscape}}
    @hideCloseButton={{args.hideCloseButton}}
    @inline={{args.inline}}
    @kind={{args.kind}}
    @lowContrast={{args.lowContrast}}
    @onActionButtonClick={{args.onActionButtonClick}}
    @onClose={{args.onClose}}
    @onCloseButtonClick={{args.onCloseButtonClick}}
    @role={{args.role}}
    @statusIconDescription={{args.statusIconDescription}}
    @subtitle={{args.subtitle}}
    @title={{args.title}}
  />
</template>;
