import { tracked } from '@glimmer/tracking';

/** The text direction toolbar, as in Carbon React's Storybook. */
export const directionGlobalType = {
  description: 'Set the text direction for the story',
  toolbar: {
    title: 'Text direction',
    icon: 'transfer' as const,
    items: [
      { value: 'auto', title: 'auto', right: '🔄' },
      { value: 'ltr', title: 'left-to-right (ltr)', right: '➡️' },
      { value: 'rtl', title: 'right-to-left (rtl)', right: '⬅️' },
    ],
  },
};

/**
 * Sets the page's text direction to the toolbar's, as Carbon React's
 * Storybook does: on the document, so menus, toasts and other content that
 * renders outside the story follow it too.
 */
export function configureDirection(global: unknown) {
  const direction = global === 'rtl' || global === 'auto' ? global : 'ltr';

  document.documentElement.dir = direction;

  if (current.value !== direction) {
    current.value = direction;
  }
}

const current = tracked<'auto' | 'ltr' | 'rtl'>('ltr');

export const isRightToLeft = () => current.value === 'rtl';
