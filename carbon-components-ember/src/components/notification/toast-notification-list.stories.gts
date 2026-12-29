import Component from '@glimmer/component';
import { trackedObject } from '@ember/reactive/collections';
import { service } from '@ember/service';
import { expect, waitFor, within } from 'storybook/test';

import preview from '#storybook/preview.ts';
import Button from '../button.gts';
import Link from '../link.gts';
import Modal from '../modal.gts';
import Stack from '../stack.gts';
import ToastNotificationList from './toast-notification-list.gts';

import type NotificationService from '../../services/notifications.ts';
import type { TOC } from '@ember/component/template-only';

// Ember-only: Carbon React leaves showing toasts to the app.

// What a toast's `content` renders, after its text. A link goes in a toast
// with an action, which takes focus.
const TrashLink: TOC<object> = <template>
  <Link @href="#" @inline={{true}}>Open the trash</Link>
</template>;

// The app's components get the service with `@service`; a story's `render`
// has no owner to look it up in.
class WithNotifications extends Component<{
  Blocks: { default: [notifications: NotificationService] };
}> {
  @service('carbon.notifications') declare notifications: NotificationService;

  <template>{{yield this.notifications}}</template>
}

const failed = (notifications: NotificationService) => {
  notifications.error({
    title: 'Upload failed',
    subtitle: 'The file is larger than 10 MB.',
  });
};

const meta = preview.meta({
  title: 'Components/Notifications/ToastNotificationList',
  component: ToastNotificationList,
  parameters: {
    docs: {
      description: {
        component:
          "Shows toasts from anywhere in an app. Render a `ToastNotificationList` once, in the application template, and add toasts through the `carbon.notifications` service: `info`, `success`, `warning` and `error` take a `ToastNotification`'s arguments and return the toast, `add` takes its `kind` too, and `remove` and `clear` close toasts. A toast with an `actionButtonLabel` is an `ActionableNotification`, which takes focus. A toast's `attributes` go on its element, for an `id` or a `data-test-` attribute to find it by, and its `content` is a component rendered in it, after its text, as Carbon React's children: rich text, or a link in a toast with an action. Toasts stack at the top right, newest first; while a `Modal` is open, the list moves into it. `info` and `success` toasts close after 5 seconds unless they set a `timeout`; errors, warnings and toasts with an action stay until closed.",
      },
      story: { inline: false, iframeHeight: '320px' },
    },
  },
  render: () => {
    const saved = (notifications: NotificationService) => {
      notifications.success({
        title: 'Changes saved',
        subtitle: 'Your settings are up to date.',
        attributes: { 'data-test-toast': 'saved' },
      });
    };

    const deleted = (notifications: NotificationService) => {
      const toast = notifications.info({
        title: 'Project deleted',
        actionButtonLabel: 'Undo',
        content: TrashLink,
        onActionButtonClick: () => notifications.remove(toast),
      });
    };

    return <template>
      <WithNotifications as |notifications|>
        <Stack @orientation="horizontal" @gap={{3}}>
          <Button {{on "click" (fn saved notifications)}}>Save</Button>
          <Button
            @kind="secondary"
            {{on "click" (fn failed notifications)}}
          >Upload</Button>
          <Button
            @kind="tertiary"
            {{on "click" (fn deleted notifications)}}
          >Delete</Button>
        </Stack>
      </WithNotifications>
      <ToastNotificationList />
    </template>;
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          "Each button adds a toast. `WithNotifications` stands in for your component, which gets the service with `@service('carbon.notifications')`.",
      },
    },
  },
});

Default.test(
  'shows toasts from the service, newest first, and closes them',
  async ({ canvas, canvasElement, userEvent }) => {
    const element = canvasElement.ownerDocument.querySelector<HTMLElement>(
      '.cds--ember-toast-notification-list',
    )!;
    const list = within(element);

    await userEvent.click(canvas.getByRole('button', { name: 'Upload' }));
    await userEvent.click(canvas.getByRole('button', { name: 'Save' }));
    await waitFor(() => expect(element.children).toHaveLength(2));
    const [first, second] = element.children;

    await expect(first).toHaveTextContent('Changes saved');
    await expect(second).toHaveTextContent('Upload failed');

    await userEvent.click(
      within(second as HTMLElement).getByRole('button', {
        name: 'close notification',
      }),
    );
    await waitFor(() => expect(element.children).toHaveLength(1));

    await userEvent.click(canvas.getByRole('button', { name: 'Delete' }));
    await userEvent.click(list.getByRole('button', { name: 'Undo' }));
    await expect(list.queryByRole('alertdialog')).toBeNull();
  },
);

// Ember-only: the list moves into an open Modal, so its toasts stay usable.
export const OverAModal = meta.story({
  parameters: {
    docs: {
      story: { inline: false, iframeHeight: '640px' },
      description: {
        story:
          'While a `Modal` is open, the list moves into it: a toast raised then shows over the modal and can be read, focused and closed. It moves back when the modal closes. Canceling raises one as it closes. `WithNotifications` stands in for your component, as in the first story.',
      },
    },
  },
  render: () => {
    const state = trackedObject({ open: true });

    const show = () => {
      state.open = true;
    };

    const cancel = (notifications: NotificationService) => {
      state.open = false;
      notifications.info({ title: 'Upload canceled' });
    };

    return <template>
      <Button {{on "click" show}}>Upload files</Button>
      <WithNotifications as |notifications|>
        <Modal
          @open={{state.open}}
          @modalHeading="Upload files"
          @primaryButtonText="Upload"
          @secondaryButtonText="Cancel"
          @onRequestClose={{fn cancel notifications}}
          @onRequestSubmit={{fn failed notifications}}
        >
          <p>Max file size is 10 MB.</p>
        </Modal>
      </WithNotifications>
      <ToastNotificationList />
    </template>;
  },
});

OverAModal.test(
  'shows toasts over an open modal',
  async ({ canvasElement, userEvent }) => {
    const dialog = within(canvasElement.ownerDocument.querySelector('dialog')!);

    await userEvent.click(dialog.getByRole('button', { name: 'Upload' }));
    const close = await dialog.findByRole('button', {
      name: 'close notification',
    });

    await expect(dialog.getByText('Upload failed')).toBeInTheDocument();

    close.focus();
    await expect(close).toHaveFocus();
    await userEvent.click(close);
    await waitFor(() => expect(close).not.toBeInTheDocument());
    await expect(
      canvasElement.ownerDocument.querySelector('dialog'),
    ).toHaveProperty('open', true);

    await userEvent.click(dialog.getByRole('button', { name: 'Cancel' }));
    await expect(
      await within(canvasElement.ownerDocument.body).findByText(
        'Upload canceled',
      ),
    ).toBeVisible();
  },
);
