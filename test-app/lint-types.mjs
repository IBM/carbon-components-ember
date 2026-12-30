/**
 * Type-checks the app, and the addon's published declarations with it, which
 * `skipLibCheck` would skip: an app shows a broken type there as `any`. It
 * skips the errors in other packages' declarations.
 */

import { spawnSync } from 'node:child_process';

const { status, stdout, stderr } = spawnSync(
  'ember-tsc',
  ['--noEmit', '--pretty', 'false', '--skipLibCheck', 'false'],
  { encoding: 'utf8', maxBuffer: Infinity },
);

// 1 and 2 are for type errors.
if (![0, 1, 2].includes(status)) {
  throw new Error(`ember-tsc failed: ${stderr}`);
}

const found = stdout.split('\n').filter((line) => /error TS\d+:/.test(line));

// A crash exits with 1 too.
if (status && !found.length) {
  throw new Error(`ember-tsc failed: ${stderr}${stdout}`);
}

const errors = found.filter(
  (line) =>
    !line.includes('node_modules/') ||
    line.includes('/carbon-components-ember/declarations/'),
);

if (errors.length) {
  console.error(errors.join('\n'));
  process.exit(1);
}
