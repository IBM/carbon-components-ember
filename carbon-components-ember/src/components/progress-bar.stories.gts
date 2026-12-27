import { trackedObject } from '@ember/reactive/collections';
import { modifier } from 'ember-modifier';
import { expect } from 'storybook/test';

import { withLayer } from '#storybook/decorators.gts';
import preview from '#storybook/preview.ts';
import ProgressBar from './progress-bar.gts';

const meta = preview.meta({
  title: 'Components/ProgressBar',
  component: ProgressBar,
  parameters: {
    docs: {
      description: {
        component:
          'A progress bar shows how far a process, such as an upload, has got. Leave `@value` out for an indeterminate bar, when how long it takes is unknown.\n\n[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/progress-bar.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/progress-bar/usage) | [Accessibility](https://www.carbondesignsystem.com/components/progress-bar/accessibility)',
      },
    },
  },
  args: {
    helperText: '75 MB of 100 MB',
    hideLabel: false,
    label: 'Uploading files',
    max: 100,
    size: 'big',
    status: 'active',
    type: 'default',
    value: 75,
  },
  argTypes: {
    hideLabel: { control: 'boolean' },
    size: { control: 'select', options: ['small', 'big'] },
    status: {
      control: 'select',
      options: ['active', 'finished', 'error'],
    },
    type: { control: 'select', options: ['default', 'inline', 'indented'] },
  },
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`ProgressBar` shows how far a task has come: `@value` out of `@max`, with a `@label` and `@helperText`.',
      },
    },
  },
});

Default.test('exposes its value as a progressbar', async ({ canvas }) => {
  const bar = canvas.getByRole('progressbar', { name: 'Uploading files' });

  await expect(bar).toHaveAttribute('aria-valuenow', '75');
  await expect(bar).toHaveAttribute('aria-valuemax', '100');
});

export const Indeterminate = meta.story({
  args: {
    helperText: 'Preparing files...',
    label: 'Preparing upload',
    value: undefined,
  },
});

const SIZE = 728;

// Simulates a download: waits a moment, then advances in random steps until
// it reaches `max`, and stops when the story is torn down.
export const Determinate = meta.story({
  args: {
    label: 'Exporting data',
    max: SIZE,
  },
  // A slow screenshot would catch the download at a random point.
  parameters: { screenshot: { disable: true } },
  render: (args) => {
    const state = trackedObject({ progress: 0 });
    const simulate = modifier(() => {
      let interval: ReturnType<typeof setInterval> | undefined;
      const start = setTimeout(() => {
        interval = setInterval(() => {
          state.progress = Math.min(SIZE, state.progress + Math.random() * 8);

          if (state.progress >= SIZE) {
            clearInterval(interval);
          }
        }, 50);
      }, 3000);

      return () => {
        clearTimeout(start);
        clearInterval(interval);
      };
    });
    const value = () => (state.progress > 0 ? state.progress : undefined);
    const status = () => (state.progress >= SIZE ? 'finished' : 'active');

    const helperText = () => {
      if (state.progress >= SIZE) {
        return 'Done';
      }

      if (state.progress > 0) {
        return `${state.progress.toFixed(1)}MB of ${SIZE}MB`;
      }

      return 'Fetching assets...';
    };

    return <template>
      <div {{simulate}}>
        <ProgressBar
          @value={{(value)}}
          @max={{SIZE}}
          @status={{(status)}}
          @label={{args.label}}
          @helperText={{(helperText)}}
          @size={{args.size}}
          @type={{args.type}}
          @hideLabel={{args.hideLabel}}
        />
      </div>
    </template>;
  },
});

export const ErrorStatus = meta.story({
  args: {
    status: 'error',
    helperText: 'Upload failed',
  },
});

export const FinishedStatus = meta.story({
  args: {
    status: 'finished',
    size: 'small',
    value: 100,
    helperText: 'Done',
  },
});

export const Inline = meta.story({
  args: {
    label: 'inline',
    type: 'inline',
    value: 50,
    helperText: undefined,
  },
});

export const Indented = meta.story({
  args: {
    label: 'indented',
    type: 'indented',
    value: 50,
  },
});

export const WithLayer = Default.extend({
  args: { value: 42 },
  decorators: [withLayer],
  parameters: {
    docs: {
      description: {
        story:
          '`ProgressBar` on the background and inside two nested `Layer`s.',
      },
    },
  },
});
