/**
 * Reads the addon's components and their signatures from its declarations,
 * for the comparisons with Carbon React's props and AI Chat's elements.
 */

import fs from 'node:fs';
import path from 'node:path';

import ts from 'typescript';

import { argFallbacks } from './defaults.mjs';

/** A TypeScript program whose only root file, `entry`, is `source`. */
export function createProgram(entry, source) {
  const options = {
    strict: true,
    noEmit: true,
    skipLibCheck: true,
    // As the addon's own build resolves its extensionless imports.
    module: ts.ModuleKind.ESNext,
    moduleResolution: ts.ModuleResolutionKind.Bundler,
    target: ts.ScriptTarget.ES2022,
    jsx: ts.JsxEmit.ReactJSX,
    types: [],
  };
  const host = ts.createCompilerHost(options);
  const { readFile, fileExists } = host;
  host.readFile = (file) =>
    file === entry ? source : readFile.call(host, file);
  host.fileExists = (file) => file === entry || fileExists.call(host, file);
  return ts.createProgram([entry], options, host);
}

/** The components a declarations directory's barrel exports, by name. */
export function emberComponents(declarations, barrelName = 'components') {
  const barrel = fs.readFileSync(
    path.join(declarations, `${barrelName}.d.ts`),
    'utf-8',
  );
  const components = new Map();
  for (const [, name, from] of barrel.matchAll(
    /export \{ default as (\w+)(?:, [^}]*)? \} from '\.\/(.+?)(?:\.gts|\.ts)?';/g,
  )) {
    components.set(name, path.join(declarations, `${from}.d.ts`));
  }
  return components;
}

/** A prop or argument's type: its kind, and its values if they're fixed. */
export function describe(type) {
  const parts = (type.isUnion() ? type.types : [type]).filter(
    (part) => !(part.flags & (ts.TypeFlags.Undefined | ts.TypeFlags.Null)),
  );
  const every = (flag) => parts.every((part) => part.flags & flag);
  if (parts.length && parts.every((part) => part.isStringLiteral())) {
    return { kind: 'string', values: parts.map((part) => part.value).sort() };
  }
  if (every(ts.TypeFlags.BooleanLike)) return { kind: 'boolean' };
  if (every(ts.TypeFlags.StringLike)) return { kind: 'string' };
  if (every(ts.TypeFlags.NumberLike)) return { kind: 'number' };
  // A tag name or a component, like React's `as`.
  if (parts.some((part) => part.flags & ts.TypeFlags.StringLike)) {
    return { kind: 'other' };
  }
  if (parts.some((part) => part.getCallSignatures().length)) {
    return { kind: 'function' };
  }
  return { kind: 'other' };
}

/**
 * The arguments a parent binds when it yields a component, as
 * `WithBoundArgs<typeof Component, 'a' | 'b'>`, by the component's file.
 */
export function boundArgs(program, checker, declarations) {
  const bound = new Map();
  const visit = (node) => {
    if (
      ts.isTypeReferenceNode(node) &&
      ts.isIdentifier(node.typeName) &&
      node.typeName.text === 'WithBoundArgs' &&
      node.typeArguments?.length === 2 &&
      ts.isTypeQueryNode(node.typeArguments[0])
    ) {
      const [component, names] = node.typeArguments;
      let symbol = checker.getSymbolAtLocation(component.exprName);
      if (symbol && symbol.flags & ts.SymbolFlags.Alias) {
        symbol = checker.getAliasedSymbol(symbol);
      }
      const file = symbol?.declarations?.[0]?.getSourceFile().fileName;
      if (file) {
        const args = bound.get(file) ?? new Set();
        for (const type of ts.isUnionTypeNode(names) ? names.types : [names]) {
          if (ts.isLiteralTypeNode(type) && ts.isStringLiteral(type.literal)) {
            args.add(type.literal.text);
          }
        }
        bound.set(file, args);
      }
    }
    ts.forEachChild(node, visit);
  };
  for (const file of program.getSourceFiles()) {
    if (file.fileName.startsWith(declarations)) visit(file);
  }
  return bound;
}

