import preview from '#storybook/preview.ts';
import FullPageError from './full-page-error.gts';
import Link from './link.gts';

import '#storybook/styles/full-page-error.css';

import type { FullPageErrorSignature } from './full-page-error.gts';

// Mirrors Carbon React's FullPageError stories, which v12 publishes. Parity
// gap: they frame the page with a UI Shell header and breadcrumbs; these show
// the error on its own.

const meta = preview.type<{ args: FullPageErrorSignature['Args'] }>().meta({
  title: 'Components/FullPageError',
  component: FullPageError,
  parameters: {
    layout: 'fullscreen',
    docs: {
      description: {
        component:
          'A whole page telling people the page they asked for isn\'t available, as Carbon React\'s `FullPageError`, which it exports from v12: usually a wrong URL (`@kind="404"`) or missing permissions (`@kind="403"`); `custom`, the default, fits any other error. Import it from `carbon-components-ember/components`. It takes a `@label`, `@title` and `@description`, and its block goes under them, for links back into the app.',
      },
    },
  },
  args: {
    kind: 'custom' as FullPageErrorSignature['Args']['kind'],
    title: '[Error title]',
    label: 'Error ###',
    description:
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam.',
  },
  argTypes: {
    kind: { control: 'select', options: ['403', '404', 'custom'] },
  },
  render: (args: FullPageErrorSignature['Args']) => <template>
    <div class="full-page-error-story__viewport">
      <FullPageError
        @kind={{args.kind}}
        @label={{args.label}}
        @title={{args.title}}
        @description={{args.description}}
      >
        <Link @size="lg" @href="/">– Forwarding Link 1</Link>
        <br />
        <Link @size="lg" @href="/">– Forwarding Link 2</Link>
      </FullPageError>
    </div>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`@kind="custom"`, the default, fits any error that isn\'t a 403 or a 404. `@label`, `@title` and `@description` set its text.',
      },
    },
  },
});

export const Error403 = meta.story({
  name: '403',
  args: {
    kind: '403',
    title: 'Access denied',
    label: 'Error 403',
    description:
      'You are not authorized to access the requested page. Please verify that you are logged in to the hosting environment and your access permissions are correct.',
  },
});

export const Error404 = meta.story({
  name: '404',
  args: {
    kind: '404',
    title: 'Page not found',
    label: 'Error 404',
    description:
      'The page you requested has moved or is unavailable, or the specified URL is not valid. Please check the URL or search the site for the requested content.',
  },
});
