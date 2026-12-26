/**
 * Reads the addon's modules for `story-app.mjs`: what each declares and
 * imports, which names a piece of code refers to, and the code of a piece with
 * parts of it replaced.
 */

import fs from 'node:fs';

import { toTree } from 'ember-estree';

// Not code, or listed twice in the tree.
const NOT_CHILDREN = new Set(['loc', 'parent', 'range', 'tokens']);
// An element's tag, in parts, and what its block yields.
const NOT_ELEMENT_CHILDREN = new Set(['blockParamNodes', 'parts', 'path']);

const isNode = (value) =>
  typeof value?.type === 'string' && typeof value.start === 'number';

/**
 * The `{{else if}}` that is all of an inverse block, whose own position leaves
 * out the tag.
 */
export function elseIfOf(block) {
  const [first] = block?.type === 'GlimmerBlock' ? block.body : [];

  return first?.start < block?.start ? first : undefined;
}

/** The nodes right inside one, in the order they're written. */
function childrenOf(node) {
  const children = [];

  for (const [key, value] of Object.entries(node)) {
    if (
      NOT_CHILDREN.has(key) ||
      (node.type === 'GlimmerElementNode' && NOT_ELEMENT_CHILDREN.has(key))
    ) {
      continue;
    }

    for (const child of Array.isArray(value) ? value : [value]) {
      if (isNode(child) && child.end > child.start) {
        children.push(elseIfOf(child) ?? child);
      }
    }
  }

  return children.sort((a, b) => a.start - b.start || b.end - a.end);
}

function patternNames(pattern) {
  switch (pattern?.type) {
    case 'Identifier':
      return [pattern.name];
    case 'ObjectPattern':
      return pattern.properties.flatMap((property) =>
        patternNames(property.value ?? property.argument),
      );
    case 'ArrayPattern':
      return pattern.elements.flatMap(patternNames);
    case 'AssignmentPattern':
      return patternNames(pattern.left);
    case 'RestElement':
      return patternNames(pattern.argument);
    default:
      return [];
  }
}

/** The names a statement declares. */
export function declaredNames(statement) {
  if (statement.type === 'ExportDefaultDeclaration') {
    return ['default', ...patternNames(statement.declaration.id)];
  }

  const declaration = statement.declaration ?? statement;

  return declaration.type === 'VariableDeclaration'
    ? declaration.declarations.flatMap(({ id }) => patternNames(id))
    : patternNames(declaration.id);
}

/**
 * In a pattern, where a name of the code's can start: not in `args.size` or
 * `@size`, but in `...sizes`.
 */
export const NAME_START = String.raw`(?<![\w$@-]|(?<!\.\.)\.)`;

/**
 * Whether code has a name: on its own, or as a decorator, which starts a line.
 * Elsewhere, `@name` is an argument.
 */
export const isUsed = (name, code) =>
  new RegExp(
    `(${NAME_START}|(?<=^\\s*@))${RegExp.escape(name)}(?![\\w$=-])`,
    'm',
  ).test(code);

const blockParams = (node) =>
  (node.blockParams ?? []).map((param) => param.name ?? param);

/**
 * Calls back for every name `node` refers to, other than those it declares as
 * parameters: a component's tag, a path's first part, or an identifier.
 */
export function eachReference(node, callback, declared = new Set()) {
  const inside = (names) => new Set([...declared, ...names]);
  const visit = (child, names = declared) =>
    eachReference(child, callback, names);

  const refer = (name) => {
    if (!declared.has(name)) {
      callback(name, node);
    }
  };

  switch (node.type) {
    case 'Identifier':
      refer(node.name);
      break;
    case 'GlimmerPathExpression':
      if (node.head?.type === 'VarHead') {
        refer(node.head.name);
      }

      return;
    case 'GlimmerElementNode':
      refer(node.tag.split('.')[0]);

      for (const child of childrenOf(node)) {
        const isBlock = node.children.includes(child);

        visit(child, isBlock ? inside(blockParams(node)) : declared);
      }

      return;
    case 'GlimmerBlock':
      childrenOf(node).forEach((child) =>
        visit(child, inside(blockParams(node))),
      );

      return;
    case 'MemberExpression':
      visit(node.object);

      if (node.computed) {
        visit(node.property);
      }

      return;
    case 'Property':
    case 'PropertyDefinition':
    case 'MethodDefinition':
      if (node.computed) {
        visit(node.key);
      }

      [...(node.decorators ?? []), node.typeAnnotation, node.value]
        .filter(Boolean)
        .forEach((child) => visit(child));

      return;
    case 'TSPropertySignature':
      if (node.typeAnnotation) {
        visit(node.typeAnnotation);
      }

      return;
    case 'TSQualifiedName':
      visit(node.left);

      return;
    case 'ArrowFunctionExpression':
    case 'FunctionExpression':
    case 'FunctionDeclaration': {
      const names = inside(node.params.flatMap(patternNames));

      childrenOf(node).forEach((child) => visit(child, names));

      return;
    }
  }

  childrenOf(node).forEach((child) => visit(child));
}

