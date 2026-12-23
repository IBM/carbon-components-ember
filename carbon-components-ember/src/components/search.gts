import Component from '@glimmer/component';
import { guidFor } from '@ember/object/internals';
import { tracked } from '@glimmer/tracking';
import { concat } from '@ember/helper';
import { registerDestructor } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
import { afterRender } from '../utils/after-render.ts';
import { textDefaults } from '../utils/translator.ts';
import { stopKey } from '../utils/keyboard.ts';
import Close from './icons/close.ts';
import SearchIcon from './icons/search.ts';

import type Owner from '@ember/owner';
import type { IconComponent } from './icon.gts';

export interface SearchSignature {
  Args: {
    /**
     * Classes for the wrapper, as Carbon React's `className`. `class` and the
     * other attributes go on the `<input>`.
     */
    className?: string;
    /** Called once the field is cleared, with its close button or Escape. */
    onClear?: () => void;
    /** The field's label, which is visually hidden and names the input. */
    labelText?: string;
    /** The field's value. A new one replaces what was typed. */
    value?: string;
    /** The field's initial value, when it isn't controlled by `@value`. */
    defaultValue?: string;
    /** The field's height. Defaults to `'md'`. */
    size?: 'xs' | 'sm' | 'md' | 'lg';
    /**
     * Gives the search a table toolbar search's styles: expandable when true,
     * persistent when false. Leave it out for a plain search.
     */
    expandable?: boolean;
    /**
     * Whether the search is expanded. Collapsed, it hides its clear button,
     * as in Carbon React. An expandable search shows it as expanded; when
     * set, that is yours to keep, and without it, pressing the search
     * expands it, and pressing outside it collapses it again while it is
     * empty.
     */
    isExpanded?: boolean;
    /** The magnifier's icon. Defaults to the search icon. */
    renderIcon?: IconComponent;
    /**
     * `true` to use the light version.
     * @deprecated Use `Layer` to place it on a different background.
     */
    light?: boolean;
    /** `true` to disable the field. */
    disabled?: boolean;
    /** The `id` of the `<input>`. Defaults to a generated one. */
    id?: string;
    /** The clear button's label. Defaults to "Clear search input". */
    closeButtonLabelText?: string;
  };
  Element: HTMLInputElement;
}

export default class Search extends Component<SearchSignature> {
  @tracked isActive: boolean = false;
  // What was typed shows until `@value` changes, so a controlled value that
  // catches up later doesn't hide it.
  @tracked typed?: string;
  #defaultValue = this.args.defaultValue;
  #input?: HTMLInputElement;
  #stopListening?: () => void;

  defaultText = textDefaults(this, 'search', {
    'close-button-label-text': 'Clear search input',
    placeholder: 'Search',
  });

  get closeButtonLabelText() {
    return (
      this.args.closeButtonLabelText ||
      this.defaultText('close-button-label-text')
    );
  }

