import * as emptyState from '#src/components/ibm-products/empty-state.scss?inline';
import * as flexGrid from '#src/components/grid/flex-grid.scss?inline';
import * as modal from '#src/components/modal.scss?inline';
import * as appStyles from '#src/styles.scss?inline';
import { carbonStyleElement } from './carbon-styles.ts';

import type {
  NormalizedElement,
  NormalizedNode,
} from '../../../dom-parity/lib/normalize-dom.mjs';

/** One thing painted: a box, some text, a shape, a control or a pseudo-element. */
type Paint = Record<string, string | number>;

const SVG = 'http://www.w3.org/2000/svg';
const SHAPES = 'path, circle, ellipse, rect, line, polygon, polyline, use';
const SIDES = ['top', 'right', 'bottom', 'left'];
const TRANSPARENT = 'rgba(0, 0, 0, 0)';
const MOST_LISTED = 12;

// Both sides are read at once, so nothing may be on its way somewhere.
const still = sheetOf(`
  *, ::before, ::after, ::backdrop {
    animation: none !important;
    transition: none !important;
  }

  :root {
    overflow: hidden !important;
  }
`);

/**
 * What React's side has besides Carbon's stylesheet: the parts of Carbon and
 * IBM Products that stylesheet leaves out, which the addon's adds, and the
 * styles of our `<dialog>`, which a Modal's container is compared inside.
 */
const reactSheet = sheetOf(
  [appStyles, flexGrid, emptyState, modal].map((css) => css.default).join('\n'),
);

function sheetOf(css: string) {
  const sheet = new CSSStyleSheet();

  sheet.replaceSync(css);

  return sheet;
}

/**
 * Compares what `root` paints with what React's DOM, rebuilt from its
 * fixture, paints in the same place without the addon's own styles. Each side
 * is a list of what it paints, in order, with its place and colors, so markup
 * that differs on purpose still has to look the same. Returns the paints only
 * one side has.
 *
 * Neither side is what's on the page but a copy of it, so focus, which React's
 * DOM can't have, counts on neither. `without` selects what to leave out of
 * both.
 */
export function lookDifferences(
  root: Element,
  react: NormalizedElement,
  without?: string,
): string[] {
  const page = document.querySelector<HTMLElement>('#ember-testing')!;
  const ours = surround(root, root.cloneNode(true) as Element, page);
  const theirs = surround(root, build(react) as Element, page);
  const { display } = page.style;

  if (without) {
    for (const { surroundings } of [ours, theirs]) {
      for (const element of surroundings.querySelectorAll<HTMLElement>(
        without,
      )) {
        element.style.setProperty('display', 'none', 'important');
      }
    }
  }

  // Hidden, so no stylesheet switched off below starts a transition on it. Its
  // CSS animations start over afterwards.
  page.style.display = 'none';
  document.adoptedStyleSheets.push(still);

  try {
    const ourPaints = paintsOf(ours);
    const others = [...document.styleSheets].filter(
      (sheet) => !sheet.disabled && sheet.ownerNode !== carbonStyleElement(),
    );

    others.forEach((sheet) => (sheet.disabled = true));
    document.adoptedStyleSheets.push(reactSheet);

    try {
      return differences(paintsOf(theirs), ourPaints);
    } finally {
      others.forEach((sheet) => (sheet.disabled = false));
    }
  } finally {
    document.adoptedStyleSheets = document.adoptedStyleSheets.filter(
      (sheet) => sheet !== still && sheet !== reactSheet,
    );
    page.style.display = display;
  }
}

type Side = { surroundings: HTMLElement; element: Element };

/** `element` in a copy of what the test rendered, where `root` is in it. */
function surround(root: Element, element: Element, page: HTMLElement): Side {
  const inPage = root !== page && page.contains(root);
  const surroundings = page.cloneNode(inPage) as HTMLElement;

  if (inPage) {
    const path: number[] = [];

    for (let node = root; node !== page; node = node.parentElement!) {
      path.unshift([...node.parentElement!.children].indexOf(node));
    }

    path
      .reduce<Element>((node, index) => node.children[index]!, surroundings)
      .replaceWith(element);
  } else {
    surroundings.append(element);
  }

  // Out of QUnit's container, which is scaled down, and its styles' reach.
  surroundings.removeAttribute('id');
  Object.assign(surroundings.style, {
    position: 'absolute',
    top: '0',
    left: '0',
    width: '1280px',
    height: '720px',
  });

  // A group of radio buttons spans the page, so a checked copy would turn off
  // the one it copies.
  for (const radio of surroundings.querySelectorAll('input[type="radio"]')) {
    radio.removeAttribute('name');
  }

  // React's text is one node where Glimmer's is several, with comments.
  const comments = document.createNodeIterator(
    surroundings,
    NodeFilter.SHOW_COMMENT,
  );

  while (comments.nextNode()) {
    (comments.referenceNode as Comment).remove();
  }

  surroundings.normalize();

  return { surroundings, element };
}

