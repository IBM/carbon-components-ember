import Component from '@glimmer/component';

import {
  actionFor,
  actionType,
  linkFor,
  secondaryActionFor,
} from './actions.ts';
import { illustration } from './assets.ts';
import EmptyState from './empty-state.gts';

import type { ActionFlags } from './actions.ts';
import type { IllustrationKind } from './assets.ts';
import type { EmptyStateSignature } from './empty-state.gts';

// The six illustration stories (Carbon React's ErrorEmptyState,
// NoDataEmptyState and so on, which differ only in their illustration): the
// recipe with an illustration and the story's flags turned into its
// arguments.

export interface IllustrationEmptyStateSignature {
  Args: ActionFlags & {
    /** Which illustration. */
    kind: IllustrationKind;
    /** Pass `dark` for a dark Carbon theme (g90 and g100). Defaults to `light`. */
    illustrationTheme?: 'light' | 'dark';
    title?: string;
    subtitle?: string;
    headingAs?: EmptyStateSignature['Args']['headingAs'];
    size?: EmptyStateSignature['Args']['size'];
    illustrationDescription?: string;
    /** Called by the buttons. */
    onActionClick?: (event: MouseEvent) => void;
    /** The documentation link's `href`. */
    linkHref?: string;
  };
}

export default class IllustrationEmptyState extends Component<IllustrationEmptyStateSignature> {
  get illustration() {
    return illustration(this.args.kind, this.args.illustrationTheme);
  }

  get title() {
    return this.args.title ?? 'Empty state title';
  }

  get subtitle() {
    return (
      this.args.subtitle ??
      'Description text explaining why this section is empty.'
    );
  }

  get action() {
    return actionFor(actionType(this.args), this.args.onActionClick);
  }

  get secondaryAction() {
    return secondaryActionFor(this.args, this.args.onActionClick);
  }

  get link() {
    return linkFor(this.args, this.args.linkHref);
  }

  <template>
    <EmptyState
      @title={{this.title}}
      @subtitle={{this.subtitle}}
      @headingAs={{@headingAs}}
      @size={{@size}}
      @illustration={{this.illustration}}
      @illustrationDescription={{@illustrationDescription}}
      @action={{this.action}}
      @secondaryAction={{this.secondaryAction}}
      @link={{this.link}}
    />
  </template>
}
