import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { test } from 'node:test';

import { searchIcons, searchTokens } from './search.mjs';
import {
  DOCS_URL,
  installedAddon,
  instructions,
  manifestProvider,
  releaseUrl,
  resolveManifests,
} from './server.mjs';

const fixtures = path.join(import.meta.dirname, 'fixtures');

test('finds the installed carbon-components-ember above a directory', async (t) => {
  const project = await fs.mkdtemp(path.join(os.tmpdir(), 'cce-mcp-'));
  t.after(() => fs.rm(project, { recursive: true }));
  const addon = path.join(project, 'node_modules', 'carbon-components-ember');
  await fs.mkdir(addon, { recursive: true });
  await fs.writeFile(
    path.join(addon, 'package.json'),
    JSON.stringify({ version: '3.1.0' }),
  );
  const nested = path.join(project, 'app', 'components');
  await fs.mkdir(nested, { recursive: true });

  assert.deepEqual(await installedAddon(nested), {
    root: addon,
    version: '3.1.0',
  });
});

test("sends the installed version's skill as instructions", async (t) => {
  const root = await fs.mkdtemp(path.join(os.tmpdir(), 'cce-mcp-'));
  t.after(() => fs.rm(root, { recursive: true }));

  assert.match(await instructions({ root }), /Carbon Design System as Ember/);

  const skill = path.join(root, 'skills', 'carbon-components-ember');
  await fs.mkdir(skill, { recursive: true });
  await fs.writeFile(
    path.join(skill, 'SKILL.md'),
    '---\nname: carbon-components-ember\ndescription: Use it.\n---\n\n# Use it\n\nSee [the list](references/components.md), [this](#use-it) and [Carbon](https://carbondesignsystem.com).\n',
  );
  assert.equal(
    await instructions({ root }),
    `# Use it\n\nSee [the list](${path.join(skill, 'references/components.md')}), [this](#use-it) and [Carbon](https://carbondesignsystem.com).\n`,
  );
});

