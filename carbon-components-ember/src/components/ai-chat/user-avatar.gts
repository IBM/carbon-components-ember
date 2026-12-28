/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { modifier } from 'ember-modifier';
import style from 'ember-style-modifier';
import { afterRender } from '../../utils/after-render.ts';
import UserAvatarIcon from '../icons/user-avatar.ts';
import './user-avatar.scss';

// A name of only U+0020 to U+00FE can use its first character as an initial;
// browsers can't detect Latin script, so any other name gets the icon.
const INITIAL_PATTERN = /^[\x20-\xFE]+$/;

export interface UserAvatarSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The user's name. Its first character is the fallback initial when the
     * name only has characters from U+0020 to U+00FE. Any other name, or no
     * name, shows the user icon.
     */
    name?: string;
    /**
     * URL of the profile image. If it fails to load, the avatar shows the
     * initial or icon. Changing the URL, even back to one that failed, tries it again.
     */
    image?: string;
    /** Accessible label for the avatar. Without one it is hidden from assistive technology. */
    label?: string;
    /**
     * Width as a CSS length, such as `48px`.
     * @default '2rem'
     */
    width?: string;
    /**
     * Height as a CSS length, such as `48px`.
     * @default '2rem'
     */
    height?: string;
  };
}

/**
 * Shows a person as a profile image, the first letter of their name, or a
 * default user icon, in that order of preference.
 *
 * Ember port of `@carbon/ai-chat-components`'
 * [`cds-aichat-user-avatar`](https://github.com/carbon-design-system/carbon-ai-chat/tree/main/packages/ai-chat-components/src/components/user-avatar).
 */
export default class UserAvatar extends Component<UserAvatarSignature> {
  @tracked imageFailed = false;

  get showImage() {
    return Boolean(this.args.image) && !this.imageFailed;
  }

  // Runs again whenever `@image` changes, even back to an earlier value, and
  // forgets the failure after the render, as upstream does on every change.
  followImage = modifier(
    (_element: HTMLElement, [image]: [image: string | undefined]) => {
      void image;
      afterRender(this, () => {
        if (this.imageFailed) {
          this.imageFailed = false;
        }
      });
    },
  );

  get hasInitial() {
    return INITIAL_PATTERN.test(this.args.name ?? '');
  }

  get initial() {
    return (this.args.name ?? '').trim().charAt(0);
  }

  onImageError = () => {
    this.imageFailed = true;
  };

  <template>
    <div
      class="cds-aichat-user-avatar"
      {{this.followImage @image}}
      {{style inline-size=@width block-size=@height}}
      ...attributes
    >
      {{#if this.showImage}}
        <img
          class="cds-aichat-user-avatar__image"
          src={{@image}}
          alt={{or @label ""}}
          {{on "error" this.onImageError}}
        />
      {{else if this.hasInitial}}
        <div
          class="cds-aichat-user-avatar__initial"
          role={{if @label "img"}}
          aria-label={{@label}}
          aria-hidden={{unless @label "true"}}
        >
          <div class="cds-aichat-user-avatar__letter">{{this.initial}}</div>
        </div>
      {{else}}
        <div
          class="cds-aichat-user-avatar__icon"
          role={{if @label "img"}}
          aria-label={{@label}}
          aria-hidden={{unless @label "true"}}
        >
          <UserAvatarIcon
            @size="32"
            @svgClass="cds-aichat-user-avatar__icon-svg"
          />
        </div>
      {{/if}}
    </div>
  </template>
}