/** The text of an argument's `@default` tag. */
const documentedDefault = (arg) =>
  ts
    .displayPartsToString(
      arg.getJsDocTags().find((tag) => tag.name === 'default')?.text,
    )
    .trim() || undefined;

/**
 * What a component falls back to for its arguments, read from the file in
 * `sources` that ember-tsc emitted its declaration `file` for.
 */
export function sourceFallbacks(sources, declarations, file) {
  const source =
    sources &&
    path.join(
      sources,
      path.relative(declarations, file).replace(/\.d\.ts$/, '.gts'),
    );
  return source && fs.existsSync(source)
    ? argFallbacks(fs.readFileSync(source, 'utf-8'))
    : new Map();
}

/** The `<Name>Signature` a component's module exports. */
export function signatureOf(checker, module, name) {
  const signatures = checker
    .getExportsOfModule(module)
    .filter((symbol) => symbol.name.endsWith('Signature'));
  return (
    signatures.find((symbol) => symbol.name === `${name}Signature`) ??
    signatures[0]
  );
}

/**
 * The arguments of every component of the barrels, those without an upstream
 * counterpart included, and what each falls back to. `barrels` has the prefix
 * of each one's names.
 */
export function readOwnTypes({ declarations, sources, barrels }) {
  declarations = path.resolve(declarations);
  const files = new Map(
    Object.entries(barrels).flatMap(([barrel, prefix]) =>
      [...emberComponents(declarations, barrel)].map(([name, file]) => [
        `${prefix}${name}`,
        { name, file },
      ]),
    ),
  );
  const entry = path.join(import.meta.dirname, '__own-types__.ts');
  const program = createProgram(
    entry,
    [...files.values()]
      .map(({ file }) => `import '${file.replace(/\.d\.ts$/, '.js')}';`)
      .join('\n'),
  );
  const checker = program.getTypeChecker();
  const fallbacksIn = memoize((file) =>
    sourceFallbacks(sources, declarations, file),
  );
  return new Map(
    [...files].map(([key, { name, file }]) => {
      const signature = signatureOf(
        checker,
        checker.getSymbolAtLocation(program.getSourceFile(file)),
        name,
      );
      // An argument several components share, as the charts do, may have its
      // fallback in the file that declares it.
      const shared = members(checker, signature, 'Args').flatMap((arg) =>
        (arg.declarations ?? []).flatMap((declaration) => {
          const values = fallbacksIn(declaration.getSourceFile().fileName);
          return values.has(arg.name) ? [[arg.name, values.get(arg.name)]] : [];
        }),
      );
      return [
        key,
        {
          ...signatureTypes(checker, signature),
          fallbacks: new Map([...shared, ...fallbacksIn(file)]),
        },
      ];
    }),
  );
}

function memoize(read) {
  const results = new Map();
  return (key) => {
    if (!results.has(key)) results.set(key, read(key));
    return results.get(key);
  };
}

function members(checker, signature, key) {
  const type = signature && checker.getDeclaredTypeOfSymbol(signature);
  const member = type?.getProperty(key);
  return member
    ? checker.getPropertiesOfType(checker.getTypeOfSymbol(member))
    : [];
}

export const isOptional = (symbol) =>
  Boolean(symbol.flags & ts.SymbolFlags.Optional);

/** The arguments and blocks a component's `<Name>Signature` declares. */
export function signatureTypes(checker, signature) {
  return {
    args: new Map(
      members(checker, signature, 'Args').map((arg) => [
        arg.name,
        {
          ...describe(checker.getTypeOfSymbol(arg)),
          default: documentedDefault(arg),
          optional: isOptional(arg),
        },
      ]),
    ),
    blocks: new Set(
      members(checker, signature, 'Blocks').map((block) => block.name),
    ),
  };
}
