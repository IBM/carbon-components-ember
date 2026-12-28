/**
 * Reads Carbon AI Chat's elements as the props of our components in the
 * `ai-chat` barrel: each element's properties, slots and events, from its
 * `custom-elements.json`, its compiled source and its TypeScript types.
 */

import fs from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';

import ts from 'typescript';

import { formatDefault } from './defaults.mjs';
import {
  boundArgs,
  createProgram,
  describe,
  emberComponents,
  signatureTypes,
  sourceFallbacks,
} from './ember-types.mjs';

const ADDON = path.resolve(
  import.meta.dirname,
  '../../carbon-components-ember',
);

/** Where the addon's `@carbon/ai-chat-components` is. */
export const AI_CHAT = path.dirname(
  createRequire(path.join(ADDON, 'package.json')).resolve(
    '@carbon/ai-chat-components/package.json',
  ),
);

/** Comes before a component's name, as it can share Carbon React's. */
export const AI_CHAT_PREFIX = 'ai-chat/';

// Properties we don't take: those that say where an element is in its parent,
// which our blocks and bound arguments do, and the class attribute.
const IGNORED = new Set(['slot', 'isNotChildOfHeader', 'class']);

// Elements our component isn't named after.
const COMPONENTS = {
  'cds-aichat-autocomplete': 'PromptLineAutocomplete',
  'cds-aichat-autocomplete-controller': 'PromptLineAutocomplete',
  'cds-aichat-history-shell': 'ChatHistory',
};

const pascal = (name) =>
  name.replace(/(?:^|-)(\w)/g, (_, letter) => letter.toUpperCase());

const camel = (name) =>
  name.replace(/-(\w)/g, (_, letter) => letter.toUpperCase());

/** The names our component may have: `cds-aichat-panel` is ChatPanel. */
const componentNames = (tag) => {
  const name = pascal(tag.replace('cds-aichat-', ''));
  return [COMPONENTS[tag], name, `Chat${name}`].filter(Boolean);
};

/** The element's compiled source, whose comments also name slots and events. */
const readSource = (file) =>
  fs
    .readFileSync(file, 'utf-8')
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/^\s*\/\/.*$/gm, '');