  constructor(owner: Owner, args: SearchSignature['Args']) {
    super(owner, args);
    registerDestructor(this, () => this.#stopListening?.());
  }

  get value() {
    return this.typed ?? this.args.value ?? this.#defaultValue ?? '';
  }

  // An empty initial value renders no `value` attribute, as in Carbon React.
  get boundValue() {
    return this.value === '' ? undefined : this.value;
  }

  get isExpanded() {
    return this.args.isExpanded ?? this.isActive;
  }

  // The table toolbar's classes, for a search that sets `@expandable`.
  // Carbon React's Search renders none: their styles take its border away.
  get toolbarClasses() {
    const { expandable } = this.args;

    if (expandable === undefined) {
      return undefined;
    }

    const container = expandable
      ? 'cds--toolbar-search-container-expandable'
      : 'cds--toolbar-search-container-persistent';

    return this.isExpanded
      ? `${container} cds--toolbar-search-container-active`
      : container;
  }

  get isClearHidden() {
    return !this.hasInput || this.args.isExpanded === false;
  }

  get hasInput() {
    return this.value !== '';
  }

  get guid() {
    return guidFor(this);
  }

  get inputId() {
    return this.args.id ?? `search__input-${this.guid}`;
  }

  registerInput = modifier((input: HTMLInputElement) => {
    this.#input = input;
  });

  // Runs again whenever `@value` changes, even back to an earlier value. It
  // reads `typed` after the render, so typing doesn't run it.
  followValue = modifier(
    (_input: HTMLInputElement, [value]: [value: string | undefined]) => {
      void value;
      afterRender(this, () => {
        if (this.typed !== undefined) {
          this.typed = undefined;
        }
      });
    },
  );

  handleInput = (event: Event) => {
    this.typed = (event.target as HTMLInputElement).value;
  };

  // As in Carbon React: the empty value goes through an `input` event, then
  // `@onClear` is called, and focus stays in the field.
  clear = () => {
    const input = this.#input;

    if (!input) {
      return;
    }

    input.value = '';
    input.dispatchEvent(new Event('input', { bubbles: true }));
    this.args.onClear?.();
    input.focus();
  };

  handleKeyDown = (event: KeyboardEvent) => {
    if (event.defaultPrevented) {
      return;
    }

    if (event.key !== 'Escape' || !this.#input?.value) {
      return;
    }

    // Clearing the field is all Escape does, so a Modal around it stays open.
    stopKey(event);
    this.clear();
  };

  activate = (mouseEvent: Event) => {
    // Only the toolbar's classes show it.
    if (this.isActive || this.args.expandable === undefined) {
      return;
    }

    const element = mouseEvent.target as HTMLDivElement;

    this.isActive = true;

    // The press that activated the search reaches this listener too, from
    // inside `element`, so it's ignored.
    const listener = (event: MouseEvent) => {
      let target = event.target as Element | null;

      if (target?.shadowRoot) {
        target = target.shadowRoot.elementFromPoint(event.x, event.y);
      }

      if (element.contains(target)) {
        return;
      }

      if (this.value) {
        return;
      }

      this.isActive = false;
      this.#stopListening?.();
    };

    document.addEventListener('mousedown', listener);

    this.#stopListening = () => {
      document.removeEventListener('mousedown', listener);
      this.#stopListening = undefined;
    };
  };

  <template>
    <div
      role="search"
      aria-labelledby="search-input-label-{{this.guid}}"
      class="cds--search
        {{if @size (concat 'cds--search--' @size)}}
        {{if @size (concat 'cds--layout--size-' @size)}}
        {{if @light 'cds--search--light'}}
        {{if @disabled 'cds--search--disabled'}}
        {{this.toolbarClasses}}
        {{@className}}"
    >
      <div class="cds--search-magnifier" tabindex="-1">
        {{#let (if @renderIcon @renderIcon SearchIcon) as |Magnifier|}}
          <Magnifier @svgClass="cds--search-magnifier-icon" />
        {{/let}}
      </div>
      <label
        id="search-input-label-{{this.guid}}"
        for={{this.inputId}}
        class="cds--label"
      >
        {{~@labelText~}}
      </label>
      <input
        placeholder={{this.defaultText "placeholder"}}
        type="search"
        autocomplete="off"
        disabled={{@disabled}}
        ...attributes
        class="cds--search-input"
        id={{this.inputId}}
        value={{this.boundValue}}
        {{this.registerInput}}
        {{this.followValue @value}}
        {{on "input" this.handleInput}}
        {{on "keydown" this.handleKeyDown}}
        {{! eslint-disable-next-line ember/template-no-pointer-down-event-binding }}
        {{on "mousedown" this.activate}}
      />
      <button
        class="cds--search-close
          {{if this.isClearHidden 'cds--search-close--hidden'}}"
        title={{this.closeButtonLabelText}}
        aria-label={{this.closeButtonLabelText}}
        type="button"
        disabled={{@disabled}}
        {{on "click" this.clear}}
      >
        <Close @size="16" />
      </button>
    </div>
  </template>
}
