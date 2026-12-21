import { fn as spy } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import ActionableNotification from '../actionable-notification.gts';

const meta = preview.meta({
  title: 'Components/Notifications/Actionable/Feature Flag',
  component: ActionableNotification,
  decorators: [withFeatureFlags],
  parameters: {
    docs: {
      description: {
        component:
          "Carbon React's `enable-focus-wrap-without-sentinels` flag keeps focus inside an actionable notification without the hidden elements around it that its older focus trap needs. This one works that way with or without the flag. This page turns every flag on, as Carbon React's does.",
      },
    },
  },
  args: {
    kind: 'error',
    lowContrast: false,
    hideCloseButton: false,
    ariaLabel: 'closes notification',
    statusIconDescription: 'notification',
    onClose: spy(),
    onCloseButtonClick: spy(),
    onActionButtonClick: spy(),
  },
  argTypes: {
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
  },
});

export const FocusWrapWithoutSentinels = meta.story({
  args: {
    actionButtonLabel: 'Action',
    inline: false,
    title: 'Notification title',
    subtitle: 'Subtitle text goes here',
  },
  parameters: {
    controls: { exclude: ['ariaLabel'] },
  },
  render: (args) => <template>
    <ActionableNotification
      @actionButtonLabel={{args.actionButtonLabel}}
      @ariaLabel={{args.ariaLabel}}
      @hideCloseButton={{args.hideCloseButton}}
      @inline={{args.inline}}
      @kind={{args.kind}}
      @lowContrast={{args.lowContrast}}
      @onActionButtonClick={{args.onActionButtonClick}}
      @onClose={{args.onClose}}
      @onCloseButtonClick={{args.onCloseButtonClick}}
      @statusIconDescription={{args.statusIconDescription}}
      @subtitle={{args.subtitle}}
      @title={{args.title}}
    />
  </template>,
});
