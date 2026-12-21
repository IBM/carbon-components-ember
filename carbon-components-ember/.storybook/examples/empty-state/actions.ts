import Add from '../../../src/components/icons/add.ts';

import type { EmptyStateAction, EmptyStateLink } from './empty-state.gts';

// What the stories' boolean flags turn into: the `@action`, `@secondaryAction`
// and `@link` of the recipe, as Carbon React's story helpers do.

export interface ActionFlags {
  /** Show a text action button. */
  WithAction?: boolean;
  /** Show an icon action button. */
  WithActionIconButton?: boolean;
  /** Show primary and secondary action buttons. */
  WithSecondaryAction?: boolean;
  /** Show a documentation link. */
  WithLink?: boolean;
  /** Show an icon action button combined with a documentation link. */
  WithActionAndLink?: boolean;
}

export type ActionType = 'none' | 'text' | 'icon';

/** The flags win over an `actionType` of the story's own. */
export function actionType(
  flags: ActionFlags,
  fallback: ActionType = 'none',
): ActionType {
  if (flags.WithActionAndLink || flags.WithActionIconButton) {
    return 'icon';
  }

  if (flags.WithSecondaryAction || flags.WithAction) {
    return 'text';
  }

  return fallback;
}

export function actionFor(
  type: ActionType,
  onClick?: (event: MouseEvent) => void,
): EmptyStateAction | undefined {
  if (type === 'none') {
    return undefined;
  }

  if (type === 'icon') {
    return {
      text: 'Create new',
      onClick,
      renderIcon: Add,
      iconDescription: 'Add icon',
    };
  }

  return { text: 'Create new', onClick };
}

export function secondaryActionFor(
  flags: ActionFlags,
  onClick?: (event: MouseEvent) => void,
): EmptyStateAction | undefined {
  return flags.WithSecondaryAction
    ? { text: 'Learn more', onClick }
    : undefined;
}

export function linkFor(
  flags: ActionFlags,
  href = 'https://www.carbondesignsystem.com',
): EmptyStateLink | undefined {
  if (!flags.WithActionAndLink && !flags.WithLink) {
    return undefined;
  }

  return {
    text: 'View documentation',
    href,
    target: flags.WithLink ? '_blank' : undefined,
  };
}
