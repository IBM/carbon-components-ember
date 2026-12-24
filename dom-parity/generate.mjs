#!/usr/bin/env node
/**
 * Renders every variant of every component in lib/components.mjs with the
 * pinned `@carbon/react` release (mounted via `react-dom/client` + `act()`,
 * not `renderToStaticMarkup` - Carbon React components rely on `useId`/
 * layout effects, so only a real client-side mount matches the post-effect
 * DOM that Ember's `render()` + `settled()` produces) and writes one
 * fixture per component to ./fixtures/<Name>.json, keyed by variant name.
 *
 * This is an offline step: fixtures are committed, and the QUnit suite in
 * the addon's tests only ever read them - it never runs this script itself. Rerun
 * manually (`pnpm generate`) after upgrading the `carbon` catalog in
 * pnpm-workspace.yaml, or after adding/changing an entry in lib/components.mjs.
 *
 * There is currently no scheduled CI job that reruns this and diffs the
 * result, so fixture drift against a newer @carbon/react release is only
 * caught the next time someone runs this manually - see the follow-up todo
 * for wiring that into CI.
 */
import { JSDOM } from 'jsdom';
import { readFileSync, writeFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';

const __dirname = dirname(fileURLToPath(import.meta.url));

const dom = new JSDOM('<!doctype html><html><body></body></html>');
globalThis.window = dom.window;
globalThis.document = dom.window.document;
// Some @carbon/react components (e.g. Notification's/Tile's
// useNoInteractiveChildren, OverflowMenu's portal target) reference DOM
// constructors like `HTMLElement` as bare globals rather than off `window`.
globalThis.Element = dom.window.Element;
globalThis.Node = dom.window.Node;
globalThis.HTMLElement = dom.window.HTMLElement;
globalThis.HTMLButtonElement = dom.window.HTMLButtonElement;
globalThis.HTMLInputElement = dom.window.HTMLInputElement;
globalThis.HTMLSelectElement = dom.window.HTMLSelectElement;
globalThis.HTMLTextAreaElement = dom.window.HTMLTextAreaElement;
globalThis.HTMLAnchorElement = dom.window.HTMLAnchorElement;
// Loading's overlay checks whether its ancestors are an open modal dialog.
globalThis.HTMLDialogElement = dom.window.HTMLDialogElement;
// OverflowMenu's FloatingMenu listens for resizes on `globalThis` as if it
// were the window, and measures its target with a bare `getComputedStyle`.
globalThis.addEventListener = dom.window.addEventListener.bind(dom.window);
globalThis.removeEventListener = dom.window.removeEventListener.bind(
  dom.window,
);
// jsdom's <dialog> has no show(), showModal() or close(), which Dialog calls
// to open and close it: they set and clear the `open` attribute, as a browser
// does.
const dialogPrototype = dom.window.HTMLDialogElement.prototype;
dialogPrototype.show = dialogPrototype.showModal = function () {
  this.setAttribute('open', '');
};
dialogPrototype.close = function () {
  this.removeAttribute('open');
};
globalThis.requestAnimationFrame = (callback) => setTimeout(callback, 0);
globalThis.cancelAnimationFrame = (handle) => clearTimeout(handle);
globalThis.getComputedStyle = dom.window.getComputedStyle.bind(dom.window);
// downshift scrolls an open menu to its highlighted item.
globalThis.innerWidth = dom.window.innerWidth;
globalThis.innerHeight = dom.window.innerHeight;
// jsdom has no ResizeObserver; ExpandableTile only uses it to re-measure
// the above-the-fold content on resize, which this offline, one-shot
// render never needs to react to.
globalThis.ResizeObserver = class ResizeObserver {
  observe() {}
  unobserve() {}
  disconnect() {}
};
// Nor an IntersectionObserver, which Carbon for IBM Products' PageHeader
// uses to tell when its content scrolls out of view; nothing scrolls here.
globalThis.IntersectionObserver = class IntersectionObserver {
  observe() {}
  unobserve() {}
  disconnect() {}
};
// jsdom has no `window.matchMedia`; TabList calls it unconditionally (via
// `useMatchMedia`) to gate `fullWidth` on the `lg` breakpoint. Simulate the
// `lg` breakpoint matching (1056px) so the fixture captures the same
// `cds--tabs--full-width` class the dom-parity test sees in its 1440px
// Playwright window - both sides agree and no known-difference entry is needed.
dom.window.matchMedia = (query) => ({
  // Carbon's lg breakpoint is 66rem (= 1056px at base 16px font size).
  matches: query === '(min-width: 66rem)',
  media: query,
  onchange: null,
  addEventListener() {},
  removeEventListener() {},
  addListener() {},
  removeListener() {},
  dispatchEvent() {
    return false;
  },
});
// Node has its own read-only global `navigator` getter; jsdom's must
// replace it via defineProperty rather than plain assignment.
Object.defineProperty(globalThis, 'navigator', {
  value: dom.window.navigator,
  configurable: true,
});

globalThis.IS_REACT_ACT_ENVIRONMENT = true;

const React = (await import('react')).default;
const { act } = React;
const { createRoot } = await import('react-dom/client');
const Carbon = await import('@carbon/react');
const IBMProducts = await import('@carbon/ibm-products');
const { COMPONENTS } = await import('./lib/components.mjs');
const { normalizeElement } = await import('./lib/normalize-dom.mjs');

const carbonReactVersion = JSON.parse(
  readFileSync(
    join(__dirname, 'node_modules/@carbon/react/package.json'),
    'utf8',
  ),
).version;
const ibmProductsVersion = JSON.parse(
  readFileSync(
    join(__dirname, 'node_modules/@carbon/ibm-products/package.json'),
    'utf8',
  ),
).version;
const reactVersion = JSON.parse(
  readFileSync(join(__dirname, 'node_modules/react/package.json'), 'utf8'),
).version;

// Carbon v12 moves some Carbon for IBM Products components into Carbon React
// with the same markup, Carbon's prefix and its `data-component-name` in place
// of IBM Products' devtools id.
const asCarbonReact = (node) =>
  JSON.parse(
    JSON.stringify(node)
      .replaceAll(
        /"data-carbon-devtools-id":"c4p--([^"]+)"/g,
        '"data-component-name":"$1"',
      )
      .replaceAll('c4p--', 'cds--'),
  );

