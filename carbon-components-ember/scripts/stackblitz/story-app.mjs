/**
 * Writes a story as the module of an app: what `render` returns, with the
 * story's args filled in and its decorators around it, and only the imports
 * and declarations that needs.
 *
 * Stories mostly render a template with their args, so an arg goes where the
 * template uses it: `@size={{args.size}}` becomes `@size="lg"`, and goes when
 * the story sets none. Other values, such as lists, get a `const` named after
 * the arg.
 */

import path from 'node:path';

import { storyNameFromExport, toId } from 'storybook/internal/csf';

import {
  declaredNames,
  eachReference,
  elseIfOf,
  isUsed,
  NAME_START,
  REMOVE,
} from './source.mjs';

const unset = { literal: undefined };

// Marks in a template's code for the whitespace around what replaces a tag:
// none of it, before or after; some; or as if the tag weren't there.
const TRIM_BEFORE = '\uE000';
const TRIM_AFTER = '\uE001';
const SPACE = '\uE002';
const NOTHING = '\uE003';

/** Code for a tag, with the whitespace around it that the tag's `~`s trim. */
const trimmedAs = (tag, code) =>
  `${tag.startsWith('{{~') ? TRIM_BEFORE : ''}${code}${tag.endsWith('~}}') ? TRIM_AFTER : ''}`;

const withoutMarks = (code) =>
  code
    .replace(/\s*\uE000|\uE001\s*/g, '')
    .replace(/\s*\uE002\s*/g, '\n')
    .replace(/(\s*)\uE003(\s*)/g, (_, before, after) => after || before);

