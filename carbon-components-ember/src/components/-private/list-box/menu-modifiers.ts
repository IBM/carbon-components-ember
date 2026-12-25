/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { flip, hide, size } from '@floating-ui/dom';
import { modifier } from 'ember-modifier';
import { clippingBoundary, float } from '../../../utils/floating.ts';

/**
 * When `enabled`, floats the open menu below or above its field (the ListBox
 * it's in), as wide as it, as Carbon React does when it auto-aligns or has
 * `enable-v12-dynamic-floating-styles`. `autoAlign` flips it to the side with
 * room and hides it with its field; without `flipCrossAxis`, as in the
 * multi-selects, overflow to the left or right doesn't flip it. `fitHeight`
 * keeps it within the room on its side.
 */
export const positionMenu = modifier(
  (
    menu: HTMLElement,
    _positional: [],
    {
      enabled,
      placement,
      autoAlign = true,
      flipCrossAxis = true,
      fitHeight = false,
    }: {
      enabled: boolean;
      placement: 'top' | 'bottom';
      autoAlign?: boolean;
      flipCrossAxis?: boolean;
      fitHeight?: boolean;
    },
  ) => {
    const field = menu.parentElement;

    if (!enabled || !field) {
      return;
    }

    let active = true;
    // Derived on each update: a Modal opening in the same render isn't in
    // the top layer yet when this runs.
    const boundary = () => ({ boundary: clippingBoundary(field) });

    // Carbon's `cds--list-box--up` sets the menu's bottom, which would
    // stretch it down to there once it floats.
    menu.style.setProperty('inset-block-end', 'auto');
    const stop = float(field, menu, {
      placement,
      middleware: [
        autoAlign && flip({ crossAxis: flipCrossAxis }),
        fitHeight &&
          size(() => ({
            ...boundary(),
            apply: ({ availableHeight }) => {
              if (active) {
                menu.style.maxHeight = `${availableHeight}px`;
              }
            },
          })),
        autoAlign && hide(boundary),
      ],
      onUpdate: () => {
        menu.style.width = `${field.clientWidth}px`;
      },
    });

    return () => {
      active = false;
      stop();
      menu.style.removeProperty('width');
      menu.style.removeProperty('max-height');
      menu.style.removeProperty('inset-block-end');
    };
  },
);

/** Keeps the highlighted item in view, as Carbon React does. */
export const scrollToHighlighted = modifier(
  (menu: HTMLElement, [index]: [index: number]) => {
    menu
      .querySelectorAll(':scope > :not(.cds--list-box__menu-divider)')
      [index]?.scrollIntoView({ block: 'nearest' });
  },
);

/**
 * While `open`, calls `onPress` for a press anywhere else on the page, as
 * downshift does: a menu `@open` opened has no focus to lose.
 */
export const onPressElsewhere = modifier(
  (
    field: HTMLElement,
    [open, onPress]: [open: boolean, onPress: () => void],
  ) => {
    if (!open) {
      return;
    }

    const handlePress = (event: MouseEvent) => {
      if (!event.composedPath().includes(field)) {
        onPress();
      }
    };

    document.addEventListener('mousedown', handlePress, true);

    return () => {
      document.removeEventListener('mousedown', handlePress, true);
    };
  },
);
