import Component from '@glimmer/component';

import Button from '../../../src/components/button.gts';
import Link from '../../../src/components/link.gts';

import './empty-state.css';

import type { ButtonSignature } from '../../../src/components/button.gts';
import type { IconComponent } from '../../../src/components/icon.gts';
import type { LinkSignature } from '../../../src/components/link.gts';

// The `EmptyState` component recipe from Carbon React's examples/EmptyState,
// built from the addon's own `Button` and `Link`. Copy it and its stylesheet
// into your app, and import the components from the package, not by path:
//
//   import { Button, Link } from 'carbon-components-ember/components';
//
//   import type { ButtonSignature } from 'carbon-components-ember/components/button';
//   import type { IconComponent } from 'carbon-components-ember/components/icon';
//   import type { LinkSignature } from 'carbon-components-ember/components/link';

/** A button under the subtitle. */
export interface EmptyStateAction extends Pick<
  ButtonSignature['Args'],
  'iconDescription' | 'renderIcon'
> {
  text: string;
  /** Defaults to `tertiary` for `@action` and `ghost` for `@secondaryAction`. */
  kind?: 'primary' | 'secondary' | 'tertiary' | 'ghost';
  onClick?: (event: MouseEvent) => void;
}

/** A link under the buttons. */
export interface EmptyStateLink extends Pick<
  LinkSignature['Args'],
  'href' | 'target'
> {
  text: string;
  href: string;
}

export interface EmptyStateSignature {
  Element: HTMLDivElement;
  Args: {
    /** A button under the subtitle, shown when it has `text`. */
    action?: EmptyStateAction;
    /** The heading's element. Defaults to `h3`. */
    headingAs?: 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6';
    /**
     * The illustration: the `src` of an image, or a component such as a
     * Carbon pictogram.
     */
    illustration?: string | IconComponent;
    /**
     * The illustration's text: an image's `alt`, a component's `@ariaLabel`.
     * Defaults to `@title`.
     */
    illustrationDescription?: string;
    /** A link under the buttons, shown when it has `text` and `href`. */
    link?: EmptyStateLink;
    /** A button next to `@action`, shown when it has `text`. */
    secondaryAction?: EmptyStateAction;
    /** Sets the illustration's and the text's size. Defaults to `md`. */
    size?: 'md' | 'sm';
    /** Plain subtitle text. A `<:subtitle>` block takes rich content. */
    subtitle?: string;
    title: string;
  };
  Blocks: {
    /** Custom content at the end of the content, as React's `children`. */
    default: [];
    /** Rich content in place of `@subtitle`. */
    subtitle: [];
  };
}

export default class EmptyState extends Component<EmptyStateSignature> {
  get size() {
    return this.args.size ?? 'md';
  }

  get headingAs() {
    return this.args.headingAs ?? 'h3';
  }

  get illustrationLabel() {
    return this.args.illustrationDescription ?? this.args.title;
  }

  get image() {
    const { illustration } = this.args;

    return typeof illustration === 'string' ? illustration : undefined;
  }

  get Illustration() {
    const { illustration } = this.args;

    return typeof illustration === 'string' ? undefined : illustration;
  }

  get hasActions() {
    return Boolean(this.args.action?.text || this.args.secondaryAction?.text);
  }

  clickAction = (event: MouseEvent) => this.args.action?.onClick?.(event);

  clickSecondaryAction = (event: MouseEvent) =>
    this.args.secondaryAction?.onClick?.(event);

  <template>
    <div class="cds--empty-state cds--empty-state--{{this.size}}" ...attributes>
      {{~#if this.image~}}
        <img
          src={{this.image}}
          alt={{this.illustrationLabel}}
          class="cds--empty-state__illustration--{{this.size}}"
        />
      {{~/if~}}
      {{~#let this.Illustration as |Illustration|~}}
        {{~#if Illustration~}}
          <Illustration
            @svgClass="cds--empty-state__illustration--{{this.size}}"
            @ariaLabel={{this.illustrationLabel}}
          />
        {{~/if~}}
      {{~/let~}}
      <div class="cds--empty-state__content">
        {{~#let (element this.headingAs) as |Heading|~}}
          <Heading
            class="cds--empty-state__heading cds--empty-state__heading--{{this.size}}"
          >{{@title}}</Heading>
        {{~/let~}}
        {{~#if (or @subtitle (has-block "subtitle"))~}}
          <div
            class="cds--empty-state__subtitle{{if
                (eq this.size 'sm')
                ' cds--empty-state__subtitle--sm'
              }}"
          >
            {{~#if (has-block "subtitle")~}}
              {{~yield to="subtitle"~}}
            {{~else~}}
              {{~@subtitle~}}
            {{~/if~}}
          </div>
        {{~/if~}}
        {{~#if this.hasActions~}}
          <div class="cds--empty-state__actions">
            {{~#if @action.text~}}
              <Button
                class="cds--empty-state__action"
                @kind={{or @action.kind "tertiary"}}
                @renderIcon={{@action.renderIcon}}
                @iconDescription={{@action.iconDescription}}
                @size="sm"
                {{on "click" this.clickAction}}
              >{{@action.text}}</Button>
            {{~/if~}}
            {{~#if @secondaryAction.text~}}
              <Button
                class="cds--empty-state__action"
                @kind={{or @secondaryAction.kind "ghost"}}
                @renderIcon={{@secondaryAction.renderIcon}}
                @iconDescription={{@secondaryAction.iconDescription}}
                @size="sm"
                {{on "click" this.clickSecondaryAction}}
              >{{@secondaryAction.text}}</Button>
            {{~/if~}}
          </div>
        {{~/if~}}
        {{~#if (and @link.text @link.href)~}}
          <Link
            class="cds--empty-state__link"
            @href={{@link.href}}
            @target={{@link.target}}
          >{{@link.text}}</Link>
        {{~/if~}}
        {{~yield~}}
      </div>
      {{~! The tilde removes the whitespace before the closing tag, which React doesn't render. ~}}
    </div>
  </template>
}
