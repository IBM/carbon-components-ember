/**
 * Writes `llms.txt` (https://llmstxt.org) into a built Storybook, for AI tools
 * that read the docs from the web: the agent skill's rules and its list of
 * components, each linking to its page in `llms/`. `llms-full.txt` holds all of
 * it in one file. Run skill-references.mjs first, which writes the pages.
 *
 * Usage: node scripts/llms.mjs [storybook-static]
 */

import fs from 'node:fs';
import path from 'node:path';

const storybook = process.argv[2] ?? 'storybook-static';
const skill = path.join(
  import.meta.dirname,
  '../skills/carbon-components-ember',
);
const read = (file) => fs.readFileSync(path.join(skill, file), 'utf-8');

const INTRO = `# carbon-components-ember

> IBM's Carbon Design System as Ember components, with the API of Carbon React.

An app with carbon-components-ember installed has this documentation for its own version, in \`node_modules/carbon-components-ember/skills/carbon-components-ember/\`: read it there rather than here.`;

// The rules, without the frontmatter, the heading and the paragraph that says
// which version the skill is for.
const rules = read('SKILL.md')
  .match(/^- \*\*[\s\S]*/m)?.[0]
  .trim()
  .replaceAll('references/', 'llms/')
  // A site has no page for a folder.
  .replace(/\[([^\]]+\/)\]\(\1\)/g, '`$1`');

if (!rules) {
  throw new Error('SKILL.md no longer has a list of rules');
}

// Its first paragraph describes the list, which is a section here.
const list = read('references/components.md').match(/^## [\s\S]*/m)?.[0];

if (!list) {
  throw new Error('references/components.md lists no components');
}

const pages = path.join(storybook, 'llms');

fs.rmSync(pages, { recursive: true, force: true });
fs.cpSync(path.join(skill, 'references'), pages, { recursive: true });

fs.writeFileSync(
  path.join(storybook, 'llms.txt'),
  [
    INTRO,
    rules,
    list.trim().replaceAll('](components/', '](llms/components/'),
    '',
  ].join('\n\n'),
);

const components = [...list.matchAll(/\]\((components\/[^)]+)\)/g)].map(
  ([, file]) =>
    read(`references/${file}`)
      .trim()
      // Links between the pages, from the one file.
      .replace(/\]\(([\w-]+\.md)/g, '](llms/components/$1'),
);

fs.writeFileSync(
  path.join(storybook, 'llms-full.txt'),
  [
    INTRO,
    rules,
    read('references/react-api.md').trim().replace('](comp', '](llms/comp'),
    ...components,
    '',
  ].join('\n\n'),
);

console.log(
  `Wrote llms.txt and llms-full.txt, with ${components.length} components, to ${storybook}`,
);