test("reads the addon's own skill", async () => {
  const root = path.join(import.meta.dirname, '..', 'carbon-components-ember');
  const text = await instructions({ root });

  assert.match(text, /^# carbon-components-ember\n/);
  assert.ok(
    text.includes(
      path.join(
        root,
        'skills/carbon-components-ember/references/components.md',
      ),
    ),
  );
  // The folder of component pages too, so an agent can open one by name.
  assert.ok(
    text.includes(
      `](${path.join(root, 'skills/carbon-components-ember/references/components/')})`,
    ),
  );
});

test("serves a release's docs when they're published, else main's", async (t) => {
  t.mock.method(console, 'error', () => {});
  const published = new Set();
  t.mock.method(globalThis, 'fetch', async (url) => {
    return new Response(null, {
      status: published.has(String(url)) ? 200 : 404,
    });
  });

  assert.deepEqual(await resolveManifests({ release: '3.1.0' }), {
    location: `${DOCS_URL}/main`,
    label: 'carbon-components-ember (main)',
  });

  published.add(`${releaseUrl('3.1.0')}/manifests/components.json`);
  assert.deepEqual(await resolveManifests({ release: '3.1.0' }), {
    location: `${DOCS_URL}/v3.1.0-carbon-components-ember`,
    label: 'carbon-components-ember 3.1.0',
  });

  assert.deepEqual(
    await resolveManifests({ manifests: 'http://localhost:6006' }),
    { location: 'http://localhost:6006', label: 'carbon-components-ember' },
  );
});

test('reads each manifest once', async () => {
  const provide = manifestProvider(fixtures);
  const first = provide(undefined, './manifests/components.json');

  assert.equal(provide(undefined, './manifests/components.json'), first);
  assert.match(await first, /"components-button"/);
  await assert.rejects(provide(undefined, './manifests/docs.json'));
});

const fixture = async (name) =>
  JSON.parse(
    await fs.readFile(path.join(fixtures, 'manifests', `${name}.json`)),
  );

test('finds icons by name, alias and category, deprecated ones last', async () => {
  const { icons } = await fixture('icons');
  const names = (query) => searchIcons(icons, query).map(({ name }) => name);

  assert.deepEqual(names('wastebin'), ['TrashCan']);
  // In a name, before in an alias.
  assert.deepEqual(names('trash icon'), ['TrashCan', 'MappingClear']);
  assert.deepEqual(names('Warnings'), ['Warning', 'WarningAlt']);
  assert.deepEqual(names('4k'), ['_4K']);
  assert.deepEqual(names('twitter logo'), ['LogoX', 'LogoTwitter']);
  // Small words count when they're in a name, and two can be one there.
  assert.equal(names('zoom in')[0], 'ZoomIn');
  assert.equal(names('log in')[0], 'Login');
  assert.deepEqual(names('nothing like it'), []);
});

test('finds tokens by name, description and value', async () => {
  const tokens = await fixture('tokens');
  const names = (query) =>
    searchTokens(tokens, query).map((token) => token.class ?? token.property);

  assert.equal(names('error text')[0], '--cds-text-error');
  assert.equal(names('primary text color')[0], '--cds-text-primary');
  assert.equal(names('card background')[0], '--cds-layer');
  // 16px is 1rem: a space, or a font size.
  assert.deepEqual(names('16px'), ['--cds-spacing-05', 'cds--type-body-02']);
  assert.equal(names('16px padding')[0], '--cds-spacing-05');
  assert.deepEqual(names('.75rem'), ['--cds-spacing-04']);
  assert.deepEqual(names('rgba(0,0,0,0.6)'), ['--cds-overlay']);
  assert.equal(names('text on color')[0], '--cds-text-on-color');
  // A color in any theme, long or short.
  assert.deepEqual(names('#0F62FE'), ['--cds-interactive']);
  assert.ok(names('#fff').includes('--cds-layer-01'));
  assert.deepEqual(names('#dc2626'), []);
  // Type styles come before the tokens for highlighting code.
  assert.deepEqual(names('heading'), [
    'cds--type-heading-03',
    'cds--type-fluid-heading-03',
    '--cds-syntax-heading',
  ]);
});

function connect(...args) {
  const child = spawn(
    process.execPath,
    [path.join(import.meta.dirname, 'bin.mjs'), ...args],
    { stdio: ['pipe', 'pipe', 'inherit'] },
  );
  const pending = new Map();
  let buffer = '';
  let id = 0;

  child.stdout.on('data', (data) => {
    buffer += data;
    let end;
    while ((end = buffer.indexOf('\n')) >= 0) {
      const line = buffer.slice(0, end);
      buffer = buffer.slice(end + 1);
      if (line.trim()) {
        const message = JSON.parse(line);
        pending.get(message.id)?.(message);
      }
    }
  });

  const send = (message) =>
    child.stdin.write(`${JSON.stringify({ jsonrpc: '2.0', ...message })}\n`);

  return {
    request: (method, params) =>
      new Promise((resolve) => {
        pending.set(++id, resolve);
        send({ id, method, params });
      }),
    notify: (method) => send({ method }),
    close: () => child.kill(),
  };
}

test('serves the docs and search tools over stdio', async (t) => {
  const client = connect('--manifests', fixtures);
  t.after(() => client.close());

  const { result: init } = await client.request('initialize', {
    protocolVersion: '2025-06-18',
    capabilities: {},
    clientInfo: { name: 'test', version: '0' },
  });
  assert.equal(init.serverInfo.name, 'carbon-components-ember-mcp');
  assert.match(init.instructions, /docs for carbon-components-ember/);
  assert.ok(
    init.instructions.includes(
      await instructions(await installedAddon(process.cwd())),
    ),
  );
  client.notify('notifications/initialized');

  const { result: tools } = await client.request('tools/list', {});
  assert.deepEqual(
    tools.tools.map((tool) => tool.name),
    [
      'docs-list',
      'docs-show',
      'docs-show-story',
      'icons-search',
      'tokens-search',
    ],
  );

  const { result: list } = await client.request('tools/call', {
    name: 'docs-list',
    arguments: {},
  });
  assert.match(list.content[0].text, /Button \(components-button\)/);

  const { result: show } = await client.request('tools/call', {
    name: 'docs-show',
    arguments: { id: 'components-button' },
  });
  assert.match(show.content[0].text, /import \{ Button \} from/);
  assert.match(show.content[0].text, /@kind/);

  const { result: icons } = await client.request('tools/call', {
    name: 'icons-search',
    arguments: { query: 'trash', limit: 1 },
  });
  assert.match(
    icons.content[0].text,
    /`import TrashCan from 'carbon-components-ember\/components\/icons\/trash-can';`/,
  );
  assert.match(icons.content[0].text, /\n\n1 more: /);

  const { result: tokens } = await client.request('tools/call', {
    name: 'tokens-search',
    arguments: { query: 'layer background' },
  });
  assert.match(tokens.content[0].text, /`var\(--cds-layer\)`/);
  assert.match(tokens.content[0].text, /g100 #262626/);

  const { result: none } = await client.request('tools/call', {
    name: 'tokens-search',
    arguments: { query: 'zebra' },
  });
  assert.match(none.content[0].text, /^No tokens match "zebra"/);
});

test("says so when a release's docs have nothing to search", async (t) => {
  const docs = await fs.mkdtemp(path.join(os.tmpdir(), 'cce-mcp-'));
  t.after(() => fs.rm(docs, { recursive: true }));
  const client = connect('--manifests', docs);
  t.after(() => client.close());
  await client.request('initialize', {
    protocolVersion: '2025-06-18',
    capabilities: {},
    clientInfo: { name: 'test', version: '0' },
  });
  client.notify('notifications/initialized');

  const { result } = await client.request('tools/call', {
    name: 'icons-search',
    arguments: { query: 'trash' },
  });
  assert.equal(result.isError, true);
  assert.match(result.content[0].text, /declarations\/components\/icons/);
});

test('publishes the files the server reads', () => {
  // npm 12 keys the result by package name; older versions return an array.
  const [{ files }] = Object.values(
    JSON.parse(
      execFileSync('npm', ['pack', '--dry-run', '--json'], {
        cwd: import.meta.dirname,
        encoding: 'utf-8',
        // Windows runs npm.cmd, which needs a shell.
        shell: process.platform === 'win32',
      }),
    ),
  );
  const packed = files.map((file) => file.path);
  for (const file of ['bin.mjs', 'search.mjs', 'server.mjs']) {
    assert.ok(packed.includes(file), `${file} isn't published`);
  }
});
