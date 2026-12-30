# Codebase Conventions

The conventions and patterns of the carbon-components-ember codebase, for people and AI agents alike. [CONTRIBUTING.md](CONTRIBUTING.md) covers setup and the workflow.

## Project Overview

**carbon-components-ember** is an Ember.js implementation of IBM's Carbon Design System components, maintaining parity with the React implementation.

- **Repository**: <https://github.com/IBM/carbon-components-ember>
- **Carbon React Reference**: <https://github.com/carbon-design-system/carbon/tree/main/packages/react>
- **Carbon Storybook**: <https://react.carbondesignsystem.com/>
- **Technology**: Ember.js with Glimmer TypeScript (.gts files), on Ember 7.4 (the current LTS) and later, so `src` uses no API newer than that; CI tests it (`.try.mjs`)
- **Skills for this repo**: procedures for one kind of task live in `.claude/skills/<name>/SKILL.md`; agents that support skills load them when relevant, and any agent can read them. `implement-component` (add or align a component), `upgrade-carbon`, `port-ai-chat-component`. (The skill under `carbon-components-ember/skills/` is a different one: it ships to apps.)

---

## Component Implementation Patterns

### 1. Basic Component Structure

All components follow this pattern. The license header is always the first thing in the file; new imports go below it.

```typescript
/**
 * Copyright IBM Corp. 2016, 2023
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';

export interface ComponentNameSignature {
  Element: HTMLDivElement;
  Args: {
    argName?: string;
  };
  Blocks: {
    default: [];
  };
}

export default class ComponentName extends Component<ComponentNameSignature> {
  <template>
    <div class="cds--component-name" ...attributes>
      {{yield}}
    </div>
  </template>
}
```

### 2. CSS Class Naming Convention

**Always use `cds--` prefix** (Carbon Design System):

```typescript
// ✅ Correct
class="cds--btn-set"
class="cds--aspect-ratio--16x9"

// ❌ Wrong
class="btn-set"
class="carbon-btn-set"
```

### 3. Component Styles

Styles Carbon doesn't provide live next to the component (`list-box-checkbox.scss` beside `list-box-checkbox.gts`), and every component that uses them imports them explicitly (`import './list-box-checkbox.scss';`). Name their classes `cds--ember-<component>`. The build compiles every imported stylesheet into `dist/styles.css` (rollup-plugin-sass), the one stylesheet apps load after Carbon's, and leaves the imports out of the published JS and types, so apps need no Sass. It starts with `src/styles.scss`: what an app's own markup uses from Carbon that its compiled CSS leaves out (type classes, spacing and type tokens on `:root`).

### 4. Component Arguments vs Props

Ember uses `@args` instead of React props:

```typescript
// React
<Button size="lg" kind="primary" />

// Ember
<Button @size="lg" @kind="primary" />
```

Keep Carbon React's prop names and values. Props React inherits from the HTML element (`type`, `onClick`, ...) are plain attributes and `{{on}}` through `...attributes`; take one as an argument only when the component needs its value, as Button does `disabled`. `disabled` is an argument wherever Carbon React takes it, needed or not, so apps don't have to know which components take it as an attribute. An argument's default goes in its doc comment as a `@default` tag, written as code (`@default 'lg'`), not in the prose, which still says what the argument does: the docs and agents show the default in a column of its own. `pnpm --filter dom-parity args --component <Name>` lists a component's differences from React's props, and CI fails on new ones (see `dom-parity/known-arg-differences.json`). Record a deliberate one, such as an attribute Carbon re-declares that the component doesn't need, with its reason in `dom-parity/accepted-arg-differences.json`. AI Chat's components are compared with upstream's elements the same way, as `--component ai-chat/<Name>`.

### 5. Event Handling

Use `{{on}}` instead of React's event props, on components too. A component passes it on through `...attributes`, which must sit on the element Carbon React spreads its rest props onto, where React puts the handler:

```typescript
// React
<Button onClick={save}>Save</Button>

// Ember
<Button {{on "click" this.save}}>Save</Button>
```

Take a callback argument such as `@onClick` only when the component calls it itself: with a payload (NumberInput's steppers, Modal's secondary buttons, AI Chat's FeedbackButtons), from another element or event (FileUploader's remove buttons, MenuItem on Enter and Space), or holding it back (Link while disabled). The arg check skips React's event props that take the event; one it still flags, typed without the event like FileUploaderDropContainer's `onClick`, goes in `dom-parity/accepted-arg-differences.json` with its reason.

### 6. Dynamic Element Types

Use the built-in `element` keyword (Ember 7.1+); it needs no import:

```gts
<template>
  {{#let (element this.elementType) as |Tag|}}
    <Tag class="my-class">{{yield}}</Tag>
  {{/let}}
</template>
```

### 7. Translatable Text

A string the component renders or announces is one callers can change wherever Carbon React lets them: a text prop (`iconDescription`, `closeButtonLabel`) or `translateWithId`. Check for both when building or aligning a component, and never hard-code text React takes. `@translateWithId` gets React's message ids and the arguments it passes, and is typed with an exported `<Name>TranslationId`. The component looks its messages up with `translator()` from `utils/translator.ts`, as `components/number-input.gts` does: `@translateWithId`, then the app's translations (the `carbon.i18n` service), then its English defaults. A text argument's English default goes through `textDefaults()` from the same module, keyed by the argument's name in kebab case (`carbon.modal.close-button-label`), with the argument still first and its `??` or `||` kept: `this.args.closeButtonLabel ?? this.defaultText('close-button-label')`. Text that isn't an argument goes through it too, keyed by what it is (`scroll-left`): lint (`ember/template-no-bare-strings`) fails on English in a shipped template's text, its labelling attributes and the text arguments it passes, but not on a literal passed to a helper inside an attribute (`aria-label={{if x "Left" "Right"}}`) or on English in JavaScript. Add each message to `translations/en.json`, and render the state that sends it in `tests/components/i18n-test.gts`, which checks the two match. A `@locale` defaults to `appLocale(this)` from the same module, which works without the service, so don't inject it. A component that renders a part with messages passes it on (Dropdown to `ListBoxMenuIcon`).

---

## Idiomatic Ember Patterns (Prefer These Over Transliterating React)

