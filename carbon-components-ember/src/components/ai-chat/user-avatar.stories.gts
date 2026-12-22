import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';
import { profileImage } from '#storybook/fixtures/user-avatar.ts';
import UserAvatar from './user-avatar.gts';

// Mirrors `@carbon/ai-chat-components`' `user-avatar.stories.js`
// (`Preview/Message item shell/User avatar`: Default, WithInitial,
// WithIcon). Upstream's `carbonTheme` arg isn't ported: the Storybook
// toolbar's theme switcher applies Carbon's theme classes instead.

const meta = preview.meta({
  title: 'AI Chat/Message item shell/User avatar',
  component: UserAvatar,
  parameters: {
    docs: {
      description: {
        component:
          '`UserAvatar` shows a person as a profile image, the first letter of their name, or a default user icon. A missing or failed image falls back to the initial, and a name with no usable initial (any character outside U+0020 to U+00FE, or no name) falls back to the icon. `@label` names the avatar for assistive technology; without it the avatar is hidden from it.',
      },
    },
  },
  argTypes: {
    name: { control: 'text' },
    image: { control: 'text' },
    label: { control: 'text' },
    width: { control: 'text' },
    height: { control: 'text' },
  },
  args: {
    name: 'Alice',
    image: profileImage,
    label: 'Agent avatar',
    width: '',
    height: '',
  },
});

export const Default = meta.story();

Default.test('shows the image', async ({ canvas }) => {
  await expect(canvas.getByRole('img', { name: 'Agent avatar' })).toBeVisible();
});

export const WithInitial = meta.story({
  args: { image: '' },
});

WithInitial.test('falls back to the initial', async ({ canvas }) => {
  await expect(
    canvas.getByRole('img', { name: 'Agent avatar' }),
  ).toHaveTextContent('A');
});

export const WithIcon = meta.story({
  args: { name: '', image: '' },
});

WithIcon.test('falls back to the icon', async ({ canvas }) => {
  const avatar = canvas.getByRole('img', { name: 'Agent avatar' });

  await expect(avatar).toHaveTextContent('');
  await expect(avatar.querySelector('svg')).not.toBeNull();
});
