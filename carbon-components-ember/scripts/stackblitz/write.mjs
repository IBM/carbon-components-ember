/**
 * Writes the StackBlitz project of every story to a folder of its own in
 * `test-app/stories`, whose `build:stories` checks that they build.
 *
 * Usage: node scripts/stackblitz/write.mjs
 */

import fs from 'node:fs';
import path from 'node:path';

import { resolveConfig } from 'vite';

import { appFiles, createProjects } from './project.mjs';

const root = path.resolve(import.meta.dirname, '../..');
const out = path.join(root, '../test-app/stories');

const projectsOf = createProjects(
  await resolveConfig({ configFile: false, root }, 'build'),
);

fs.rmSync(out, { recursive: true, force: true });

for (const stories of fs.globSync('src/**/*.stories.gts', { cwd: root })) {
  const projects = await projectsOf(path.join(root, stories));

  for (const { files } of Object.values(projects)) {
    const { name } = JSON.parse(files['package.json']);

    for (const [file, contents] of Object.entries({
      ...appFiles(),
      ...files,
    })) {
      const target = path.join(out, name, file);

      fs.mkdirSync(path.dirname(target), { recursive: true });
      fs.writeFileSync(target, contents);
    }
  }
}

// Sass, which Vite keeps running for the next stylesheet, holds the process.
process.exit();
