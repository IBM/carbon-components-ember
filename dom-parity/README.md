# dom-parity

Compares carbon-components-ember with a pinned `@carbon/react` release, and
its `carbon-components-ember/ibm-products` components with a pinned
`@carbon/ibm-products` one: their rendered DOM (below) and their components'
arguments ([Argument parity](#argument-parity)). AI Chat's components are
compared with `@carbon/ai-chat-components`' elements the same two ways.

DOM-level parity fixtures for `carbon-components-ember`.

Renders a pinned `@carbon/react` release with `react-dom/client` (in jsdom,
via `act()` so post-effect DOM is captured, not `renderToStaticMarkup`'s
pre-effect markup) and normalizes the result (tag, sorted classes,
attributes, inline style, text) into a JSON fixture per component - see
`lib/normalize-dom.mjs`.

Text compares with its whitespace collapsed, but whitespace at the edges of
text, whitespace that is an element's whole content and whitespace beside the
root are differences: JSX trims them, and templates keep them unless they use
`~` (see AGENTS.md). Whitespace between two elements isn't compared. A
no-break space is text, not whitespace.

An input's `checked`, `indeterminate` and `value` are read from its
properties, which is what it shows: React writes `checked` and `value` to the
attributes too, Glimmer only to the properties. An empty value counts as none.
A reference to a generated id outside the subtree, such as a closed
toggletip's content's, reads `#unresolved` on both sides, since React's
`useId` and Ember's `guidFor` can't match; any other id keeps its value.

Each component is covered by multiple **variants** - one per distinct value
of each arg it takes (and a handful of realistic combinations), not just a
single default render - so a regression in a specific `size`/`kind`/`type`
value is caught even when the default variant still passes. A component's
fixture (`fixtures/<Name>.json`) is one file containing all of its variants,
keyed by variant name, each with the exact `props` it was rendered with
recorded alongside its normalized `dom` - see `lib/components.mjs`.

The comparison itself lives in the addon's QUnit suite
(`carbon-components-ember/tests/components/dom-parity-test.gts`), which renders the Ember
component for each variant and diffs its normalized DOM against the
matching fixture entry. This package is only the offline fixture generator -
the QUnit suite never runs it itself, it only reads `fixtures/*.json`. A
dedicated "every fixture variant is covered" test in that file guards
against a variant being added to `lib/components.mjs` (and regenerated)
with no matching Ember render case - it fails loudly instead of the new
variant silently going untested.

## How it looks

The same DOM can look different, through the addon's own styles, and DOM that
differs on purpose has to look the same. So the test also rebuilds React's DOM
from the fixture, in the place of ours and without the addon's styles, and
compares what each side paints: an ordered list of boxes, text, shapes,
controls and pseudo-elements, with their place, colors and font
(`carbon-components-ember/tests/helpers/look-parity.ts`). What only one side
paints is a difference at the path `look`.

- Both sides are copies, so focus and hover count on neither.
- A style documented as a difference, on an element where we set one, takes our
  value on React's side too: those are measured, such as a popover's place,
  which jsdom can't do.
- What Carbon's stylesheet leaves out, and the addon's adds (`src/styles.scss`,
  the flex grid, the empty states and a Modal's `<dialog>`), is on both
  sides, so a mistake in it doesn't show.
- It doesn't see what's clipped or on top of what, a Modal's backdrop, how far
  something is scrolled, a placeholder's color, or which option a `<select>`
  shows, which fixtures don't record. Story screenshots cover those from one
  version to the next.
- AI Chat's components aren't covered: their upstream styles are in shadow
  roots.

## Regenerating fixtures

```sh
pnpm --filter dom-parity generate
```

Rerun this after upgrading Carbon (see "Version pinning" below), or after
adding/changing a variant in `lib/components.mjs`.

This is currently a manual step - there is no scheduled CI job that reruns
`generate` against a newer `@carbon/react` release and diffs the result, so
fixture drift is only caught the next time someone runs this by hand. Wiring
that into CI (e.g. alongside `.github/workflows/parity-check-weekly.yml`) is
tracked as a follow-up, not something this package does today.

## Adding a component or variant

Coverage is scoped to args both sides actually implement and that produce
comparable DOM - skip an Ember-only arg with no React counterpart, a
React-only prop Ember never ported, and a React prop that switches to an
entirely different component the Ember side doesn't render, rather than
toggling a class on the same root element. See the
comment at the top of `lib/components.mjs` for the reasoning already
recorded per component.

1. Add a component entry (or a new variant to an existing one) to
   `lib/components.mjs`, describing how to render the `@carbon/react`
   component for that variant. A Carbon for IBM Products component is marked
   `ibmProducts: true` and rendered from `@carbon/ibm-products`, the third
   argument `createElement` gets; its fixture records that version too. One
   that Carbon v12 moves into Carbon React, before Carbon React has it, is
   also marked `movesToCarbonReact`: its fixture gets the `cds--` prefix and
   `data-component-name` that v12 gives it.
   A variant with Carbon's feature flags on is wrapped in `withFlags()`;
   its fixture records the flags.
2. Run `pnpm --filter dom-parity generate` to (re)write its fixture.
3. Add a matching render case to
   `carbon-components-ember/tests/components/dom-parity-test.gts`, passing the same props
   on the Ember side, and add the variant's name to that component's
   "every fixture variant is covered" list. For a variant with flags, turn
   them on first through the `carbon.feature-flags` service.
4. Run the addon's test suite (`pnpm test`). A gap still to close goes in
   `known-differences.json`, with a `reason` that says what closes it where
   that's known. A deliberate difference goes in `accepted-differences.json`:
   a Carbon React bug we don't copy, a choice made on purpose (AGENTS.md's
   native `<dialog>`, SVG 2's `href`), or what jsdom can't measure, such as
   layout.
   Each entry has a `path` (matching the diff output's `path`) and a
   `reason`; don't silently drop a real difference just to get a green
   suite. An entry matches only the difference at its `path`,
   not the elements inside, which are compared even when the tags differ;
   one for an element's `classes`, `attributes` or `style` (`ul.style`)
   matches each of them. For a part we render differently on purpose, such as
   the checkbox drawn in a MultiSelect's option, `"inside": true` matches
   everything inside the element at `path` too. An entry applies to every variant of the component by
   default; add a `variant` field (one name or a list) to scope it when the gap only
   reproduces there (e.g. a class name that embeds the variant's own arg
   value, like `cds--btn--lg`, only needs one entry per distinct value, not
   one per variant that happens to use that value).
   A variant that looks different on purpose has an entry with the path `look`
   and, as `without`, a selector for the elements that do. They're left out of
   both sides, and the rest still has to look the same.
5. A full run of the suite, as in CI, fails on an entry that matches no
   difference, or only differences other entries match too, since it
   documents nothing: delete it. Of entries that match the same differences,
   it lists all but the first. `pnpm --filter dom-parity test` checks that
   each entry names a component and variants with fixtures (except AI Chat's,
   which have no fixtures: its suite compares live), and sits in one file
   once, with a reason.

One deliberate difference is handled in the test instead, as it's in every
component with a tooltip: `liftTooltipAttributes` (`lib/normalize-dom.mjs`)
moves the `id`, `role` and `aria-hidden` our Tooltip and Toggletip keep on
their content span to the `.cds--popover` span, where Carbon React puts them.

## Argument parity

`arg-parity.mjs` compares each component's arguments with the props of the
Carbon React component of the same name, and each component in the
`ibm-products` barrel with Carbon for IBM Products'. It reads the libraries'
TypeScript types: `@carbon/react`'s and `@carbon/ibm-products`'
declarations, and the addon's signatures, which it emits with `ember-tsc`
first (a few seconds).

A component `@carbon/react` exports only under a namespace (`preview__Dialog`)
is compared through `react-types.ts`, which re-exports it under its own name.
So is one it doesn't export yet but v12 does: its own copy (TruncatedText), or
Carbon for IBM Products' (FullPageError).

```sh
pnpm --filter dom-parity args                     # components that differ
pnpm --filter dom-parity args --component Button  # one component
pnpm --filter dom-parity args --component ai-chat/CodeSnippet  # one of AI Chat's
pnpm --filter dom-parity args --check             # what CI runs
pnpm --filter dom-parity args --update            # record the differences
```

For each component it reports:

- **missing:** props Carbon React declares that we take as neither an
  argument nor a block. Deprecated props don't count, nor do props Ember
  takes another way: `children` (blocks), refs (`ref`, `innerRef` and
  `*Ref`: Ember passes an element or a modifier), DOM event handlers that
  take only the event (`{{on}}`), and `className`, `aria-*`, `data-*`,
  `role`, `style`, `tabIndex` and the HTML attributes React inherits
  (`...attributes`). Neither do props a polymorphic component passes on to
  the component it renders by default (Tooltip's Popover props).
- **extra:** arguments React has no prop for. Arguments a parent binds
  when it yields the component (`WithBoundArgs`) don't count; they're
  Ember's stand-in for React context.
- **required:** arguments our types require and React's don't. AI Chat's
  elements don't say, so theirs aren't compared.
- **values:** arguments whose fixed values differ from React's, such as a
  `size` missing `"xs"`.
- **defaults:** arguments whose `@default` tag, which our docs show, isn't
  React's default, read from its built code. Where React has none, the tag has
  to be what our component falls back to (`this.args.size ?? 'lg'`), in its
  own file or the one that declares the argument, and to fit the argument's
  type. This one checks every component, those without a counterpart in React
  included, but can't read a fallback in a component it passes the argument to.

`known-arg-differences.json` lists today's differences. `--check` fails on
a difference that isn't listed and on a listed one that's been fixed, so
the list stays the parity to-do list: fix the difference, or run
`--update` and say why in the PR.

`accepted-arg-differences.json` records deliberate differences with their
reason, keyed by component and category, such as an HTML attribute Carbon
re-declares that the component passes through `...attributes` without
needing its value:

```json
{
  "NumberInput": {
    "missing": { "pattern": "Goes on the input through ...attributes." }
  }
}
```

They're left out of the comparison, and `--check` fails on an accepted
difference that no longer differs.

### AI Chat's elements

The components in the `ai-chat` barrel are compared with the elements of
`@carbon/ai-chat-components` they port, as `ai-chat/<Name>`, since some share
a name with Carbon React's. `lib/ai-chat-types.mjs` reads what an element
takes from the package's `custom-elements.json`, compiled source and types:

- its public reactive properties, which are arguments here;
- its slots, which are blocks: `header-after` is `<:headerAfter>`, and the
  unnamed one `<:default>`. An argument of a slot's name stands in for it,
  unless the element has a property of that name too;
- its events, which are callback arguments named after some of the event's
  words: `@onToggle` for `chain-of-thought-toggled`. An argument stands in for
  one event, and an event without one is missing under its own name. An event
  whose name the element's own file doesn't spell out counts only if
  `custom-elements.json` lists it.

What an element inherits from a Carbon web component isn't missing when we
don't take it, nor extra when we do. An element no component ports is listed
under its tag, missing `a component`. A component named differently from its
element goes in `COMPONENTS`.

## Version pinning

`@carbon/react` is pinned in `pnpm-workspace.yaml`'s `carbon` catalog,
alongside the `@carbon/styles`, icons and other Carbon packages the addon
uses, since they share the class and markup generation. Dependabot ignores
the catalog: upgrade it by hand, in one change led by `@carbon/react`, then
rerun `generate` and `args`. The upgrade-carbon skill
(`.claude/skills/upgrade-carbon/SKILL.md`) says where each package's version
comes from; start with:

```sh
npm view @carbon/react@<candidate> dependencies
```

## A second, live path: `@carbon/ai-chat-components`

Everything above covers only the `react` parity source. The Ember port
target for the `carbon-ai-chat` source is `@carbon/ai-chat-components` - a
framework-agnostic **Lit** widget library rendering into real shadow DOM
(see `scripts/parity-check.mjs`'s `SOURCES` comment and
`.claude/skills/port-ai-chat-component/SKILL.md`) - not a React tree. Its
`es/react/*.js` wrappers are `@lit/react` shims around the same Lit
elements, so this package's `react-dom/client` + jsdom pipeline can't
render them faithfully either.

That source is instead compared by a **second, independent** test module,
`carbon-components-ember/tests/components/ai-chat/dom-parity-test.gts`, with two real
architectural differences from the path above - both explained in that
file's own module doc, summarized here:

1. **Live, not fixture-based.** Lit depends on real shadow DOM/custom-
   element upgrade timing that jsdom doesn't faithfully reproduce, so this
   path mounts the real, pinned `@carbon/ai-chat-components` custom
   elements directly in the addon's own real-Chromium (Playwright) QUnit
   run and compares live, every run - no `fixtures/*.json`, no `generate`
   step, no fixture-drift risk (the version pinned in the `carbon`
   catalog is the only source of truth).
2. **Class names are excluded from the comparison.** `@carbon/react` and
   Ember are both meant to emit the same `cds--*` classes; `@carbon/ai-
chat-components` renders into shadow DOM and styles itself with plain,
   shadow-scoped class names, while the Ember port deliberately uses
   unrelated, globally-scoped BEM names instead (it has no shadow boundary
   to scope styles within) - see the styling rules in
   `.claude/skills/port-ai-chat-component/SKILL.md`.
   A literal class diff would flag that intentional translation as a
   failure on every element, so this path strips `classes` from both
   normalized trees before diffing (`dom-parity/lib/strip-classes.mjs`)
   and asserts tag structure, semantic attributes (role, aria-\*, id
   references, disabled/hidden/inert, ...), text, and SVG geometry
   instead. A regression in the Ember port's own class names is covered by
   that component's own rendering/style-snapshot tests, not by this
   harness. Lit keeps a template's whitespace, as Glimmer does, so only
   whitespace the Ember port adds is a difference.

This path still reuses `normalize-dom.mjs` and `diff-normalized.mjs`
completely unmodified, and the same `known-differences.json` and
`accepted-differences.json` allowlists (component names are namespaced
with an `AiChat` prefix there, e.g. `AiChatProcessing`, to keep them
visually distinct from `react`-source entries even though nothing stops
the two namespaces from colliding).
What's new is `dom-parity/lib/flatten-composed-tree.mjs`, which resolves a
real custom element's shadow DOM/`<slot>` content into a plain, detached
DOM subtree first, since `normalizeElement` only ever walks
`.childNodes`/`.classList` and can't cross a shadow boundary on its own -
see that file's own doc comment for the "unwrap every nested custom-
element boundary, not just the outermost one" design decision. A host
whose shadow root renders several root elements, as FileUploads' does,
stays as a `<div>`, so compare it with a variant whose
upstream root count matches the Ember template: an empty named slot can
leave upstream with a single root.

**Adding a component to this path** means adding a `test`/`module` to
`ai-chat/dom-parity-test.gts` directly (mounting the real custom element
via plain DOM APIs, per `mountUpstream`) - there's no `lib/components.mjs`-
style registry to extend and no `generate` step to rerun. Before picking a
component to add, check `es/components/<name>/src/*.js` in the real
package (`npm pack @carbon/ai-chat-components@<version>` into a scratch
dir) for how deeply it composes `@carbon/web-components` custom elements
(`cds-button`, `cds-tooltip`, ...) or extends one via subclassing
(`chat-button` extends `CDSButton` directly) - those are real, in scope,
and `flattenComposedTree` handles them structurally, but the Ember port
frequently reuses this addon's _own_ components instead of a 1:1 port of
the nested web-component (e.g. `Toolbar` reuses `Tooltip`/`OverflowMenu`),
so expect real, legitimate structural differences there that need their
own entries and reasons per component - it isn't only a
copy-paste of the `Processing`/`ReasoningSteps` pattern already in the
suite. Also check whether the shadow template is mostly `<slot>`s: if so,
the flattened tree is dominated by caller-supplied content and the
comparison won't say much about the component's own markup - pick a
different variant/component, or accept the weaker coverage and say so.