Parity means matching Carbon React's **public API surface and behaviour**, not its implementation strategy.

| Carbon React construct | Idiomatic Ember equivalent | Live example in this repo |
| --- | --- | --- |
| `children` inspected/cloned | Yield a contextual component pre-bound (`WithBoundArgs`) or typed subcomponent (`typeof SubComponent`) | `components/data-table.gts`, `components/tree-view.gts` |
| Component passed as a prop | A `ComponentLike` arg, invoked as `<@renderIcon />` | `components/link.gts` |
| A router `Link` passed as `as`/`element` | `@route`, `@models` and `@query`, or `@externalRoute` for an ember-engines engine's external routes, rendered through `-private/router-link.gts` (Ember's `LinkTo`, else `<a href>`); it reaches the app's router from inside an engine | `components/link.gts` |
| A render function (`renderPageSelect`, `renderOverflowTag`) | A named block of the same name, yielding what React passes it: one hash for a props object, positional params for arguments | `components/pagination.gts`, `page-header/page-header-tag-overflow.gts` |
| Component slot (`decorator`, `slug`) | A named block yielding the component pre-bound for the host: `<:decorator as \|AILabel\|>` | `components/tag.gts` |
| An object of props spread onto a part (`action: ButtonProps`) | The keys the component uses, plus `attributes` for the rest, which the `setAttributes` modifier puts on the part; the template binds `attributes.class` itself | `components/-private/action-set.gts` |
| `value` + `defaultValue` + `onChange` | Keep both: `@defaultValue` seeds `@tracked` state, `@value` wins whenever defined | `components/text-input.gts` |
| `useNormalizedInputProps` and the helper, invalid and warning `Text` | `fieldState()` and `<FieldMessage>` from `components/-private/field.gts`, with the control's `aria-*` attributes as that React component sets them; the args come from its `FieldValidationArgs`, `FieldHelperArgs` and `FieldLabelArgs`, and the blocks for a label or text with markup, each named after the argument whose place it takes, from `FieldLabelBlocks`, `FieldValidationBlocks` and `FieldHelperBlocks` | `components/text-input.gts` |
| State/controllable single prop | One arg plus an `ArgState` (`utils/arg-state.ts`), the component's own state until the arg changes; the arg is the source of truth only when it and the change handler are passed | `components/tree-view.gts` |
| `useRef` + `useEffect` DOM listeners | A functional `modifier()` from `ember-modifier` returning its teardown | `modifiers/close-on-outside-click.ts` |
| `useRef` to measure or drive an element | The `captureElement` modifier, handing the element to a class field | `modifiers/capture-element.ts` |
| `<Text>`, as components render their own labels and texts | The element itself with `dir="auto" {{followTextDirection}}`, which a `TextDirection` around it can override and costs a third of rendering `<Text>`; lint enforces the modifier | `components/text-input.gts` |
| `forwardRef`, or a ref a component puts on a child it's given | Yield a `ModifierLike` for the caller to apply to their own element | `components/popover.gts` (`trigger`) |
| A hook returning props to spread onto a component (`useContextMenu`) | A component yielding that component with those args bound, and a modifier for the elements it listens on | `components/context-menu.gts` |
| `createPortal` | `{{#in-element}}` — use the existing `<Portal>` component, which renders into the topmost open Modal (the `carbon.layers` service), as nothing outside it works. A layer that must keep its state as modals open and close moves its element instead. Another `{{#in-element}}`, or an element moved elsewhere, renders a `ContextBridge` (`utils/context.ts`), so context reaches what's in it, as Menu and ToastNotificationList do | `components/portal.gts`, `notification/toast-notification-list.gts` |
| A modal over the page | A native `<dialog>` opened with `showModal()`, rendered in place: the top layer needs no portal or target element. A component inside one that uses an Escape, closing a tooltip or clearing a field, stops and prevents it with `stopKey()` from `utils/keyboard.ts`: the browser sends the dialog a `cancel` for an Escape nothing prevented, and a page can prevent only one `cancel` per user activation | `components/-private/modal-dialog.gts`, which Modal and ComposedModal render |
| `usePresence`: rendered until the exit animation ends | `Presence` from `components/-private/presence.ts`: render while `isPresent`, set `data-exiting` while `isExiting`, and call its `watch` from a modifier on the element. Where Carbon names the component's animations and attribute differently, as Tearsheet's, pass the animations' prefix and set its attribute | `components/modal-presence.gts`, `-private/modal-dialog.gts`, `tearsheet.gts` |
| React context / provider | A service, or the parent component instance yielded down to children. A value any component inside part of the page reads, as `LayerContext` is, is a `Context` from `utils/context.ts`: the provider renders a `ContextProvider`'s markers, the consumer a `ContextConsumer`'s before what reads it | `services/notifications.ts`, `components/layer.gts` |
| A hook that reads a context (`useLayer`, `useTheme`) | A component yielding what the hook returns, with no element of its own | `components/current-layer.gts` |
| `useId` | `guidFor(this)` | `components/tree-view.gts` |
| `useFeatureFlag('…')`, `<FeatureFlags>` | `enabled('…')` on a `ScopedFeatureFlags` (`utils/feature-flags.ts`), whose `marker` renders first: the nearest `<FeatureFlags>`' flags, else the app's, from the `carbon.feature-flags` service | `components/progress-bar.gts` |
| Floating UI positioning hooks | The addon's own `<Popover>`, which yields its `PopoverContent` and a `trigger` modifier for the trigger (`<Popover as \|PopoverContent trigger\|>`) | `components/popover.gts` |
| Debounce/timing | `task({ restartable: true })` + `timeout()` from `ember-concurrency` | `components/dropdown.gts` |
| `document.dir === 'rtl'`, read when it mounts | The `rightToLeft` modifier on the element `...attributes` goes on, which reads its direction once it renders, so a `dir` on it or around it, as `LayoutDirection`'s, counts too | `components/slider.gts` |
| `useMatchMedia` with `@carbon/layout`'s `breakpoints` | `mediaQuery(this, minWidth('lg'))` from `utils/media-query.ts`; never copy a breakpoint's value | `components/tabs/tab-list.gts` |
| `useEffect` cleanup return | `registerDestructor` (or the modifier's teardown function) | `components/tabs/tab.gts` |
| Arrow-key navigation (roving `tabIndex`) | `RovingFocus` from `utils/roving-focus.ts`: its `container` modifier on the list, its `item` modifier on each item; items keep their DOM order | `components/tree-view.gts` |

### 1. Yield Contextual Components instead of Inspecting Children

Yield child components pre-bound with parent-supplied args using `WithBoundArgs`. If the parent needs ordering or child lists (e.g. `Tabs`), let children register themselves with the parent on construction and deregister via `registerDestructor`:

```typescript
import { registerDestructor } from '@ember/destroyable';
import { afterRender } from '../utils/after-render.ts';

import type Owner from '@ember/owner';

export default class Tab extends Component<TabSignature> {
  constructor(owner: Owner, args: TabSignature['Args']) {
    super(owner, args);
    // The parent read its children during this render; register after it.
    afterRender(this, () => {
      this.args.tabs.registerTab(this);
      registerDestructor(this, () => this.args.tabs.unregisterTab(this));
    });
  }
}
```

A yielded child that renders its parent again, as a MenuItem renders its submenu, can't import the parent, which imports it (rollup warns on the cycle): the parent hands over its own class (`<@menu.Submenu>`).

For a cleaner registration example, read the charts: every yielded part extends `charts/-components/chart-part.ts`, which registers with the chart this way, and the chart derives its options and data from the registered parts' args with plain getters. Don't write a template helper that exists for its side effect.

### 2. Accept Components as Args

Type a `renderIcon`-style arg as `IconComponent` from `icon.gts`, never `typeof Icon`, which rejects any icon that isn't an `Icon` subclass. Invoke it as Carbon React does, passing a `@size` only where React passes `size`: icons are 16px by default and render a bare `<svg>`, as `@carbon/icons-react`'s do. Its class is `@svgClass`, as an `IconComponent` takes arguments only: pass the class Carbon React (or, for AI Chat, upstream) passes as `className`, and nothing else. An icon a template names takes `class` and other attributes.

```gts
<@renderIcon />
```

### 3. Model Controlled vs Uncontrolled Explicitly

- **Case A (React `value` + `defaultValue`):** Keep both args. `@defaultValue` seeds private tracked state, and changing it later does nothing; `@value` wins whenever defined. A change the caller doesn't take is undone, so `@value` alone locks the control: put `controlledValue` or `controlledChecked` (`modifiers/`) on a native one, which the browser changes itself.
- **Case B (React has single controllable prop):** Key on the change handler: the arg is the source of truth only when both it and the change handler are passed. Without the handler it sets the state at first and each time it changes, so the control isn't locked; without the arg, the component keeps its own state.
- **A form reset:** put `formReset` (`modifiers/`) on every native control whose `value` or `checked` a template sets: Glimmer sets only the property, so a reset would empty it, whatever `@value` says. Add it to `tests/components/form-reset-test.gts`.

Add a component that keeps state to `tests/components/arg-state-test.gts`, which runs each through both cases.

### 4. Use Modifiers for DOM Work and Refs

Functional or class-based modifiers are Ember's replacement for `useRef` + `useEffect`. When the consumer owns the element that needs the behavior, yield a `ModifierLike` modifier to them.
A function modifier re-runs only for the arguments it reads, since ember-modifier passes it Glimmer's lazy arguments. Destructure every positional it should follow, and `void` one nothing else uses.

### 5. Timing and Destructors

Never use bare `setTimeout`. Use `ember-concurrency` restartable tasks which auto-cancel on component destruction; lint enforces this outside stories. A plain class can hold tasks too: `destroy(this)` from `@ember/destroyable` cancels them, as the AI Chat media providers' `teardown()` does. `settled()` waits for a timer only once it has started, so wrap native async that leads to one (a dynamic `import()`, a fetch) in `waitForPromise` from `@ember/test-waiters`. Wrap a promise that callers share once, where it's made: in development it throws when given one that's already pending. To defer work past the current render (writing state the render read), use `afterRender` from `utils/after-render.ts`, not the run loop. Anything else that must be cleaned up belongs in `registerDestructor` or a modifier teardown.
`settled()` waits for `timeout()`, so a timer tests shouldn't wait out, such as a toast closing itself, uses `rawTimeout()`.

### 6. Signatures

Signatures follow the [Ember guides](https://guides.emberjs.com/release/typescript/core-concepts/invokables/) and [Glint](https://typed-ember.gitbook.io/glint/environments/ember/component-signatures), and must match what the template does. Lint enforces the mechanical parts.

- **Name:** `export interface <Name>Signature`, where `<Name>` is the component's public export name. The class or `TOC` const is named the same. A signature is never a `type` alias.
- **`Args`:** written inline in the signature, after any shared args it intersects (`Args: SharedArgs & { … }`). Code elsewhere refers to them as `<Name>Signature['Args']`; there is no separate `Args` type for one component.
- **Declare each arg, type and helper once.** Copies drift: one gains a value or a doc the others lack. Before writing one, search `src` for it, and import what exists.
  - A group of args several components take is an exported interface, which each signature intersects: `Args: SharedArgs & { … }`.
  - A part, variant or skeleton takes its component's type: `size?: ButtonSignature['Args']['size']`.
  - A union of values follows Carbon React: one type where React declares one (`ListBoxSize`), separate ones where React's values differ.
  - A helper two components need goes in `utils/` or `-private/`, and a modifier in `modifiers/`, not in each component. The barrels export every value a component's file exports or re-exports, so one exported from there is public.
- **`Element`:** the element `...attributes` is spread on.
  - A DOM element gets its own type, a union when branches differ.
  - When spreading onto another component, derive it: `Element: ButtonSignature['Element']`.
  - No `...attributes`, no `Element`. Never write `Element: null`.
- **`...attributes`:** every component spreads it on the element Carbon React spreads its rest props onto (TextInput's `<input>`, Slider's track), or on its root where React spreads none. Where React's `className` styles a different element, take it as `@className`; where it styles that same element, as PasswordInput's does, `class` covers it. Before `...attributes`, an attribute is a default the caller can override, and a caller's undefined one removes it; after it, the component's value wins, and an undefined one removes the caller's. So only what the component must control, such as an `id` its label points at, goes after it; anything a caller may also set, such as TextArea's `maxlength`, goes before. A field's `aria-describedby` goes before too, with `{{describedBy ids}}` (`modifiers/described-by.ts`), which keeps the ids of its messages beside a caller's. A component with no element of its own opts out of `ember/template-require-splattributes` inline, with the reason.
- **`Blocks`:** only the blocks the template yields.
  - Label positional params: `default: [Tab: WithBoundArgs<typeof Tab, 'tabs' | 'list'>]`. The label becomes the block param name in editors and Storybook's "Show code".
  - A yielded hash stays unlabelled, since its keys name its entries.
- **Yielded components:** `typeof X` when yielding the class itself, `WithBoundArgs<typeof X, 'a'>` for `(component X a=…)`.
- **Template-only components:** `const X: TOC<XSignature> = <template>…`.
- **Helpers and modifiers:** helpers are plain functions. Modifiers use `modifier()` with the types written on the function's parameters. Neither needs a signature interface.
- **No `any`, and no YUIDoc tags** (`@argument`, `@type`, `@class`): the types document themselves.

### 7. What NOT to Reach For

- **Referring to a component, icon or modifier by name** (`<Carbon::Tag>`, `{{component "carbon/tag"}}`) - only `services/**` is re-exported into the app tree (`appReexports` in rollup.config.mjs), so import everything else into strict-mode templates.
- **`@ember/render-modifiers`** (`did-insert`, `did-update`) - write a real functional modifier instead.
- **`MutationObserver`** on child DOM nodes - yield contextual components or a `ModifierLike` instead. The exceptions are for what nothing else tells: the text a block renders changing (`-private/text-direction.ts`, Tag's `title`, CodeSnippet's Show more), a keyed `{{#each}}` moving children a parent counts (`modifiers/watch-children.ts`), and one moving what's in the top layer (`watchMoves` in `utils/top-layer.ts`).
- **A `ResizeObserver` per component** - use `observeResize` from `utils/resize-observer.ts`: one shared observer, calling back in the next animation frame, so no callback runs inside the observer's own notification. Lint enforces this.
- **Comparing `scrollHeight` with an element's height** to tell whether a clamp cuts off lines - use `hidesLines` from `utils/truncation.ts`: Firefox counts a tight line's glyphs as overflow. Clamp with `-webkit-line-clamp` alone, never the standard `line-clamp`: WebKit lays nothing out past it, so nothing overflows. Text past a clamp changes no size, so pair `observeResize` with `observeContent` from the same module.
- **`willDestroy()` overrides** - use `registerDestructor` or modifier teardowns.
- **`A()`, `NativeArray`, `pushObject`, `removeObject`, or `set()`** - use plain arrays/objects reassigned through `@tracked`.
- **Classic `Component` + separate `.hbs`** - always use GTS files with `<template>` tags.
- **`this.element`** - go through a modifier.
- **The package's barrels inside `src`** (`icons.ts`, `components.ts`, `ai-chat.ts`, `charts.ts`, `ibm-products.ts`) - they're the public entry points for apps. Inside `src`, import the module itself (`import CheckmarkFilled from './icons/checkmark-filled.ts'`): in dev every module a barrel pulls in is its own request, and `icons.ts` alone re-exports about 2,800 icons. Lint enforces this.
- **Importing a module only for its side effects** (`import './setup.ts';`) - package.json declares only stylesheets and the tests as side effects, so bundlers drop the import, in apps and in the Storybook and test builds. Export a function and call it. Lint enforces this in `src` and `.storybook`.
- **`style` attributes**, static or bound (`trustHTML`, formerly `htmlSafe`, only silences Ember's warning) - strict CSPs block them. Use a class; for values computed from args, return them from a getter and apply it with the `{{style}}` modifier (`ember-style-modifier`), which writes through CSSOM. A modifier runs after the modifiers of the elements inside it, so a component measuring or positioning itself on render won't see its container's `{{style}}` yet: fixed values must be classes. Write vendor-prefixed properties hyphenated (`'-webkit-line-clamp'`); the modifier drops camelCase ones. Both test suites block style attributes (`style-src-attr 'none'`) and `<style>` elements without the page's nonce, and fail on a violation. Pass `cspNonce()` (src/utils/csp-nonce.ts) to any library that injects them, and give a test template's `<style>` `nonce={{nonce}}` from tests/helpers.

---

## Common Pitfalls and Solutions

### ❌ Pitfall 1: Shadowing a Built-in Keyword

Template keywords such as `fn`, `on`, `eq`, and `element` resolve to a same-named JavaScript binding in scope. Alias such imports when using the template keyword: import Storybook's spy as `fn as spy`. Never import `fn` or `on` from Ember (`ember/no-legacy-helper-imports`). Lowercase tags resolve the same way: importing the `{{style}}` modifier as `style` turns that file's `<style>` elements into invocations of it, so alias it there (`styleModifier`). Ember 7.4 still has the `action` keyword and fails to render a block param of that name passed as a value (`(fn this.click action)`), so call it something else.

### ❌ Pitfall 2: Naming a File Differently from Its Export

File names are kebab-case, and `pnpm generate` names each export of the `carbon-components-ember/components`, `/ai-chat`, `/charts` and `/ibm-products` barrels after its file: `text-input.gts` exports `TextInput`, and a top-level `ai-` or `ui-` file spells the acronym (`AILabel`). It fails when two files would export the same name from one barrel. So name a file after its export in full: `toggletip/toggletip-button.gts`, not `toggletip/button.gts`. Two files sharing a basename (`tile/group.gts` and `radio-button/group.gts`) once made the production rollup build mis-name exports.

A leading dash makes a file or folder under `components/` private (`tabs/-tabs-base.ts`): it's in no barrel, and the README tells apps not to import it. Apps can import only what `exports` in `package.json` lists, which is every component's and service's module, the barrels and a few others, so a new public module elsewhere needs an entry. After 4.0, removing one is a breaking change. Never block the private paths there with `null`: Embroider's Vite resolver overlooks those entries, and then no app builds.

### ❌ Pitfall 3: MutationObservers to inspect Child DOM Nodes

Fights the Glimmer render pipeline. Instead, use contextual components so children render with correct classes/attributes declaratively.

### ❌ Pitfall 4: Backticks in Handlebars Template Comments

A backtick inside HBS comments (``{{! ... `word` ... }}``) breaks the Glint build step. Use single/double quotes instead.

### ❌ Pitfall 5: Generic `<Icon @icon='some-string'>` Path is Dead Code

Nothing registers icons with `IconMap` in app code, so string-based icon lookups render nothing. Always import and use the specific per-icon components (e.g., `import CheckmarkFilled from './icons/checkmark-filled.ts'`, then `<CheckmarkFilled />`).

### ❌ Pitfall 6: An Attribute the Element Doesn't Define

Glint types each element's attributes, so one HTML doesn't define for that element fails type-checking, even where Carbon's CSS selects it (`disabled` on a list box `<li>`). Set it from a modifier with `element.toggleAttribute()`, as `-private/list-box/list-box-menu-item.gts` does. A caller's attributes on a component are checked against its `Element` the same way, so a component that renders `@as` types it as the elements it usually renders (`HTMLAnchorElement | HTMLButtonElement`) and casts its tag to match, as `-private/button-base.gts` does: `HTMLElement` rejects `type="button"`.

### ❌ Pitfall 7: Binding `value` on a `<select>`

Glimmer sets a `<select>`'s `value` before its options render, so `<select value={{x}}>` selects nothing on the first render. Select the value from a modifier once the options are in, and again when they change: `Select` and `TimePickerSelect` do both, as the `SelectItem` they yield tells them when an option renders, goes or changes value.

### ❌ Pitfall 8: Floating Content inside a Modal

A Modal's `<dialog>` is in the top layer, out of everything around it, but Floating UI still counts the trigger's overflow ancestors outside it as clipping the trigger, so `hide()` hides what floats from inside it. What enters the top layer last is on top, and inner modifiers run first, so open a dialog with `showModal()` and float with `float()` or `showInTopLayer()` (`utils/top-layer.ts`), which put what floats from inside back on top, never with the DOM's own methods. The browser takes an element a keyed `{{#each}}` moves out of the top layer without an event: `showInTopLayer()` shows it again, and a modal `<dialog>` needs the `stayModal` modifier. With `utils/floating.ts`, give `hide()` `() => ({ boundary: clippingBoundary(reference) })`, derived so a Modal opening in the same render counts. Focus inside floating content with `{ preventScroll: true }`: until Floating UI places it, Carbon's styles can leave it at the top of the page.

### ❌ Pitfall 9: A Modifier That Reads Too Little, or Too Much

A function modifier tracks only what its body reads before returning. An argument it ignores, or reads only after an `await` or in a callback, never re-runs it, so destructure each one (lint flags a signature's arguments the callback doesn't take). Tracked state it reads on the way, even inside a method it calls, re-runs it on every change. Where something else already handles that state, compare the arguments with the last run's and read the state only when they changed, as `PromptLineAutocomplete`'s `watchConfigs` does. It also re-runs, teardown first, when an argument is dirtied with the value it had: where that restarts a timer or drops focus, use `modifierByValue` (`modifiers/modifier-by-value.ts`).

### ❌ Pitfall 10: Whitespace a Template Renders

Glimmer keeps the newlines and indentation JSX trims. A `{{yield}}` or `{{@label}}` on a line of its own renders whitespace around the text, which shows as a space in inline content (underlined in a link) and stops an empty element matching `:empty`, and a root inside `{{#if}}` or `{{#let}}` renders whitespace beside it. Strip the template's own whitespace with `~` (`{{~yield~}}`, `{{#let (element this.tag) as |Tag|~}}` … `{{~/let}}`), or put adjacent tags together (`</ButtonBase></Tooltip>`). Never trim what a block yields: a caller's spaces are theirs. DOM parity flags whitespace Carbon React doesn't render; elsewhere, test `textContent` exactly, since `hasText` normalizes whitespace.

### ❌ Pitfall 11: A Tracked Field's Initializer Runs Late

`@tracked x = this.args.y` runs when `x` is first read, not when the component is constructed, so it sees `@y` as it is by then. Read an argument that can change into a plain field first (`#initial = this.args.y;`), and seed the tracked field from that, as `Toggle` does.

### ❌ Pitfall 12: Handling an Event Before the Caller Does

A caller's `{{on}}` runs before the component's own listeners on the same element, wherever `...attributes` sits, until its callback changes, which adds it again after them. To act first, such as undoing a change a read-only control mustn't make, listen in the capture phase on its parent, as `modifiers/read-only-select.ts` does. In the capture phase, a listener on the element itself also runs before the caller's. `OverflowMenuItem` moves focus to its trigger in one: the caller's click handler can open a Modal, which renders before the item's next listener runs and remembers what has focus.

### ❌ Pitfall 13: Switching a Modifier On and Off with `(if)`

`{{(if cond myModifier)}}` makes a new modifier whenever anything `cond` reads changes, even while it stays true, and Glimmer runs the old one's teardown after the new one has run, so the teardown undoes the new run's work. Pass the condition as an argument and return early when it's off, as `positionMenu` in `-private/list-box/menu-modifiers.ts` does.

### ❌ Pitfall 14: Lists Whose Objects Are Built Anew

Apps often build an array in a getter, so any change makes new objects. Give `{{#each}}` a `key` that outlives them (an id, else `@index`; lint requires a `key` in `src`), or it draws every item again and a focused button in it loses focus. Never key by `@index` a list the component sorts or cuts, or a button turns into another action: key each item by its place in the caller's array, as `ActionSet` does. A keyed `{{#each}}` hands its items on only as it renders, so a parent that reads its children's arguments before its `{{yield}}` makes Ember throw in development. Have the child keep the value in a `RenderedValue` (`utils/rendered-value.ts`) and read that, as `HeaderMenu` does: it comes one render later, so don't decide something from it and from fresh arguments at once. Or read the arguments after the `{{yield}}`, as the charts do.

### ❌ Pitfall 15: Asking Where an Event's Target Is

The browser runs microtasks between the listeners of an event the user causes, so Ember can render before the event reaches yours, and a target that render removed is no longer inside anything. Look for the element in `event.composedPath()`, which is fixed when the event starts, or compare `event.target` with the element itself, instead of `contains(event.target)` or `event.target.closest()`. A test's `click()` runs no microtasks in between: render in the handler with `run()` from `@ember/runloop` to reproduce it, as `popover-test.gts` does.

### ❌ Pitfall 16: Handling a Blur a Render Causes

A render can move focus: Chrome blurs a focused element it removes, and a Modal it opens takes focus. A handler for focus leaving then runs in the middle of it, where writing state it read throws, and before Ember marks a removed component as destroying, so `afterRender` alone still calls the caller back for a field that's gone. Handle it in `afterBlur()` from `utils/after-blur.ts`, and add the component to `tests/components/blurred-by-a-render-test.gts`.

### ❌ Pitfall 17: A Live Region That Arrives with Its Text

NVDA and VoiceOver say nothing of a `role="status"` or `aria-live` element added to the page with its text already in it; only `role="alert"` is read then. Render the region first, empty, and put the text or the elements to announce into it later, as `ToastNotificationList` does. The next frame is too soon, and in Safari so is a `setTimeout` of 0; 50 ms is enough in every browser we tried. VoiceOver also reads only one of two regions that change within 100 ms of each other, so what can speak together shares an `Announcer` (`ai-chat/-announcer.ts`), which joins the messages: `SessionShell` passes its own to the players inside it through `AnnouncerContext`. VoiceOver doesn't read what's added as focus moves either, such as when a Modal or a menu closes, and in Safari 150 ms later is still too soon: add it 250 ms later, as `ToastNotificationList` does. Don't give what's added a role or `aria-live` of its own, or it's read twice or not at all.

---

## Tests

- **Carbon's stylesheet loads globally** in `tests/test-helper.ts`, ahead of the components' own stylesheets (which they import), as in an app. Never inline Carbon's CSS in a test.
- **Style snapshots** record the diff from an unstyled baseline: call `disableCarbonStyles()` before rendering, capture the baseline, then `enableCarbonStyles()` and `waitForAnimationFrame()` (from `tests/helpers`) so Carbon's transitions finish. A global hook re-enables Carbon after every test.
- **Four pages at once**: `pnpm test` splits the tests between four pages (`tests/helpers/split.ts`), so adding one changes what runs before and after the others. Reset shared state in `afterEach`, not in the next test's `beforeEach`.
- **The built package**: the tests and stories run on `src`, so they can't tell that the published package works. `test-app/`, an app that uses each entry point the README documents, does. After changing `package.json`'s `exports`, dependencies or the rollup config, run `pnpm build:carbon && pnpm --filter test-app test`, and use a new entry point there. `build:carbon` copies the files the package publishes into the app. Every week, and on PRs that change those, `new-app.yml` puts its routes, template and acceptance test in an app Ember's blueprint generates, so they may import only what such an app has once it follows the README. Unlike `test-app`, that app gets the services through `ember-addon.app-js`.
- **The published types**: `pnpm --filter test-app lint:types` checks the declarations too. Apps don't get what `unpublished-development-types/` declares, so a type in `src` that names it is `any` there: use an exported type.
- **Leaks**: `pnpm --filter carbon-components-ember test:leaks`, as CI's Test job runs, removes what each test rendered while its app still runs, and fails the test if a listener, observer, timer or element on the page outlives it. Its last test fails for elements still in memory. A test cleans up what it sets up outside its template, such as an element it adds to `<body>`. `?leaks` on the tests page does the same, but checks memory only in a Chrome started with `--js-flags=--expose-gc`.

---

## Upgrading Carbon and TypeScript

`pnpm-workspace.yaml`'s catalogs pin the dependencies we upgrade by hand (`catalog:carbon`, `catalog:typescript`). Dependabot ignores them; never bump one on its own, and keep TypeScript on 6.0 until Glint supports TypeScript 7 ([#948](https://github.com/IBM/carbon-components-ember/pull/948)). The upgrade procedure is in [.claude/skills/upgrade-carbon/SKILL.md](.claude/skills/upgrade-carbon/SKILL.md).

Components follow the Carbon v11 release we pin until our stable release, and Carbon v12 support comes after it ([#1055](https://github.com/IBM/carbon-components-ember/issues/1055)). So that work carries over, check what v12 does with a component before building or changing it: step 2 of [implement-component](.claude/skills/implement-component/SKILL.md).

---

## Storybook Conventions

Stories live as `src/components/**/<name>.stories.gts` next to their components.

- **One name per component**: its file, its export, its stories file and its page title agree. `radio-button/radio-button-group.gts` exports `RadioButtonGroup`, its stories are `radio-button-group.stories.gts`, and its page title is `Components/RadioButton/RadioButtonGroup`, unless the upstream Storybook (Carbon React's, or Carbon AI Chat's for its components) titles the page otherwise. A component that React splits into pages keeps them in a folder named after it (`data-table/selection.stories.gts`).
- **CSF Next**: Use CSF Next format (`preview.meta()`, `meta.story()`).
- **React Parity**: Mirror [Carbon React's Storybook](https://react.carbondesignsystem.com/) (its `index.json` lists every title and story):
  - Use its titles, story export names (`Default`, `WithLayer`) and variants.
  - Where React splits a component into pages (`Notifications/Toast`, `DataTable/Selection`), use one story file per page.
  - Keep useful Ember-only stories.
  - List the React stories that can't be ported, and why, in a "parity gaps" comment at the top of the file.
- **Shared story code** lives in `.storybook/`, imported through `#storybook/*`: fixtures in `.storybook/fixtures/<component>.gts`, decorators such as `withLayer` in `.storybook/decorators.gts`, a recipe built from our components (an `Examples/` page) in `.storybook/examples/<name>/`. Never put it in `src/`, which ships.
- **Styles**: lay demos out with classes in `.storybook/styles/<path>.css` (`.scss` to include Carbon's Sass mixins), mirroring the story's path under `src/components` and imported as `#storybook/styles/<path>.css`. Prefix its classes with that path, `/` as `-`, then `-story__` (`ai-chat-toolbar-story__frame`), so same-named stories in different folders don't collide. Use `{{style}}` only for values computed from args.
- **Descriptions and args**:
  - Every story file sets `parameters.docs.description.component`; it introduces the docs page and is what AI agents read about the component. Write it as one string literal: the manifest doesn't read a joined array, and the docs build fails without one.
  - A page has what Carbon React's page of the same title has: a description for each story React's page shows, one for each argument, React's guidance in its guide, and React's header links as the description's last paragraph, `[Source code](<the component on GitHub>) | [Usage guidelines](<React's>) | [Accessibility](<React's>)` (its first sentence is the component's summary in the agent skill). `node scripts/docs-parity.mjs --ember http://localhost:6006` lists the gaps. CI fails on new ones, on fixed ones still in `scripts/docs-parity-known-gaps.json` (`--update` rewrites it; a deliberate one goes in the script's `ACCEPTED`, with its reason), and on a link, in a description or guide, to a file of this repository that doesn't exist, such as a renamed component's.
  - The guide is `<name>.guide.md` beside the stories file, which imports it (`import guide from './<name>.guide.md?raw';`) and passes it as `parameters.guide`. The docs page shows it after the first story, and agents get it with the component. It says when and why to use something, in prose, under React's headings. What an argument does goes in its own doc comment. Link to a story (`[Subgrid](#anchor--elements-grid--subgrid)`) rather than copy its code, so there's less to fall out of date. CI fails on an `@argument` that neither the page's component nor one the guide names has, and on a link to a story that's gone, but only you can tell that a sentence no longer holds: when a component's behaviour changes, read its guide.
  - Write story `args` as plain values (strings, numbers, booleans, arrays and objects of those). "Show code" fills them in; computed values show up as `{{@name}}`. A story's Controls panel shows only the args that `render` reads, so pass every one whose control works in React's story.
  - Write the whole template in `render`, as "Show code" shows that template alone: a demo component of the story's own there hides the component it demonstrates. State and handlers go before it, in `render` or a function it calls. What only a component can have, such as a service, comes from a small one that yields it, as `WithNotifications` does in `toast-notification-list.stories.gts`, and the story's description says what it stands in for.
  - `.storybook/docs-page.ts` lays the pages out as React's: the description, the first story with its own description, the guide, the other stories, then all the arguments, without controls, under "Component API". It moves a description's last paragraph under the title when it's nothing but links separated by ` | `, and its table of contents lists the page's `##` headings, a description's included, and the current one's `###` headings.
- **StackBlitz**: each story on a docs page has an "Open in StackBlitz" button. `scripts/stackblitz/` writes its project from the story's code: what `render` returns with the args filled in, inside its decorators, with what they use of the stories file and `.storybook/`. The project installs the addon packed next to that Storybook (`build:package`).
  - Statements at a stories file's top level other than declarations don't reach the project: put `registerIcon()` and the like in `render`.
  - A package that stories import goes in `test-app/package.json` too, where the projects' versions come from.
  - The Storybook build fails on a story it can't read, and CI builds every project: `pnpm --filter carbon-components-ember generate:stackblitz`, then `pnpm --filter test-app build:stories` and `lint:stories`.
- **Controlled Components**: Keep state in a `trackedObject` in `render` and forward changes to `fn()` spy args.
- **Axe/a11y**: Axe violations fail Storybook tests (`pnpm test:storybook`). Set `parameters: { a11y: { test: 'todo' } }` only with a comment explaining the rules to fix.
- **Keys**: story tests press real keys (`.storybook/real-keys.ts`), so they can test what the browser itself does with one, such as Escape closing a dialog, Tab's order or the arrow keys in a radio group. Storybook's own page sends synthetic ones, so start such a test with `if (!pressesRealKeys()) { return; }`. Clicks are synthetic everywhere. Take `userEvent` from the test's arguments, as the one `storybook/test` exports stays synthetic (lint enforces this), and hold a key in the same string as the keys it's held for: `keyboard('{Shift>}{Tab}{/Shift}')`.
- **Other browsers**: the stories also run in Firefox and WebKit every night (`story-browsers.yml`), so a test can't count on what only some browsers do: the arrow keys go round from the last radio button to the first in Chromium and Firefox, but not in Safari. A failed night opens an issue.
- **Right to left**: as Carbon React's, the toolbar's text direction sets `dir` on the page, so menus and toasts follow it, wraps the story in `TextDirection` and renders its components again. To render a story right to left, wrap it in `LayoutDirection`. `globals: { dir: 'rtl' }` turns the whole page right to left, a docs page too, so keep it for a story whose menus or toasts must follow; its tests run that way.
- **Screenshots**: CI fails a story whose screenshot differs from main's, unless the PR has the `preview` label, and a story that never holds still, new or not, whatever the labels. A story renders the same every time: fixed data and dates, nothing on a timer or waiting on media when it renders. Otherwise opt it out with `parameters: { screenshot: { disable: true } }` and a comment saying why.

---

## Component Docs for Agents (Storybook MCP)

- `pnpm storybook` serves an MCP endpoint at `http://localhost:6006/mcp` (`@storybook/addon-mcp`). Use its `docs-list`, `docs-show` and `docs-show-story` tools for a component's API and examples rather than reading its source. The repo's `.mcp.json` registers it for Claude Code; it connects while Storybook runs.
- ember-storybook generates the manifest from component signatures and stories. An argument's JSDoc, a block's labelled params and a story's description are what agents read, so keep them accurate.
- `.storybook/manifests.ts` then points each component's import at its barrel: `carbon-components-ember/components`, `/ai-chat`, `/charts` or `/ibm-products`. It also makes each story's code a whole module, as `scripts/stackblitz/` writes it for a project, so agents see the imports, state and data the template uses. It's a preset in `addons` because ember-storybook's `StorybookConfig` type rejects `experimental_manifests` in `defineMain`.
- `/manifests/components.html` on the running Storybook shows what agents get.
- Apps get the same tools from `carbon-components-ember-mcp`, which reads the manifest published with each release's docs, and `icons-search` and `tokens-search`, which read the icon and token manifests `.storybook/manifests.ts` adds beside it. Try changes to it against your running Storybook with `node carbon-components-ember-mcp/bin.mjs --manifests http://localhost:6006`.
- `carbon-components-ember/skills/carbon-components-ember/` is the agent skill apps install with the package, and that server sends its `SKILL.md` as instructions. Update it when a setup step or app-facing convention changes (imports, icons, the toast list). Its `references/components*` are written from the Storybook manifest when the package is packed (`pnpm build:skill`), so they're not committed; each page is named after its component, as `SKILL.md` tells agents. The docs build also publishes both as `llms.txt` and `llms-full.txt` (`pnpm generate:llms`). CI checks this skill and `.claude/skills` with the [Agent Skills specification](https://agentskills.io/specification)'s validator (`.github/skills-ref-requirements.txt`).

---

## Linting

- **Templates are linted by ESLint**, not ember-template-lint (being deprecated, emberjs/rfcs#1214): `eslint.config.mjs` spreads `eslint-plugin-ember`'s `template-lint-migration` config, so `pnpm lint:js` covers both.
- **`eslint.config.mjs` stays as the addon blueprint writes it**, so blueprint updates apply as they are. Our own rules and ignores go in `eslint.project.mjs`, which it spreads last. Among them: type imports go last, after one empty line; every `if` gets braces; blank lines go after declarations, around blocks and before a `return`.
- Silence a template rule with `{{! eslint-disable-next-line ember/template-<rule> }}` directly above the line, with a comment saying why. A bare `{{! eslint-disable ... }}` disables the rule for the rest of the file.
- **Stylesheets are linted by Stylelint** (`pnpm lint:css`, `stylelint.config.mjs`, on `stylelint-config-standard`, and its `-scss` variant for SCSS); Prettier still formats them. Class names are BEM, like Carbon's. Silence a rule with `/* stylelint-disable-next-line <rule> */` (plain CSS has no `//` comments) and a comment saying why.
- **Markdown is linted by markdownlint** (`pnpm lint:md` at the root, with `.markdownlint-cli2.mjs`: its defaults without line length). `pnpm lint:md --fix` fixes most findings.
- **Markdown's spelling is checked by cspell** (`pnpm lint:spelling`, with `cspell.config.mjs`), in US or British English. Add a real term to its `words`; reword a coined word.
- **Workflows are linted by zizmor** (`workflows.yml`, with `.github/zizmor.yml`), for security problems; run it with `zizmor --offline .` ([install](https://docs.zizmor.sh/installation/)). Silence a finding with `# zizmor: ignore[<rule>]`. A checkout sets `persist-credentials: false` unless the job pushes with git, a value from an expression reaches a script through `env`, and every action is pinned by commit, with its version in a comment, which Dependabot updates too.

---

## Porting Carbon AI Chat (`@carbon/ai-chat-components`)

The port target is the Lit-based framework-agnostic widget library `@carbon/ai-chat-components`, **not** the React shell application. Its components live in `src/components/ai-chat/` and are exported from their own barrel, `carbon-components-ember/ai-chat`, under upstream's names. Before porting or changing one, read [.claude/skills/port-ai-chat-component/SKILL.md](.claude/skills/port-ai-chat-component/SKILL.md): slots, styling, and the autotracking and modifier gotchas.

---

## Carbon for IBM Products

Carbon v12 moves most Carbon for IBM Products (`@carbon/ibm-products`) components into `@carbon/react`, and IBM Products goes into maintenance; its [migration page](https://github.com/carbon-design-system/ibm-products/blob/main/packages/ibm-products/.storybook/MigrationToCarbon/MigrationToCarbon.mdx) says which. Don't build what it deprecates.

- **A component v12 moves** is Carbon React's: it lives in `src/components/` and the `/components` barrel, with `cds--` classes, `@carbon/styles`' CSS and v12's story title. Until Carbon React has it, its DOM-parity fixtures render IBM Products' with v12's prefix (`movesToCarbonReact` in `dom-parity/lib/components.mjs`), and `dom-parity/react-types.ts` points the argument check at it (FullPageError).
- **A component that stays in IBM Products** (the EmptyStates) lives in `src/components/ibm-products/` and the `carbon-components-ember/ibm-products` barrel, under upstream's name:
  - Render IBM Products' markup and `c4p--` classes.
  - Import a stylesheet that `@use`s its SCSS from `@carbon/ibm-products-styles` (`@use '@carbon/ibm-products-styles/scss/components/EmptyStates';`). The build compiles that into `styles.css`, so apps load nothing new.
  - Its DOM-parity fixtures render `@carbon/ibm-products` (entries marked `ibmProducts: true`), and the argument check compares it with its props.
  - Story titles are upstream's, prefixed with `IBM Products/`.

## Component Implementation Checklist

Adding a component, or aligning one with Carbon React? Follow [.claude/skills/implement-component/SKILL.md](.claude/skills/implement-component/SKILL.md).

## Issues, Pull Requests and the Roadmap

Without write access, ask for an issue in a comment, and open a PR only once it's assigned to you ([CONTRIBUTING.md](CONTRIBUTING.md)). Every PR gets one release label (release-plan needs it), `Closes #N` and a roadmap item. The `Stable` milestone holds what the stable release waits for, so internal tooling that can ship after it gets none. Issues go under their epic, with "blocked by" links for order. Follow [.claude/skills/track-work/SKILL.md](.claude/skills/track-work/SKILL.md).

## Guidelines for Updating This Document

This document is a living resource for AI agents and developers. **You are strongly encouraged and expected to actively update this document whenever you discover a new undocumented gotcha, generalizable pitfall, or core architectural constraint.**

To maintain the high quality of this guide and prevent future bloat, adhere to these strict rules when making updates:

- **Do add newly discovered technical gotchas or constraints.** Focus on high-value, reusable patterns.
- **Put a procedure for one kind of task in a skill** under `.claude/skills/`, and point to it from here. Rules that apply to every change stay in this file.
- **Keep additions extremely concise, structured, and immediately actionable.** Frame issues as general rules (e.g., "Always do X because of Y") rather than stories (e.g., "In PR #123, we found...").
- **Do not write chronological logs, PR-specific histories, diaries, progress logs, or review-round narratives.** Keep the history in git, and the guidelines in this file.

---

## Key Resources

- **Carbon React**: <https://github.com/carbon-design-system/carbon/tree/main/packages/react/src/components>
- **Carbon Storybook**: <https://react.carbondesignsystem.com/>
- **Carbon AI Chat**: <https://github.com/carbon-design-system/carbon-ai-chat>
- **Ember Guides**: <https://guides.emberjs.com/>

---

Last Updated: 2026-11-05