for (const component of COMPONENTS) {
  const variants = {};

  for (const variant of component.variants) {
    const container = dom.window.document.createElement('div');
    dom.window.document.body.appendChild(container);
    const reactRoot = createRoot(container);

    act(() => {
      reactRoot.render(variant.createElement(React, Carbon, IBMProducts));
    });

    // Most variants render exactly one root element, which is also what
    // Ember's side compares against (`this.element.firstElementChild`).
    // A variant can override `pickRoot` when upstream's root doesn't match
    // Ember's own `Element` signature - e.g. a Fragment of sibling elements
    // (FileUploaderButton) where only the first is Ember's real root, or an
    // extra wrapping element Ember's component doesn't render at all
    // (RadioButtonGroup) - see lib/components.mjs's per-component notes.
    if (!variant.pickRoot && container.children.length !== 1) {
      throw new Error(
        `${component.name}/${variant.name}: expected exactly one rendered root element, got ${container.children.length} (define pickRoot on this variant if multiple root children are expected)`,
      );
    }

    const root = variant.pickRoot
      ? variant.pickRoot(container)
      : container.firstElementChild;

    if (!root) {
      throw new Error(
        `${component.name}/${variant.name}: pickRoot found no element`,
      );
    }

    const scope = variant.idScope ? variant.idScope(container) : root;

    const normalized = normalizeElement(root, scope);
    variants[variant.name] = {
      props: variant.props,
      ...(variant.flags && { flags: variant.flags }),
      dom: component.movesToCarbonReact
        ? asCarbonReact(normalized)
        : normalized,
    };

    act(() => {
      reactRoot.unmount();
    });
    container.remove();
  }

  const fixture = {
    component: component.name,
    generatedAt: new Date().toISOString(),
    carbonReactVersion,
    ...(component.ibmProducts && { ibmProductsVersion }),
    reactVersion,
    variants,
  };

  writeFileSync(
    join(__dirname, 'fixtures', `${component.name}.json`),
    JSON.stringify(fixture, null, 2) + '\n',
  );

  console.log(
    `Wrote fixtures/${component.name}.json (${Object.keys(variants).length} variant(s), ` +
      `@carbon/react@${carbonReactVersion})`,
  );
}