/** The DOM a fixture records. */
function build(node: NormalizedNode, namespace?: string): Node {
  if (node.type === 'text') {
    const { text, whitespace } = node;
    const before = whitespace === 'leading' || whitespace === 'both';
    const after = whitespace === 'trailing' || whitespace === 'both';

    return new Text(
      whitespace === 'only'
        ? ' '
        : `${before ? ' ' : ''}${text}${after ? ' ' : ''}`,
    );
  }

  const ns = node.tag === 'svg' ? SVG : namespace;
  const element = ns
    ? document.createElementNS(ns, node.tag)
    : document.createElement(node.tag);

  element.setAttribute('class', node.classes.join(' '));

  for (const [name, value] of Object.entries(node.attributes)) {
    if (name === 'indeterminate') {
      (element as HTMLInputElement).indeterminate = true;
    } else {
      element.setAttribute(name, value === true ? '' : value);
    }
  }

  for (const [name, value] of Object.entries(node.style)) {
    (element as HTMLElement).style.setProperty(name, value);
  }

  for (const child of node.children) {
    element.append(build(child, ns));
  }

  return element;
}

function paintsOf({ surroundings, element }: Side): Paint[] {
  const paints: Paint[] = [];

  document.body.append(surroundings);

  try {
    // Only an open one has the attribute (`utils/floating.ts`).
    for (const popover of surroundings.querySelectorAll<HTMLElement>(
      '[popover]',
    )) {
      popover.showPopover();
    }

    read(element, element.getBoundingClientRect(), NO_EFFECTS, paints);
  } finally {
    surroundings.remove();
  }

  return paints;
}

/** What an element does to everything painted in it. */
type Effects = { opacity: number; filter: string };

const NO_EFFECTS: Effects = { opacity: 1, filter: '' };

/** Adds what `element` and what's in it paint, in document order. */
function read(
  element: Element,
  origin: DOMRect,
  parentEffects: Effects,
  paints: Paint[],
) {
  const style = getComputedStyle(element);
  // An ancestor's effects don't reach the top layer.
  const outer = element.matches(':popover-open') ? NO_EFFECTS : parentEffects;
  const opacity = outer.opacity * Number(style.opacity);
  const filter =
    style.filter === 'none' ? outer.filter : `${outer.filter}${style.filter}`;
  const hidden =
    // Carbon's `cds--visually-hidden`.
    style.position === 'absolute' && style.clip === 'rect(0px, 0px, 0px, 0px)';

  if (style.display === 'none' || opacity === 0 || hidden) {
    return;
  }

  const add = (what: string, at: DOMRect, paint: Paint) => {
    const place = [
      at.left - origin.left,
      at.top - origin.top,
      at.width,
      at.height,
    ];

    paints.push({
      what,
      at: place.map(round).join(' '),
      ...paint,
      ...(opacity < 1 && { opacity: round(opacity) }),
      ...(filter && { filter }),
    });
  };

  const rect = element.getBoundingClientRect();
  const visible = style.visibility === 'visible';
  const isControl =
    element instanceof HTMLInputElement ||
    element instanceof HTMLTextAreaElement ||
    element instanceof HTMLSelectElement;

  if (visible && element.namespaceURI === SVG) {
    if (element.matches(SHAPES) && (rect.width || rect.height)) {
      add('shape', rect, {
        fill: withoutId(style.fill),
        stroke: `${withoutId(style.stroke)} ${style.strokeWidth}`,
      });
    }
  } else if (visible && rect.width && rect.height) {
    const box = boxOf(style);

    if (Object.keys(box).length > 0) {
      add('box', rect, box);
    }

    if (element instanceof HTMLImageElement) {
      add('image', rect, {});
    }
  }

  if (visible && isControl) {
    add('control', rect, {
      shows: shownBy(element),
      color: style.color,
      font: fontOf(style),
      padding: style.padding,
    });
  }

  if (element instanceof HTMLSelectElement) {
    return;
  }

  const addPseudo = (name: string) => {
    const pseudo = getComputedStyle(element, name);
    const { content } = pseudo;
    const paint = {
      ...boxOf(pseudo),
      ...(content !== '""' && { content, color: pseudo.color }),
    };

    if (
      !['none', 'normal'].includes(content) &&
      pseudo.display !== 'none' &&
      pseudo.visibility === 'visible' &&
      Number(pseudo.opacity) > 0 &&
      Object.keys(paint).length > 0
    ) {
      add(name, rect, {
        ...paint,
        size: `${pseudo.width} ${pseudo.height}`,
        inset: pseudo.inset,
        transform: pseudo.transform,
      });
    }
  };

  addPseudo('::before');

  for (const child of element.childNodes) {
    if (child instanceof Element) {
      read(child, origin, { opacity, filter }, paints);
    } else if (visible && child.textContent?.trim()) {
      const range = document.createRange();

      range.selectNodeContents(child);
      add('text', range.getBoundingClientRect(), {
        text: child.textContent.replace(/\s+/g, ' ').trim(),
        color: style.color,
        font: fontOf(style),
      });
    }
  }

  addPseudo('::after');
}

