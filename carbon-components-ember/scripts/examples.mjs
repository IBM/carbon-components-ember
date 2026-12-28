/**
 * Shortens the examples of a component's reference page: its stories often
 * share the data and components they define, which one listing is enough for.
 */

import { toTree } from 'ember-estree';

import { declaredNames } from './stackblitz/source.mjs';

// A shorter declaration reads better where it's used.
const LONG = 300;

const isImport = ({ type }) => type === 'ImportDeclaration';

/**
 * Whether the page has these names already, only ever for this code: with two
 * versions of one, such as each story's `args`, a reader couldn't tell which is
 * meant. Adds the code to `shown`.
 */
function isRepeat(names, code, shown) {
  const isShown = names.every(
    (name) => shown.get(name)?.size === 1 && shown.get(name).has(code),
  );

  for (const name of names) {
    shown.set(name, new Set(shown.get(name)).add(code));
  }

  return isShown;
}

/**
 * An example without the files and long declarations that the page has already,
 * and a comment that names them. `shown` is what it has: a `Map` of names to
 * their code, which this adds the example's to.
 */
export function withoutRepeats(example, shown) {
  const repeated = [];
  // The files it needs come after it, each after a comment with its path.
  const files = example.split(/\n\n(?=\/\/ app\/\S+\n)/).flatMap((file) => {
    const [header = '', name] = file.match(/^\/\/ (app\/\S+)\n/) ?? [];

    if (name && isRepeat([name], file, shown)) {
      repeated.push(name);

      return [];
    }

    const { body } = toTree(file, { filePath: 'example.gts' }).program;
    const dropped = [];
    let text = file;

    // From the end, so that the positions before it hold.
    for (const [i, statement] of [...body.entries()].reverse()) {
      const code = file.slice(statement.start, statement.end);
      const names = isImport(statement) ? [] : declaredNames(statement);

      if (
        !names.length ||
        !isRepeat(names, code, shown) ||
        code.length < LONG
      ) {
        continue;
      }

      // Its comment goes with it, but not one that ends the line before.
      const start = i ? file.indexOf('\n', body[i - 1].end) : header.length;

      text = text.slice(0, start) + text.slice(statement.end);
      dropped.unshift(...names);
    }

    repeated.push(...dropped);

    return [header + text.slice(header.length).trim()];
  });

  if (!repeated.length) {
    return example;
  }

  return [
    `// As in an example above: ${[...new Set(repeated)].join(', ')}.`,
    ...files,
  ].join('\n\n');
}
