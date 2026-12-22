import { expect, fn as spy, waitFor } from 'storybook/test';

import { withFeatureFlags } from '#storybook/decorators.gts';
import {
  ACTIONABLE_NOTIFICATION_ARG_TYPES,
  renderActionableNotification,
} from '#storybook/fixtures/actionable-notification.gts';
import preview from '#storybook/preview.ts';
import ActionableNotification from '../actionable-notification.gts';

import type { ActionableNotificationSignature } from '../actionable-notification.gts';

const meta = preview
  .type<{
    args: ActionableNotificationSignature['Args'];
  }>()
  .meta({
    title: 'Components/Notifications/Actionable/Feature Flag',
    component: ActionableNotification,
    decorators: [withFeatureFlags],
    parameters: {
      docs: {
        description: {
          component:
            "With the `enable-focus-wrap-without-sentinels` flag, Carbon React's `ActionableNotification` keeps focus inside it without the hidden elements it otherwise puts around its content to catch it: Tab on its last control moves to its first, and Shift+Tab on its first to its last. Ours always works this way, so the flag changes nothing. This page turns every flag on, as Carbon React's does.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/notification/actionable-notification.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/notification/usage) | [Accessibility](https://www.carbondesignsystem.com/components/notification/accessibility)",
        },
      },
      controls: { exclude: ['ariaLabel'] },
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
    argTypes: ACTIONABLE_NOTIFICATION_ARG_TYPES,
    render: renderActionableNotification,
  });

export const FocusWrapWithoutSentinels = meta.story({
  args: {
    actionButtonLabel: 'Action',
    inline: false,
    title: 'Notification title',
    subtitle: 'Subtitle text goes here',
  },
});

FocusWrapWithoutSentinels.test(
  'keeps focus inside, wrapping from its last control to its first',
  async ({ canvas, userEvent }) => {
    const action = canvas.getByRole('button', { name: 'Action' });
    const close = canvas.getByRole('button', { name: 'closes notification' });

    await waitFor(() => expect(action).toHaveFocus());
    await userEvent.tab();
    await expect(close).toHaveFocus();
    await userEvent.tab();
    await expect(action).toHaveFocus();
    await userEvent.tab({ shift: true });
    await expect(close).toHaveFocus();
  },
);