// How `{{else if …}}` starts.
const ELSE = /^\{\{~?else\s+/;

/** An import's path as a file's, unless it's a package or `#storybook/…`. */
const absolute = (from, file) =>
  from.startsWith('.') ? path.resolve(path.dirname(file), from) : from;

// Names a `const` can't take, or that mean something in a template.
const RESERVED = new Set(
  `action array args as break case catch class component const continue debugger
  default delete do each element else enum eq export extends false finally fn for
  function gt gte hash helper if import in let log lt lte modifier neq new not
  null on or outlet return static style super switch this throw true try typeof
  undefined unless var void while with yield`.split(/\s+/),
);

/** What a value is written as, without the types around it. */
function unwrap(node) {
  return [
    'TSAsExpression',
    'TSNonNullExpression',
    'TSSatisfiesExpression',
    'ParenthesizedExpression',
  ].includes(node?.type)
    ? unwrap(node.expression)
    : node;
}

function literalOf(node) {
  if (node.type === 'Literal' && !node.regex && !node.bigint) {
    return { literal: node.value };
  }

  if (node.type === 'TemplateLiteral' && !node.expressions.length) {
    return { literal: node.quasis[0].value.cooked };
  }

  if (node.type === 'Identifier' && node.name === 'undefined') {
    return unset;
  }

  if (node.type === 'UnaryExpression' && node.operator === '-') {
    const operand = literalOf(unwrap(node.argument));

    return operand && { literal: -operand.literal };
  }

  return undefined;
}

const written = ({ literal }) =>
  typeof literal === 'string' ? JSON.stringify(literal) : String(literal);

const property = (object, name) =>
  object?.properties?.find(({ key }) => key && (key.name ?? key.value) === name)
    ?.value;

/** What a value is called where it's written: `onClick: fn()`. */
function nameIn(parent) {
  switch (parent?.type) {
    case 'Property':
    case 'PropertyDefinition':
      return parent.key.name ?? parent.key.value;
    case 'VariableDeclarator':
      return parent.id.name;
    case 'AssignmentPattern':
      return parent.left.name;
    default:
      return undefined;
  }
}

/** An object or array literal, which can be a constant of the module's. */
function literalNode(node, type, module) {
  const literal =
    node.type === 'Identifier' ? unwrap(module.valueOf(node.name)) : node;

  if (literal?.type !== type) {
    throw new Error(`can't read ${module.code(node)}`);
  }

  return literal;
}

/**
 * The stories a module exports, by name: the objects each is made of, those it
 * extends first.
 */
export function readStories(module) {
  return readPage(module).stories;
}

/** Those on the page's docs, where the button is. */
export function readDocsStories(module) {
  // Later tags win: a story can take back its page's `!autodocs`.
  const isHidden = (objects) =>
    objects
      .map((object) => unwrap(property(object, 'tags')))
      .filter(Boolean)
      .flatMap((tags) => literalNode(tags, 'ArrayExpression', module).elements)
      .findLast(({ value }) => ['autodocs', '!autodocs'].includes(value))
      ?.value === '!autodocs';

  return new Map(
    [...readStories(module)].filter(([, objects]) => !isHidden(objects)),
  );
}

/**
 * The args a story's `render` and decorators read, as a control does nothing for
 * any other. Undefined if it can't tell: a story without a `render` gives them
 * all to its component, and one can hand its args on whole.
 */
export function readArgsOf(module, objects) {
  const render = functionOf(
    objects.map((object) => property(object, 'render')).findLast(Boolean),
    module,
  );

  if (!render) {
    return undefined;
  }

  // Imported ones, from `.storybook`, read none.
  const decorators = objects
    .map((object) => unwrap(property(object, 'decorators')))
    .flatMap((node) => node?.elements ?? [])
    .map((node) => functionOf(node, module))
    .filter(Boolean);
  const reads = [
    readsOf(render, render.params[0], module),
    ...decorators.map((node) =>
      readsOf(node, node.params[1], module, String.raw`\.args`),
    ),
  ];

  return reads.includes(undefined) ? undefined : [...new Set(reads.flat())];
}

function functionOf(value, module) {
  const node = unwrap(value);

  if (node?.type === 'Identifier') {
    return (
      module.functionOf(node.name) ??
      (module.valueOf(node.name) &&
        functionOf(module.valueOf(node.name), module))
    );
  }

  return ['ArrowFunctionExpression', 'FunctionExpression'].includes(node?.type)
    ? node
    : undefined;
}

// The names read of a function's parameter, or of what it has under `path`.
function readsOf({ body, params }, param, module, path = '') {
  if (!param) {
    return [];
  }

  if (param.type !== 'Identifier') {
    return undefined;
  }

  const whole = String.raw`${NAME_START}${param.name}${path}(?![\w$])(?!\s*:)`;
  const names = [];
  // Another parameter's default can read them: `open = args.open`.
  const code = [...params.filter((other) => other !== param), body]
    .map((node) => module.code(node))
    .join('\n')
    // A decorator gives the story its args.
    .replace(/<RenderStory\b[^>]*>/g, '')
    // Another function of the file's gets them: `modalState(args)`.
    .replace(
      new RegExp(String.raw`${NAME_START}(\w+)\(${whole}(?=[,)])`, 'g'),
      (call, name) => {
        const node = functionOf({ type: 'Identifier', name }, module);
        const reads = node && readsOf(node, node.params[0], module);

        names.push(...(reads ?? []));

        return reads ? '' : call;
      },
    );

  for (const [, name] of code.matchAll(
    new RegExp(String.raw`${whole}(?:\??\.([\w$]+))?`, 'g'),
  )) {
    if (!name) {
      return undefined;
    }

    names.push(name);
  }

  return names;
}

/** Its stories, and the type it gives their args. */
function readPage(module) {
  const stories = new Map();
  // With those it doesn't export, which others can extend.
  const all = new Map();
  let meta;
  let argsType;

  const objectsOf = ([input]) => {
    if (!input) {
      return [];
    }

    const object = literalNode(unwrap(input), 'ObjectExpression', module);

    // What it spreads, `...hidden`, comes before its own.
    return [
      ...object.properties
        .filter(({ type }) => type === 'SpreadElement')
        .map(({ argument }) =>
          literalNode(unwrap(argument), 'ObjectExpression', module),
        ),
      object,
    ];
  };

  for (const statement of module.statements) {
    const { declarations = [] } = statement.declaration ?? statement;

    for (const { id, init } of declarations) {
      const call = unwrap(init);
      const { object: base, property: method } = call?.callee ?? {};

      if (method?.name === 'meta') {
        meta = objectsOf(call.arguments).at(-1);
        argsType = argsTypeOf(call);
      } else if (method?.name === 'story') {
        all.set(id.name, [meta, ...objectsOf(call.arguments)]);
      } else if (method?.name === 'extend' && all.has(base.name)) {
        all.set(id.name, [...all.get(base.name), ...objectsOf(call.arguments)]);
      }

      if (statement.type === 'ExportNamedDeclaration' && all.has(id.name)) {
        stories.set(id.name, all.get(id.name));
      }
    }
  }

  return { stories, argsType };
}

/** `StoryArgs` of `preview.type<{ args: StoryArgs }>().meta({…})`. */
const argsTypeOf = ({ callee }) =>
  callee.object.typeArguments?.params[0].members.find(
    ({ key }) => key.name === 'args',
  )?.typeAnnotation.typeAnnotation;

/** A story's id and title in Storybook. */
export function describe(objects, name) {
  const title = property(objects[0], 'title').value;
  const own = objects
    .slice(1)
    .map((object) => property(object, 'name')?.value)
    .findLast(Boolean);

  return {
    id: toId(title, storyNameFromExport(name)),
    title: `${title.split('/').slice(1).join(' ')}: ${own ?? storyNameFromExport(name)}`,
  };
}

/** How a template writes a string: `"text"`, unless quotes in it need others. */
function quoted(text) {
  if (!text.includes('"')) {
    return `"${text}"`;
  }

  return text.includes("'") ? undefined : `'${text}'`;
}

/**
 * Code taken from modules, with the declarations it refers to. A story's are
 * for itself, so they lose their `export`.
 */
export class Code {
  keepsExports = true;
  // What it refers to outside itself, by module, then by local name.
  imports = new Map();
  // The stylesheets of the modules it takes code from.
  styles = new Set();
  #declarations = new Map();

  constructor(module) {
    this.module = module;
    this.addStyles(module);
  }

  addStyles({ file, statements }) {
    for (const { type, specifiers, source } of statements) {
      if (type === 'ImportDeclaration' && !specifiers.length) {
        this.styles.add(absolute(source.value, file));
      }
    }
  }

  has(name) {
    return this.#declarations.has(this.module.declarationOf(name));
  }

  /** Adds what a name stands for in a module. */
  include(name, module = this.module) {
    const imported = module.importOf(name);

    if (imported) {
      this.#addImport(name, imported, module);

      return;
    }

    const statement = module.declarationOf(name);

    if (!statement || this.#declarations.has(statement)) {
      return;
    }

    if (['meta', ...readStories(module).keys()].includes(name)) {
      throw new Error(`it refers to ${name}`);
    }

    this.#declarations.set(statement, undefined);
    this.#declarations.set(
      statement,
      module.withComments(statement, () =>
        this.printCode(
          this.keepsExports ? statement : (statement.declaration ?? statement),
          { module },
        ),
      ),
    );
  }

  #addImport(name, imported, module) {
    const key = absolute(imported.from, module.file);
    const names = this.imports.get(key) ?? new Map();
    const other = [...this.imports.entries()].find(
      ([from, others]) => from !== key && others.has(name),
    );

    if (other) {
      throw new Error(`${name} is imported from two modules`);
    }

    names.set(name, imported);
    this.imports.set(key, names);
  }

  /** A piece of a module's code, with its spies as functions that log. */
  printCode(node, { module = this.module, argName, replace } = {}) {
    const isSpy = (name) => {
      const imported = module.importOf(name);

      return imported?.from === 'storybook/test' && imported.name === 'fn';
    };

    eachReference(node, (name) => {
      if (!isSpy(name)) {
        this.include(name, module);
      }
    });

    return module.print(node, (child, parent) => {
      if (
        child.type === 'CallExpression' &&
        child.callee.type === 'Identifier' &&
        isSpy(child.callee.name)
      ) {
        const name = nameIn(parent) ?? argName;

        return child.arguments.length
          ? this.printCode(child.arguments[0], { module, replace })
          : `(...values: unknown[]) => console.log(${name ? `'${name}', ` : ''}...values)`;
      }

      return replace?.(child);
    });
  }

  /**
   * The declarations, as the module orders them, after other modules': those
   * that `code` needs, if it's given. Args can leave a helper unused.
   */
  declarations(code) {
    const { statements } = this.module;
    const all = [...this.#declarations].sort(
      ([a], [b]) => statements.indexOf(a) - statements.indexOf(b),
    );

    const isUnused = ([statement]) => {
      const others = all
        .filter(([other]) => other !== statement)
        .map(([, other]) => other);

      return !declaredNames(statement).some((name) =>
        isUsed(name, [...others, code].join('\n')),
      );
    };

    if (code !== undefined) {
      // One that goes can leave another unused.
      for (let index; (index = all.findIndex(isUnused)) !== -1;) {
        all.splice(index, 1);
      }
    }

    return all.map(([, declaration]) => declaration);
  }
}

