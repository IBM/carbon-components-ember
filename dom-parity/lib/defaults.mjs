/**
 * Reads the default values of components' props: Carbon React's and Carbon for
 * IBM Products' from their ES builds, whose components destructure their props
 * with them, and what our components fall back to from their source.
 */

import fs from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';

import ts from 'typescript';

const require = createRequire(import.meta.url);

/**
 * A default as a `@default` tag writes it: `'lg'`, `5` or `true`. Nothing for
 * an empty string, which is as good as none, or for what isn't a plain value.
 */
export function formatDefault(value) {
  if (typeof value === 'string' && value !== '') {
    return value.includes("'") ? JSON.stringify(value) : `'${value}'`;
  }
  return typeof value === 'boolean' || Number.isFinite(value)
    ? String(value)
    : undefined;
}

const sources = new Map();

function parse(file) {
  if (!sources.has(file)) {
    sources.set(
      file,
      ts.createSourceFile(
        file,
        fs.readFileSync(file, 'utf-8'),
        ts.ScriptTarget.ESNext,
        true,
      ),
    );
  }
  return sources.get(file);
}

/** The ES module an import leads to. */
function moduleFile(from, specifier) {
  const [, name, rest] =
    /^(@carbon\/(?:react|ibm-products))(?:\/lib\/(.+))?$/.exec(specifier) ?? [];
  const base = name
    ? path.join(
        path.dirname(require.resolve(`${name}/package.json`)),
        'es',
        rest ?? 'index.js',
      )
    : path.resolve(path.dirname(from), specifier);
  return [base, `${base}.js`, path.join(base, 'index.js')].find(
    (file) => fs.existsSync(file) && fs.statSync(file).isFile(),
  );
}

/** Where a module's export is declared: its file, and its name in it. */
function exportedFrom(file, name) {
  // `export const defaults = …`
  if (declaration(file, name)) return { file, name };
  const star = [];
  for (const statement of parse(file).statements) {
    if (ts.isExportAssignment(statement) && name === 'default') {
      return ts.isIdentifier(statement.expression)
        ? declaredIn(file, statement.expression.text)
        : undefined;
    }
    if (!ts.isExportDeclaration(statement)) continue;
    const from = statement.moduleSpecifier?.text;
    const specifier =
      statement.exportClause && ts.isNamedExports(statement.exportClause)
        ? statement.exportClause.elements.find((e) => e.name.text === name)
        : undefined;
    if (specifier) {
      const local = (specifier.propertyName ?? specifier.name).text;
      return from ? follow(file, from, local) : declaredIn(file, local);
    }
    if (from && !statement.exportClause) star.push(from);
  }
  for (const from of star) {
    const found = follow(file, from, name);
    if (found) return found;
  }
}

function follow(file, specifier, name) {
  const module = moduleFile(file, specifier);
  return module && exportedFrom(module, name);
}

/** Where a name in a module is declared, which may be another module. */
function declaredIn(file, name) {
  for (const statement of parse(file).statements) {
    const clause = ts.isImportDeclaration(statement) && statement.importClause;
    if (!clause) continue;
    const from = statement.moduleSpecifier.text;
    if (clause.name?.text === name) return follow(file, from, 'default');
    const specifier =
      clause.namedBindings && ts.isNamedImports(clause.namedBindings)
        ? clause.namedBindings.elements.find((e) => e.name.text === name)
        : undefined;
    if (specifier) {
      const imported = (specifier.propertyName ?? specifier.name).text;
      return follow(file, from, imported);
    }
  }
  return { file, name };
}

/** What a module's top level declares under a name. */
function declaration(file, name) {
  for (const statement of parse(file).statements) {
    if (ts.isFunctionDeclaration(statement) && statement.name?.text === name) {
      return statement;
    }
    if (ts.isVariableStatement(statement)) {
      const variable = statement.declarationList.declarations.find(
        (d) => ts.isIdentifier(d.name) && d.name.text === name,
      );
      if (variable) return variable.initializer;
    }
  }
}

/** The function in `forwardRef(…)`, `memo(Component)` and the like. */
function componentFunction(file, node) {
  if (!node) return;
  if (ts.isFunctionLike(node)) return node;
  if (ts.isIdentifier(node)) {
    return componentFunction(file, declaration(file, node.text));
  }
  if (ts.isCallExpression(node)) {
    for (const argument of node.arguments) {
      const found = componentFunction(file, argument);
      if (found) return found;
    }
  }
}