/** A gradient's id is generated; the DOM's comparison checks what it refers to. */
function withoutId(paint: string) {
  return paint.replace(/url\([^)]*\)/, 'url()');
}

function boxOf(style: CSSStyleDeclaration): Paint {
  const box: Paint = {};

  if (style.backgroundColor !== TRANSPARENT) {
    box.background = style.backgroundColor;
  }

  if (style.backgroundImage !== 'none') {
    box.image = style.backgroundImage;
  }

  for (const side of SIDES) {
    const [width, line, color] = ['width', 'style', 'color'].map((part) =>
      style.getPropertyValue(`border-${side}-${part}`),
    );

    if (parseFloat(width!) > 0 && color !== TRANSPARENT) {
      box[side] = `${width} ${line} ${color}`;
    }
  }

  if (style.boxShadow !== 'none') {
    box.shadow = style.boxShadow;
  }

  if (style.outlineStyle !== 'none' && style.outlineColor !== TRANSPARENT) {
    box.outline = `${style.outlineWidth} ${style.outlineStyle} ${style.outlineColor} ${style.outlineOffset}`;
  }

  if (Object.keys(box).length > 0 && style.borderRadius !== '0px') {
    box.radius = style.borderRadius;
  }

  return box;
}

function fontOf(style: CSSStyleDeclaration): string {
  return [
    style.fontStyle,
    style.fontWeight,
    style.fontSize,
    style.fontFamily.split(',')[0]!,
    style.letterSpacing,
    style.textDecorationLine,
  ].join(' ');
}

function shownBy(
  control: HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement,
): string {
  // The fixtures don't record which option is selected.
  if (control instanceof HTMLSelectElement) {
    return '';
  }

  if (/^(checkbox|radio)$/.test(control.type)) {
    return `checked: ${(control as HTMLInputElement).checked}`;
  }

  return control.value || `placeholder: ${control.placeholder}`;
}

function round(value: number) {
  // `+ 0`, as -0 reads as "-0".
  return Math.round(value * 10) / 10 + 0;
}

/**
 * The paints only one side has, in order, once the longest run both have in
 * common is taken out.
 */
function differences(theirs: Paint[], ours: Paint[]): string[] {
  const describe = (paint: Paint) =>
    Object.entries(paint)
      .map(([name, value]) => (name === 'what' ? value : `${name}: ${value}`))
      .join('; ');
  const a = theirs.map(describe);
  const b = ours.map(describe);
  const common = Array.from({ length: a.length + 1 }, () =>
    new Array<number>(b.length + 1).fill(0),
  );

  for (let i = a.length - 1; i >= 0; i--) {
    for (let j = b.length - 1; j >= 0; j--) {
      common[i]![j] =
        a[i] === b[j]
          ? common[i + 1]![j + 1]! + 1
          : Math.max(common[i + 1]![j]!, common[i]![j + 1]!);
    }
  }

  const found: string[] = [];
  let i = 0;
  let j = 0;

  while (i < a.length || j < b.length) {
    if (i < a.length && a[i] === b[j]) {
      i++;
      j++;
    } else if (
      j === b.length ||
      (i < a.length && common[i + 1]![j]! >= common[i]![j + 1]!)
    ) {
      found.push(`React: ${a[i++]}`);
    } else {
      found.push(`ours: ${b[j++]}`);
    }
  }

  return found.length > MOST_LISTED
    ? [...found.slice(0, MOST_LISTED), `and ${found.length - MOST_LISTED} more`]
    : found;
}