class StoryApp extends Code {
  keepsExports = false;
  // The consts for args, and the names of the args that need the whole object.
  #consts = new Map();
  #whole = false;
  #inObject = new Set();

  constructor(module, objects, load) {
    super(module);
    this.objects = objects;
    this.load = load;
    this.args = this.#readArgs();
    this.taken = this.#namesInUse();
  }

  get(name) {
    return this.objects
      .map((object) => property(object, name))
      .findLast(Boolean);
  }

  /**
   * What it has under a path, such as `parameters` and `layout`, with the module
   * that has it. Storybook merges the objects.
   */
  setting(...path) {
    return this.objects
      .map((value) =>
        path.reduce((found, name) => found && this.#lookUp(name, found), {
          value,
          module: this.module,
        }),
      )
      .findLast(Boolean);
  }

  // What an object has under a name, which a constant or a spread can hold.
  #lookUp(name, { value, module }) {
    const node = unwrap(value);

    if (node.type === 'Identifier') {
      const [owner, declared] = this.#follow(node.name, module);
      const constant = owner.valueOf(declared);

      if (constant) {
        return this.#lookUp(name, { value: constant, module: owner });
      }
    }

    if (node.type !== 'ObjectExpression') {
      throw new Error(`can't look up ${name} in ${module.code(node)}`);
    }

    return node.properties
      .map((entry) =>
        entry.type === 'SpreadElement'
          ? this.#lookUp(name, { value: entry.argument, module })
          : String(entry.key.name ?? entry.key.value) === name && {
              value: entry.value,
              module,
            },
      )
      .findLast(Boolean);
  }

  // Later objects' args win, as Storybook merges them. An arg's value is code
  // of the module that has it.
  #readArgs() {
    const args = new Map();

    const add = (value, module = this.module) => {
      const node = unwrap(value);

      const cannotRead = () => {
        throw new Error(`can't read the args ${module.code(node)}`);
      };

      switch (node.type) {
        case 'ObjectExpression':
          for (const entry of node.properties) {
            if (entry.type === 'SpreadElement') {
              add(entry.argument, module);
            } else {
              args.set(entry.key.name ?? entry.key.value, {
                value: entry.value,
                module,
              });
            }
          }

          break;
        case 'Identifier': {
          const [owner, name] = this.#follow(node.name, module);

          add(owner.valueOf(name) ?? cannotRead(), owner);
          break;
        }

        // `Default.input.args`
        case 'MemberExpression':
          (readStories(module).get(node.object.object?.name) ?? cannotRead())
            .map((object) => property(object, node.property.name))
            .filter(Boolean)
            .forEach((object) => add(object, module));
          break;

        // A function that returns an object.
        case 'CallExpression': {
          const [owner, name] = this.#follow(node.callee.name, module);
          const { body } =
            owner.functionOf(name) ?? owner.valueOf(name) ?? cannotRead();
          const result =
            body.type === 'BlockStatement'
              ? body.body.length === 1 && body.body[0].argument
              : body;

          add(node.arguments.length || !result ? cannotRead() : result, owner);
          break;
        }

        default:
          cannotRead();
      }
    };

    this.objects
      .map((object) => property(object, 'args'))
      .filter(Boolean)
      .forEach((object) => add(object));

    return args;
  }

  // The module that declares a name, and what it's called there.
  #follow(name, module) {
    const imported = module.importOf(name);

    return imported
      ? this.#follow(imported.name, this.load(imported.from, module))
      : [module, name];
  }

  // Every name in the story and its decorators, whatever it is there.
  #namesInUse() {
    const names = new Set(RESERVED);

    for (const object of this.objects) {
      const code = ['render', 'decorators']
        .map((name) => property(object, name))
        .filter(Boolean)
        .map((node) => this.module.code(node))
        .join(' ');

      // Not `args.size` or `@size`, whose names a const can take.
      for (const [name] of code.matchAll(
        new RegExp(String.raw`${NAME_START}[A-Za-z_$][\w$]*`, 'g'),
      )) {
        names.add(name);
      }
    }

    return names;
  }

  /** What an arg is in the code: a literal, or the code that stands for it. */
  arg(name) {
    const arg = this.args.get(name);

    if (!arg) {
      return unset;
    }

    const { value, module } = this.#mapped(name, arg);
    const node = unwrap(value);
    const literal = literalOf(node);

    if (literal) {
      return literal;
    }

    // An icon, or a list the module declares.
    if (node.type === 'Identifier') {
      this.include(node.name, module);

      return { code: node.name };
    }

    if (this.taken.has(name) || this.module.declarationOf(name)) {
      this.#inObject.add(name);

      return { code: `args.${name}` };
    }

    if (!this.#consts.has(name)) {
      // Set first, so the consts keep the order the template uses them in.
      this.#consts.set(name, undefined);
      this.#consts.set(name, this.#argCode(name));
    }

    return { code: name, isConst: true };
  }

  // `argTypes` can map the option an arg names to its value.
  #mapped(name, arg) {
    const mapping = this.setting('argTypes', name, 'mapping');
    const option = literalOf(unwrap(arg.value))?.literal;

    return (mapping && this.#lookUp(String(option), mapping)) ?? arg;
  }

  #argCode(name) {
    const { value, module } = this.#mapped(name, this.args.get(name));

    return this.printCode(value, { module, argName: name });
  }

  /**
   * What a template's expression comes down to with the story's args: a
   * literal, or the node or code left of it.
   */
  #reduce(node, values) {
    switch (node.type) {
      case 'GlimmerStringLiteral':
      case 'GlimmerNumberLiteral':
      case 'GlimmerBooleanLiteral':
        return { literal: node.value };
      case 'GlimmerNullLiteral':
        return { literal: null };
      case 'GlimmerUndefinedLiteral':
        return unset;
      case 'GlimmerPathExpression':
        return values(node) ?? { node };
    }

    const { path: callee, params = [], hash } = node;

    if (!callee || hash?.pairs.length) {
      return { node };
    }

    if (!params.length) {
      const value =
        node.type === 'GlimmerMustacheStatement' &&
        this.#reduce(callee, values);

      return !value || value.node === callee ? { node } : value;
    }

    if (this.module.importOf(callee.original)) {
      return { node };
    }

    const reduced = params.map((param) => this.#reduce(param, values));
    const isKnown = (value) => value && 'literal' in value;
    const [first, second, third = unset] = reduced;

    switch (callee.original) {
      case 'if':
        return isKnown(first) ? (first.literal ? second : third) : { node };
      case 'unless':
        return isKnown(first) ? (first.literal ? third : second) : { node };
      case 'eq':
        return reduced.every(isKnown)
          ? { literal: first.literal === second.literal }
          : { node };
      case 'not':
        return isKnown(first) ? { literal: !first.literal } : { node };
      default:
        return { node };
    }
  }

  /**
   * Prints a template's nodes with the values that `values` gives for its
   * paths: `args.size`, or a decorator's `context.args.size`.
   */
  template(module, values, element = () => undefined) {
    const print = (node) => module.print(node, replace);
    const written = (value) => value.code ?? print(value.node);

    const replace = (node) => {
      switch (node.type) {
        case 'GlimmerElementNode':
          return element(node) ?? this.#element(node, module, values, replace);
        case 'GlimmerAttrNode':
          return this.#attribute(node, values, written);
        case 'GlimmerMustacheStatement': {
          const text = this.#text(node, values, written);

          return text === undefined ? text : trimmedAs(module.code(node), text);
        }
        case 'GlimmerBlockStatement':
          return this.#blockStatement(node, module, values, replace);
        case 'GlimmerSubExpression':
        case 'GlimmerPathExpression': {
          const value = this.#reduce(node, values);

          if ('literal' in value) {
            return typeof value.literal === 'string'
              ? (quoted(value.literal) ?? JSON.stringify(value.literal))
              : String(value.literal);
          }

          return value.node === node ? undefined : written(value);
        }
      }

      return undefined;
    };

    return replace;
  }

  // `<args.renderIcon />` is `<Asleep />`.
  #element(node, module, values, replace) {
    if (!node.tag.includes('.') || node.path?.head?.type !== 'VarHead') {
      return undefined;
    }

    const value = values({ ...node.path, original: node.tag });

    if (!value) {
      return undefined;
    }

    const inside = module.splice(
      node.start + 1 + node.tag.length,
      node.end,
      [...node.attributes, ...node.modifiers, ...node.children].sort(
        (a, b) => a.start - b.start,
      ),
      (child) => module.print(child, replace),
    );

    return `<${value.code}${inside.replace(`</${node.tag}>`, `</${value.code}>`)}`;
  }

  #attribute(node, values, written) {
    if (node.value.type !== 'GlimmerMustacheStatement') {
      return undefined;
    }

    const value = this.#reduce(node.value, values);

    if (!('literal' in value)) {
      return value.node === node.value
        ? undefined
        : `${node.name}={{${written(value)}}}`;
    }

    const { literal } = value;

    if (literal === undefined) {
      return REMOVE;
    }

    if (typeof literal !== 'string') {
      return `${node.name}={{${literal}}}`;
    }

    return /&|\{\{/.test(literal) || !quoted(literal)
      ? `${node.name}={{${quoted(literal) ?? JSON.stringify(literal)}}}`
      : `${node.name}=${quoted(literal)}`;
  }

  #text(node, values, written) {
    const value = this.#reduce(node, values);

    if (!('literal' in value)) {
      return value.node === node ? undefined : `{{${written(value)}}}`;
    }

    const text = String(value.literal ?? '');

    if (!text) {
      return '';
    }

    return /[<&"]|\{\{|^\s|\s$/.test(text)
      ? `{{${quoted(text) ?? JSON.stringify(text)}}}`
      : text;
  }

  // `{{#if args.disabled}}` keeps the block the story shows.
  #blockStatement(node, module, values, replace) {
    const code = module.code(node);
    const shown = this.#shownBlock(node, module, values, replace);

    if (shown === undefined) {
      return undefined;
    }

    return ELSE.test(code)
      ? shown && `{{else}}${shown}`
      : trimmedAs(code, shown || NOTHING);
  }

  // What's in that block, or nothing when the args don't tell which it is.
  #shownBlock(node, module, values, replace) {
    if (!['if', 'unless'].includes(node.path.original)) {
      return undefined;
    }

    const value = this.#reduce(node.params[0], values);

    if (!('literal' in value)) {
      return undefined;
    }

    const isShown = Boolean(value.literal) === (node.path.original === 'if');
    const block = isShown ? node.program : node.inverse;
    const elseIf = elseIfOf(block);

    if (elseIf) {
      return (
        this.#shownBlock(elseIf, module, values, replace) ??
        // It starts the statement now.
        `${module.print(elseIf, replace).replace(ELSE, '{{#')}{{/${elseIf.path.original}}}`
      );
    }

    if (!block) {
      return '';
    }

    // Its whitespace, unless the tags around it trim that.
    const code = module.print(block, replace);
    const content = code.trim();
    const isTrimmed = [
      module.source.slice(0, block.start).trimEnd().endsWith('~}}'),
      module.source.slice(block.end).trimStart().startsWith('{{~'),
    ];

    return (
      content &&
      [
        /^\s/.test(code) && !isTrimmed[0] ? SPACE : '',
        content,
        /\s$/.test(code) && !isTrimmed[1] ? SPACE : '',
      ].join('')
    );
  }

  /** What `args` and `args.size` are, in a template and in JavaScript. */
  #storyValues = (param) => (node) => {
    const [head, name, ...rest] = node.original.split('.');

    if (head !== param) {
      return undefined;
    }

    if (!name) {
      this.#whole = true;

      return { code: 'args' };
    }

    const value = this.arg(name);

    if (!rest.length) {
      return value;
    }

    if ('literal' in value) {
      this.#inObject.add(name);

      return { code: node.original };
    }

    return { code: [value.code, ...rest].join('.') };
  };

  /** The same as `#reduce`, for JavaScript. */
  #fold(node, isArg) {
    const inner = unwrap(node);
    const fold = (child) => this.#fold(child, isArg);
    const literal = literalOf(inner);

    if (literal) {
      return literal;
    }

    if (isArg(inner)) {
      const value = this.arg(inner.property.name);

      return 'literal' in value ? value : { node };
    }

    switch (inner.type) {
      case 'UnaryExpression': {
        const value = fold(inner.argument);

        return inner.operator === '!' && 'literal' in value
          ? { literal: !value.literal }
          : { node };
      }

      case 'LogicalExpression': {
        const left = fold(inner.left);

        if (!('literal' in left)) {
          return { node };
        }

        const isLeft = {
          '??': left.literal !== null && left.literal !== undefined,
          '||': Boolean(left.literal),
          '&&': !left.literal,
        }[inner.operator];

        return isLeft ? left : fold(inner.right);
      }

      case 'ConditionalExpression': {
        const test = fold(inner.test);

        return 'literal' in test
          ? fold(test.literal ? inner.consequent : inner.alternate)
          : { node };
      }

      default:
        return { node };
    }
  }

  #script = (param) => (node) => {
    const isArg = ({ type, object, computed }) =>
      param !== undefined &&
      type === 'MemberExpression' &&
      !computed &&
      object.type === 'Identifier' &&
      object.name === param;
    const print = (child) => this.module.print(child, this.#both(param));

    if (isArg(node)) {
      const value = this.arg(node.property.name);

      return 'literal' in value ? written(value) : value.code;
    }

    if (
      [
        'ConditionalExpression',
        'LogicalExpression',
        'UnaryExpression',
      ].includes(node.type)
    ) {
      const value = this.#fold(node, isArg);

      if ('literal' in value) {
        return written(value);
      }

      return value.node === node ? undefined : `(${print(value.node)})`;
    }

    // `if (args.disabled) {…}` keeps the branch the story takes.
    if (node.type === 'IfStatement') {
      const test = this.#fold(node.test, isArg);

      if (!('literal' in test)) {
        return undefined;
      }

      const branch = test.literal ? node.consequent : node.alternate;

      return !branch
        ? REMOVE
        : branch.type === 'BlockStatement' &&
            !branch.body.flatMap(declaredNames).length
          ? branch.body.map(print).join('\n\n')
          : print(branch);
    }

    // `args.onChange?.(value)`: the story sets it or doesn't.
    if (node.type === 'ExpressionStatement') {
      const call = node.expression.expression ?? node.expression;

      if (
        call.type === 'CallExpression' &&
        isArg(call.callee) &&
        this.arg(call.callee.property.name) === unset
      ) {
        return REMOVE;
      }
    }

    if (node.type === 'Identifier' && node.name === param) {
      this.#whole = true;

      return 'args';
    }

    return undefined;
  };

  /**
   * What the story renders, as `{ setup, template }`: the statements before its
   * template, and what's in it.
   */
  render() {
    let render = this.get('render');

    // `render: renderForm`, `render: Expandable.input.render`.
    for (let node; node !== render;) {
      node = render;

      if (node?.type === 'Identifier') {
        render =
          this.module.valueOf(node.name) ??
          this.module.declarationOf(node.name)?.declaration ??
          this.module.declarationOf(node.name) ??
          node;
      } else if (node?.type === 'MemberExpression') {
        const story = readStories(this.module).get(node.object.object?.name);

        render =
          story
            ?.map((object) => property(object, 'render'))
            .findLast(Boolean) ?? node;
      }
    }

    if (!render) {
      return this.#component();
    }

    const { params = [], body } = render;
    const [param] = params;
    const isPlain =
      body && params.length < 2 && (!param || param.type === 'Identifier');

    if (!isPlain) {
      return this.#call(render);
    }

    // `render: () => <template>…</template>`, or `() => Demo`.
    if (body.type !== 'BlockStatement') {
      return body.type === 'GlimmerTemplate'
        ? { setup: '', template: this.#contents(body, param?.name) }
        : this.#call(render);
    }

    const statements = body.body.slice(0, -1);
    const result = body.body.at(-1).argument;
    const clashes = statements
      .flatMap(declaredNames)
      .some(
        (name) => this.module.declarationOf(name) || this.module.importOf(name),
      );

    if (result?.type !== 'GlimmerTemplate' || clashes) {
      return this.#call(render);
    }

    const locals = new Set(statements.flatMap(declaredNames));
    const template = this.#contents(result, param?.name, locals);
    const setup = this.module.splice(
      body.start + 1,
      result.start,
      statements,
      (statement) => {
        this.#refer(statement, param?.name, locals);

        return this.printCode(statement, {
          replace: this.#both(param?.name),
        });
      },
    );

    // Up to `return `, which `result` follows.
    return { setup: setup.replace(/return\s*\(?\s*$/, ''), template };
  }

  // Templates are in classes and functions, and JavaScript around them.
  #both(param) {
    const template = this.template(this.module, this.#storyValues(param));
    const script = this.#script(param);

    return (node) =>
      node.type.startsWith('Glimmer') ? template(node) : script(node);
  }

  #refer(node, param, locals = new Set()) {
    eachReference(node, (name) => {
      if (name !== param && !locals.has(name)) {
        this.include(name);
      }
    });
  }

  #contents(template, param, locals) {
    this.#refer(template, param, locals);

    return this.#inner(this.module, template, this.#both(param));
  }

  #inner(module, template, replace) {
    const start = module.source.indexOf('>', template.start) + 1;
    const end = module.source.lastIndexOf('</template>', template.end);

    return module.splice(start, end, template.body ?? [], (node) =>
      module.print(node, replace),
    );
  }

  // A render this can't take apart: `render: renderAnswer(ANSWER)`.
  #call(render) {
    this.#refer(render);

    const isFunction = /Function/.test(render.type);
    const code = this.printCode(render, {
      // `StoryArgs` says nothing here.
      replace: (node) =>
        isFunction &&
        render.params.some((param) => param.typeAnnotation === node)
          ? ''
          : undefined,
    });
    const takesArgs = !isFunction || render.params.length > 0;

    this.#whole ||= takesArgs;

    return {
      setup: `const Story = (${code})(${takesArgs ? 'args' : ''});\n`,
      template: '<Story />',
    };
  }

  // A story without a render shows its component with its args.
  #component() {
    const { name } = this.get('component');

    this.include(name);

    const args = [...this.args.keys()].map((key) => {
      const value = this.arg(key);

      if (!('literal' in value)) {
        return `@${key}={{${value.code}}}`;
      }

      if (value.literal === undefined) {
        return '';
      }

      return typeof value.literal === 'string' && quoted(value.literal)
        ? `@${key}=${quoted(value.literal)}`
        : `@${key}={{${JSON.stringify(value.literal)}}}`;
    });

    return { setup: '', template: `<${name} ${args.join(' ')} />` };
  }

  /** The story's own decorators, then the page's, from the inside out. */
  #decorators() {
    const [meta, ...stories] = this.objects;

    return [...stories, meta]
      .map((object) => unwrap(property(object, 'decorators')))
      .filter(Boolean)
      .flatMap(({ elements }) => elements)
      .map((node) => {
        const imported =
          node.type === 'Identifier' && this.module.importOf(node.name);
        const module = imported
          ? this.load(imported.from, this.module)
          : this.module;
        const decorator =
          node.type === 'Identifier'
            ? module.valueOf(imported?.name ?? node.name)
            : node;

        if (decorator?.body?.type !== 'GlimmerTemplate') {
          throw new Error("can't read a decorator");
        }

        this.addStyles(module);

        return { module, decorator };
      });
  }

  #decorate(rendered) {
    let { setup, template } = rendered;

    this.#decorators().forEach(({ module, decorator }, index) => {
      const [story, context] = decorator.params.map(({ name }) => name);
      const slot = `<!--${index}-->`;
      let count = 0;

      eachReference(decorator.body, (name) => {
        if (![story, context].includes(name) && name !== 'RenderStory') {
          this.include(name, module);
        }
      });

      const values = (node) => {
        const [head, kind, name] = node.original.split('.');

        if (head !== context) {
          return undefined;
        }

        if (kind === 'args') {
          return this.arg(name);
        }

        if (kind === 'parameters') {
          const value = this.setting('parameters', name);

          return value ? literalOf(unwrap(value.value)) : unset;
        }

        throw new Error(`a decorator reads ${node.original}`);
      };

      const wrapper = this.#inner(
        module,
        decorator.body,
        this.template(module, values, (node) => {
          if (node.tag !== 'RenderStory') {
            return undefined;
          }

          count += 1;

          return slot;
        }),
      );

      if (count === 1) {
        template = wrapper.replace(slot, () => template);
      } else {
        const name = index ? `Story${index + 1}` : 'Story';

        setup += `\nconst ${name} = <template>${template}</template>;\n`;
        template = wrapper.replaceAll(slot, `<${name} />`);
      }
    });

    return { setup, template };
  }

  /** The app's module, but for its imports, which are in `imports`. */
  write() {
    const { setup, template } = this.#decorate(this.render());
    const consts = [];

    const { argsType } = readPage(this.module);
    const type = this.#whole && argsType;

    if (type) {
      this.#refer(type);
    }

    if (this.#whole || this.#inObject.size) {
      const names = this.#whole ? [...this.args.keys()] : [...this.#inObject];
      const entries = names.map(
        (name) => `${JSON.stringify(name)}: ${this.#argCode(name)}`,
      );

      consts.push(
        `const args${type ? `: ${this.module.code(type)}` : ''} = { ${entries.join(', ')} };`,
      );
    }

    for (const [name, code] of this.#consts) {
      consts.push(`const ${name} = ${code};`);
    }

    const code = [
      consts.join('\n'),
      setup,
      `<template>${template}</template>`,
    ].filter((part) => part.trim());

    return withoutMarks(
      [...this.declarations(code.join('\n')), ...code].join('\n\n'),
    );
  }
}

/**
 * A story as a module's code, with what that needs to import, by the file or
 * package it comes from, its stylesheets, and how Storybook lays it out.
 */
export function storyApp(module, objects, load) {
  const app = new StoryApp(module, objects, load);

  return {
    code: app.write(),
    imports: app.imports,
    styles: app.styles,
    layout: app.setting('parameters', 'layout')?.value.value,
  };
}