/** Lit's reactive properties, which `@state` and `@query` fields aren't. */
const properties = (source) =>
  new Set(
    [
      ...source.matchAll(
        /__decorate\(\[\s*property\([^\]]*?\],\s*\w+\.prototype,\s*"(\w+)"/g,
      ),
    ].map(([, name]) => name),
  );

/**
 * The element's slots, the unnamed one as `default`. Its template names them,
 * some through a method (`this.renderSlot("header")`); the manifest only has
 * the documented ones.
 */
const slots = (source) => {
  const names = [
    /<slot[^>]*?\sname="([\w-]+)"/g,
    ...(/<slot name=\$\{/.test(source)
      ? [/this\.render\w*Slot\(\s*["']([\w-]+)["']/g]
      : []),
  ].flatMap((pattern) => [...source.matchAll(pattern)].map(([, n]) => n));
  if (/<slot(?![^>]*\sname=)/.test(source)) names.push('default');
  return new Set(names.map(camel));
};

/** The events the element's code sends; the manifest misses some. */
const sentEvents = (source) =>
  [
    ...source.matchAll(
      /new CustomEvent\(\s*['"`]((?:\$\{prefix\})?[\w-]+)['"`]/g,
    ),
  ].map(([, name]) => name.replace('${prefix}', 'cds-aichat'));

const eventName = (event) => event.replace(/^cds-aichat-/, '');

/**
 * The argument that stands in for an event, named after some of its words:
 * `@onClose` for `history-header-close-click`, `@onToggle` for
 * `chain-of-thought-toggled`.
 */
function eventArg(event, args) {
  const words = eventName(event)
    .replace(/-on(?=\w+$)/, '-')
    .split('-');
  const names = words
    .flatMap((_, start) =>
      words.slice(start).map((_, i) => words.slice(start, start + i + 1)),
    )
    .map((part) => part.join(''))
    .flatMap((name) => [name, name.replace(/d$/, ''), name.replace(/ed$/, '')]);
  return [...args.keys()].find((arg) =>
    names.some((name) => arg.toLowerCase() === `on${name}`),
  );
}

/** A field's default, which the manifest has as source text. */
const manifestDefault = (text = '') =>
  /^(['"]).*\1$/.test(text)
    ? formatDefault(text.slice(1, -1))
    : /^(true|false|\d+)$/.test(text)
      ? text
      : undefined;

/** The manifest's elements, with what each one takes. */
function readElements(root) {
  const manifest = JSON.parse(
    fs.readFileSync(path.join(root, 'custom-elements.json'), 'utf-8'),
  );
  return manifest.modules.flatMap((module) =>
    (module.declarations ?? [])
      .filter((declaration) => declaration.customElement)
      .map((declaration) => {
        const file = path.join(root, module.path);
        const source = readSource(file);
        const members = new Map(
          (declaration.members ?? []).map((member) => [member.name, member]),
        );
        return {
          tag: declaration.tagName,
          className: declaration.name,
          types: file.replace(/\.js$/, '.d.ts'),
          fields: [...properties(source)]
            .filter((name) => !IGNORED.has(name))
            .map((name) => ({
              name,
              deprecated: members.get(name)?.deprecated,
              default: manifestDefault(members.get(name)?.default),
            })),
          slots: slots(source),
          events: new Map(
            [
              ...(declaration.events ?? []).map((event) => event.name),
              ...sentEvents(source),
            ]
              .filter(Boolean)
              .map((event) => [eventName(event), event]),
          ),
        };
      }),
  );
}

/**
 * Reads our `ai-chat` barrel's components and the elements they port, by
 * the component's name with `AI_CHAT_PREFIX`. An element without a component
 * is there under its tag, with one prop, `a component`, that nothing takes.
 */
export function readElementTypes({
  declarations,
  sources,
  root = AI_CHAT,
  barrel = 'ai-chat',
}) {
  declarations = path.resolve(declarations);
  const elements = readElements(root);
  const files = [...new Set(emberComponents(declarations, barrel).values())];
  const entry = path.join(import.meta.dirname, '__ai-chat__.ts');
  const program = createProgram(
    entry,
    [
      ...files.map((file) => file.replace(/\.d\.ts$/, '.js')),
      ...elements.map((element) => element.types.replace(/\.d\.ts$/, '.js')),
    ]
      .map((file) => `import '${file}';`)
      .join('\n'),
  );
  const checker = program.getTypeChecker();
  const bound = boundArgs(program, checker, declarations);

  const signatures = new Map();
  for (const file of files) {
    const module = checker.getSymbolAtLocation(program.getSourceFile(file));
    for (const symbol of checker.getExportsOfModule(module)) {
      if (symbol.name.endsWith('Signature')) {
        signatures.set(symbol.name.replace(/Signature$/, ''), {
          ...signatureTypes(checker, symbol),
          bound: bound.get(file) ?? new Set(),
          fallbacks: sourceFallbacks(sources, declarations, file),
        });
      }
    }
  }

  const components = new Map();
  for (const element of elements) {
    const name = componentNames(element.tag).find((n) => signatures.has(n));
    if (!name) {
      components.set(AI_CHAT_PREFIX + element.tag, {
        props: new Map([['a component', { own: true, kind: 'other' }]]),
        args: new Map(),
        blocks: new Set(),
      });
      continue;
    }
    const component = components.get(AI_CHAT_PREFIX + name) ?? {
      props: new Map(),
      events: new Map(),
      ...signatures.get(name),
    };
    const { props, args, blocks, events } = component;
    const type = instanceType(program, checker, element);
    const describeField = (name) => {
      const property = type?.getProperty(name);
      return property
        ? describe(checker.getTypeOfSymbol(property))
        : { kind: 'other' };
    };
    for (const { name, deprecated, default: value } of element.fields) {
      // The types leave out what upstream marks `@internal`.
      if (type && isHidden(type.getProperty(name))) continue;
      // `panelID` is our `@panelId`.
      const arg = [...args.keys()].find(
        (key) => key.toLowerCase() === name.toLowerCase(),
      );
      props.set(arg ?? name, {
        own: true,
        deprecated: Boolean(deprecated),
        default: value,
        ...describeField(name),
      });
    }
    // What the element takes from the Carbon web component it extends.
    for (const arg of args.keys()) {
      if (!props.has(arg) && isInherited(type?.getProperty(arg))) {
        props.set(arg, { own: false, ...describeField(arg) });
      }
    }
    for (const slot of element.slots) {
      if (blocks.has(slot)) continue;
      // An argument can stand in for a slot, unless it's the property's.
      const covered = args.has(slot) && !props.has(slot);
      props.set(covered ? slot : `<:${slot}>`, { own: true, kind: 'other' });
    }
    for (const [name, event] of element.events) {
      const arg = eventArg(event, args);
      // One argument stands in for one event.
      const taken = arg && (events.get(arg) ?? name) !== name;
      if (arg && !taken) events.set(arg, name);
      if (!arg || taken) {
        props.set(event, { own: true, kind: 'function' });
      } else if (!props.has(arg)) {
        props.set(arg, { own: true, kind: 'function' });
      }
    }
    components.set(AI_CHAT_PREFIX + name, component);
  }
  return components;
}

/** Whether a class's member is private or protected, or not in its types. */
const isHidden = (member) =>
  !member ||
  member.declarations?.some(
    (declaration) =>
      ts.getCombinedModifierFlags(declaration) &
      (ts.ModifierFlags.Private | ts.ModifierFlags.Protected),
  );

/** Whether a class's member is a property of Carbon's, not Lit's or the DOM's. */
const isInherited = (member) =>
  !isHidden(member) &&
  member?.declarations?.some(
    (declaration) =>
      (ts.isPropertyDeclaration(declaration) || ts.isAccessor(declaration)) &&
      !/\/typescript\/lib\/|\/node_modules\/(@lit|lit|lit-element)\//.test(
        declaration.getSourceFile().fileName,
      ),
  );

/** The type of an element's class, from its declarations. */
function instanceType(program, checker, { types, className }) {
  const declaration = program
    .getSourceFile(types)
    ?.statements.find(
      (statement) =>
        ts.isClassDeclaration(statement) && statement.name?.text === className,
    );
  return (
    declaration &&
    checker.getDeclaredTypeOfSymbol(
      checker.getSymbolAtLocation(declaration.name),
    )
  );
}
