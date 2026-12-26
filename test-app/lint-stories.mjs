/**
 * Fails when a story's StackBlitz project uses a name it doesn't declare or
 * import, which the build lets through. Its other type errors come from args
 * written as they are, without the types the story gives them.
 */

import { spawnSync } from 'node:child_process';

const { status, stdout, stderr } = spawnSync(
  'ember-tsc',
  ['--noEmit', '--pretty', 'false', '--project', 'tsconfig.stories.json'],
  { encoding: 'utf8', maxBuffer: Infinity },
);

// 1 and 2 are for type errors.
if (![0, 1, 2].includes(status)) {
  throw new Error(`ember-tsc failed: ${stderr}`);
}

// Cannot find name, no exported member, cannot find module, "did you mean".
const missing = stdout
  .split('\n')
  .filter((line) => /error TS(2304|2305|2307|2552|2724|18004):/.test(line));

if (missing.length) {
  console.error(missing.join('\n'));
  process.exit(1);
}