/** The value of a literal, or of a constant that is one. */
function evaluate(file, node) {
  if (!node) return;
  if (ts.isStringLiteralLike(node)) return node.text;
  if (ts.isNumericLiteral(node)) return Number(node.text);
  if (node.kind === ts.SyntaxKind.TrueKeyword) return true;
  if (node.kind === ts.SyntaxKind.FalseKeyword) return false;
  if (ts.isIdentifier(node)) {
    const found = declaredIn(file, node.text);
    return found && evaluate(found.file, declaration(found.file, found.name));
  }
  // `defaults.size`
  if (ts.isPropertyAccessExpression(node) && ts.isIdentifier(node.expression)) {
    const found = declaredIn(file, node.expression.text);
    const object = found && declaration(found.file, found.name);
    return object && ts.isObjectLiteralExpression(object)
      ? evaluate(
          found.file,
          object.properties.find((p) => p.name?.getText() === node.name.text)
            ?.initializer,
        )
      : undefined;
  }
}

/**
 * The defaults of the props of the component `entry` exports as `name`, from
 * `({ size = 'lg' }) => …` or `(props) => { const { size = 'lg' } = props; …`.
 */
export function propDefaults(entry, name) {
  const defaults = new Map();
  const found = exportedFrom(entry, name);
  const component =
    found && componentFunction(found.file, declaration(found.file, found.name));
  const props = component?.parameters[0]?.name;
  if (!props) return defaults;
  const patterns = ts.isObjectBindingPattern(props)
    ? [props]
    : (component.body?.statements ?? [])
        .filter((statement) => ts.isVariableStatement(statement))
        .flatMap((statement) => [...statement.declarationList.declarations])
        .filter(
          (d) =>
            ts.isObjectBindingPattern(d.name) &&
            d.initializer?.getText() === props.text,
        )
        .map((d) => d.name);
  for (const { name, propertyName, initializer } of patterns.flatMap(
    (pattern) => [...pattern.elements],
  )) {
    const value = formatDefault(evaluate(found.file, initializer));
    if (value) defaults.set((propertyName ?? name).getText(), value);
  }
  return defaults;
}

// A plain value, or the English of a text (`this.defaultText('label')`).
const VALUE = String.raw`('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|\d[\d_.]*|true|false|\(?this\.\w*[tT]ext\(?\s*(?:'[\w-]+',?\s*\)|"[\w-]+"\)))`;

const FALLBACKS = [
  // `this.args.size ?? 'lg'`
  String.raw`\bthis\.args\.(\w+)\s*(?:\?\?|\|\|)\s*${VALUE}(?=\s*(?:[;,)}\]:]|$))`,
  // `(or @size "lg")` and `(if @size @size "lg")`
  String.raw`\bor\s+@(\w+)\s+${VALUE}(?=\s*[~)}])`,
  String.raw`\bif\s+@(\w+)\s+@\1\s+${VALUE}(?=\s*[~)}])`,
].map((pattern) => new RegExp(pattern, 'gm'));

// `const { size = 'lg' } = this.args;`
const DESTRUCTURED = /\bconst \{([^}]*)\} = this\.args;/g;
const DESTRUCTURED_VALUE = new RegExp(
  String.raw`(?:^|,)\s*(\w+)(?::\s*\w+)?\s*=\s*${VALUE}\s*(?=,|$)`,
  'g',
);

// `this.args.border !== false` and `(eq @border false)`: on unless turned off.
const ON_BY_DEFAULT =
  /\bthis\.args\.(\w+) [!=]== false\b|\((?:not-)?eq @(\w+) false\)/g;

/**
 * What a component's source falls back to for its arguments: a plain value,
 * or its English for a text one. There can be several.
 */
export function argFallbacks(source) {
  const fallbacks = new Map();
  const add = (arg, value) => {
    const key = /[tT]ext\(?\s*['"]([\w-]+)/.exec(value)?.[1];
    const literal = key
      ? new RegExp(
          String.raw`[{\s](?:'${key}'|${key}):\s*('(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")`,
        ).exec(source)?.[1]
      : value;
    if (!literal) return;
    const text = formatDefault(
      /^['"]/.test(literal)
        ? literal.slice(1, -1).replace(/\\(.)/g, '$1')
        : /^(true|false)$/.test(literal)
          ? literal === 'true'
          : Number(literal.replaceAll('_', '')),
    );
    if (text) fallbacks.set(arg, [...(fallbacks.get(arg) ?? []), text]);
  };
  for (const pattern of FALLBACKS) {
    for (const [, arg, value] of source.matchAll(pattern)) add(arg, value);
  }
  for (const [, names] of source.matchAll(DESTRUCTURED)) {
    for (const [, arg, value] of names.matchAll(DESTRUCTURED_VALUE)) {
      add(arg, value);
    }
  }
  for (const [, inCode, inTemplate] of source.matchAll(ON_BY_DEFAULT)) {
    add(inCode ?? inTemplate, 'true');
  }
  return fallbacks;
}
