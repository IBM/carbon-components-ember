import Component from '@glimmer/component';

import EmptyState from './empty-state.gts';
import { PICTOGRAMS } from './pictograms.gts';

import type { EmptyStateSignature } from './empty-state.gts';
import type { PictogramKey } from './pictograms.gts';

// The recipe with a Carbon pictogram: `@illustration` takes a component as
// well as an image's `src`.

export interface EmptyStateWithPictogramIllustrationSignature {
  Args: {
    pictogramKey?: PictogramKey;
    size?: EmptyStateSignature['Args']['size'];
    title?: string;
    subtitle?: string;
    actionText?: string;
    linkText?: string;
    linkHref?: string;
  };
}

export default class EmptyStateWithPictogramIllustration extends Component<EmptyStateWithPictogramIllustrationSignature> {
  get illustration() {
    return PICTOGRAMS[this.args.pictogramKey ?? 'First use'];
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