/** Returned by a `replace` to leave a node out, with the space before it. */
export const REMOVE = Symbol('remove');

export class Module {
  #declarations = new Map();
  #imports = new Map();

  constructor(file) {
    this.file = file;
    this.source = fs.readFileSync(file, 'utf8');

    const tree = toTree(this.source, { filePath: file });

    if (tree.errors.length) {
      throw new Error(`${file}: ${tree.errors[0].message}`);
    }

    this.statements = tree.program.body;
    this.comments = tree.comments;

    for (const statement of this.statements) {
      if (statement.type === 'ImportDeclaration') {
        this.#readImport(statement);
      } else {
        for (const name of declaredNames(statement)) {
          this.#declarations.set(name, statement);
        }
      }
    }
  }

  #readImport({ source, specifiers, importKind }) {
    for (const specifier of specifiers) {
      this.#imports.set(specifier.local.name, {
        from: source.value,
        name:
          specifier.type === 'ImportNamespaceSpecifier'
            ? '*'
            : specifier.type === 'ImportDefaultSpecifier'
              ? 'default'
              : specifier.imported.name,
        isType: importKind === 'type' || specifier.importKind === 'type',
      });
    }
  }

  /** What this module imports under a name: `{ from, name, isType }`. */
  importOf(name) {
    return this.#imports.get(name);
  }

  /** The top-level statement that declares a name. */
  declarationOf(name) {
    return this.#declarations.get(name);
  }

  /** A top-level function. */
  functionOf(name) {
    const statement = this.declarationOf(name);
    const declaration = statement?.declaration ?? statement;

    return declaration?.type === 'FunctionDeclaration'
      ? declaration
      : undefined;
  }

  /** What a top-level `const` was set to. */
  valueOf(name) {
    const statement = this.declarationOf(name);
    const { declarations } = statement?.declaration ?? statement ?? {};

    return declarations?.find(({ id }) => id.name === name)?.init;
  }

  /** A node's code, as it is. */
  code({ start, end }) {
    return this.source.slice(start, end);
  }

  /**
   * A statement's code, as `print` returns it, with the comments right above
   * it. Those about what a story mirrors are for us.
   */
  withComments(statement, print) {
    const before = this.source.slice(0, statement.start);
    const comments = [];
    let end = statement.start;

    for (const comment of this.comments.toReversed()) {
      if (comment.end > end) {
        continue;
      }

      // A blank line sets a comment apart, and code before it on its line
      // makes it that line's.
      const lineStart = before.lastIndexOf('\n', comment.start - 1) + 1;

      if (
        !/^\s*?\n?[^\S\n]*$/.test(this.source.slice(comment.end, end)) ||
        before.slice(lineStart, comment.start).trim()
      ) {
        break;
      }

      comments.unshift(this.source.slice(comment.start, comment.end));
      end = comment.start;
    }

    if (
      comments.some((comment) =>
        /Carbon React|parity gap|upstream/i.test(comment),
      )
    ) {
      comments.length = 0;
    }

    return [...comments, print(statement)].join('\n');
  }

  /**
   * The code from `start` to `end`, with the nodes in between printed by
   * `print`.
   */
  splice(start, end, nodes, print) {
    let code = '';
    let position = start;

    for (const node of nodes) {
      // The parts of a shorthand property are the same code.
      if (node.start < position) {
        continue;
      }

      const printed = print(node);

      code += this.source.slice(position, node.start);
      code = printed === REMOVE ? code.trimEnd() : code + printed;
      position = node.end;
    }

    return code + this.source.slice(position, end);
  }

  /**
   * A node's code. `replace` returns the code of a node, `REMOVE`, or nothing
   * to keep the node and look inside it.
   */
  print(node, replace, parent) {
    return (
      replace(node, parent) ??
      this.splice(node.start, node.end, childrenOf(node), (child) =>
        this.print(child, replace, node),
      )
    );
  }
}
