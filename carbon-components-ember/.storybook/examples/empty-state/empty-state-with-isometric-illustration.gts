import Component from '@glimmer/component';

import { ISOMETRIC_ILLUSTRATIONS } from './assets.ts';
import EmptyState from './empty-state.gts';

import type { IsometricKey } from './assets.ts';
import type { EmptyStateSignature } from './empty-state.gts';

// The recipe with one of the isometric illustrations: `@illustration` takes
// the `src` of any image.

export interface EmptyStateWithIsometricIllustrationSignature {
  Args: {
    illustrationKey?: IsometricKey;
    size?: EmptyStateSignature['Args']['size'];
    title?: string;
    subtitle?: string;
    actionText?: string;
    linkText?: string;
    linkHref?: string;
  };
}

export default class EmptyStateWithIsometricIllustration extends Component<EmptyStateWithIsometricIllustrationSignature> {
  get illustration() {
    return ISOMETRIC_ILLUSTRATIONS[this.args.illustrationKey ?? 'No data'];
  }

  get title() {
    return this.args.title ?? 'Get started by adding an asset';
  }

  get subtitle() {
    return (
      this.args.subtitle ??
      'Unlock product insights by adding assets from your system or cloud environment.'
    );
  }

  get action() {
    const { actionText } = this.args;

    return actionText ? { text: actionText } : undefined;
  }

  get link() {
    const { linkText, linkHref } = this.args;

    return linkText && linkHref
      ? { text: linkText, href: linkHref }
      : undefined;
  }

  <template>
    <EmptyState
      @size={{@size}}
      @illustration={{this.illustration}}
      @title={{this.title}}
      @subtitle={{this.subtitle}}
      @action={{this.action}}
      @link={{this.link}}
    />
  </template>
}
