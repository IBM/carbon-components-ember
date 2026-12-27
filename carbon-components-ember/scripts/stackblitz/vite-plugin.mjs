/**
 * Gives every story's docs an "Open in StackBlitz" button, as Carbon React's
 * Storybook does. A stories module gets lines at its end that add the button to
 * each story, whose project loads on a click, and that tell which args each
 * story reads.
 */

import path from 'node:path';

import { appFiles, createProjects } from './project.mjs';
import { Module } from './source.mjs';
import { readArgsOf, readDocsStories, readStories } from './story-app.mjs';

const root = path.resolve(import.meta.dirname, '../..');
const src = path.join(root, 'src');
const STORIES = '.stories.gts';

// Without the file's extension, which would have Storybook and Ember transform
// these modules too.
const PREFIX = 'virtual:stackblitz/';
const APP = `${PREFIX}app`;

export function stackBlitz() {
  let projectsOf;

  return {
    name: 'carbon:stackblitz',
    enforce: 'post',

    configResolved(config) {
      projectsOf = createProjects(config);
    },

    resolveId: (id) => (id.startsWith(PREFIX) ? `\0${id}` : undefined),

    async load(id) {
      if (!id.startsWith(`\0${PREFIX}`)) {
        return undefined;
      }

      if (id === `\0${APP}`) {
        return `export default ${JSON.stringify(appFiles())};`;
      }

      const file = path.join(src, id.slice(PREFIX.length + 1) + STORIES);

      return `export default ${JSON.stringify(await projectsOf(file))};`;
    },

    // Any edit can change a project: to a fixture, or the stories.
    hotUpdate({ timestamp }) {
      const { moduleGraph } = this.environment;

      for (const [id, module] of moduleGraph.idToModuleMap) {
        if (id.startsWith(`\0${PREFIX}`)) {
          moduleGraph.invalidateModule(module, new Set(), timestamp, true);
        }
      }
    },

    transform(code, id) {
      const [file] = id.split('?');

      if (!file.startsWith(src) || !file.endsWith(STORIES)) {
        return undefined;
      }

      const page = path
        .relative(src, file)
        .slice(0, -STORIES.length)
        .replaceAll(path.sep, '/');
      const module = new Module(file);
      const args = [...readStories(module)].map(([name, objects]) => [
        name,
        readArgsOf(module, objects),
      ]);
      const listOf = (stories) => [...stories.keys()].join(', ');

      return {
        code: `${code}
import { tellReadArgs } from '#storybook/controls.ts';
import { addStackBlitz } from '#storybook/stackblitz.ts';
tellReadArgs(
  { ${listOf(readStories(module))} },
  ${JSON.stringify(Object.fromEntries(args))},
);
addStackBlitz(
  { ${listOf(readDocsStories(module))} },
  () => Promise.all([import('${APP}'), import('${PREFIX}${page}')]),
);
`,
        map: null,
      };
    },
  };
}
