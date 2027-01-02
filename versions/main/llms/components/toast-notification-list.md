# Notifications/ToastNotificationList

Shows toasts from anywhere in an app. Render a `ToastNotificationList` once, in the application template, and add toasts through the `carbon.notifications` service: `info`, `success`, `warning` and `error` take a `ToastNotification`'s arguments and return the toast, `add` takes its `kind` too, and `remove` and `clear` close toasts. A toast with an `actionButtonLabel` is an `ActionableNotification`, which takes focus. A toast's `attributes` go on its element, for an `id` or a `data-test-` attribute to find it by, and its `content` is a component rendered in it, after its text, as Carbon React's children: rich text, or a link in a toast with an action. Toasts stack at the top right, newest first; while a `Modal` is open, the list moves into it. `info` and `success` toasts close after 5 seconds unless they set a `timeout`; errors, warnings and toasts with an action stay until closed.

```js
import { ToastNotificationList } from 'carbon-components-ember/components';
```

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

Each button adds a toast. `WithNotifications` stands in for your component, which gets the service with `@service('carbon.notifications')`.

```gts
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Link,
  Stack,
  ToastNotificationList,
} from 'carbon-components-ember/components';

import type { TOC } from '@ember/component/template-only';
import type NotificationService from 'carbon-components-ember/services/notifications';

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

<template>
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
</template>
```

### Over A Modal

While a `Modal` is open, the list moves into it: a toast raised then shows over the modal and can be read, focused and closed. It moves back when the modal closes. Canceling raises one as it closes. `WithNotifications` stands in for your component, as in the first story.

```gts
import { trackedObject } from '@ember/reactive/collections';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import {
  Button,
  Modal,
  ToastNotificationList,
} from 'carbon-components-ember/components';

import type NotificationService from 'carbon-components-ember/services/notifications';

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

const state = trackedObject({ open: true });

const show = () => {
  state.open = true;
};

const cancel = (notifications: NotificationService) => {
  state.open = false;
  notifications.info({ title: 'Upload canceled' });
};

<template>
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
</template>
```
