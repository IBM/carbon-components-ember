import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { after, test } from 'node:test';

import * as prettier from 'prettier';

import { Module } from './source.mjs';
import {
  readArgsOf,
  readDocsStories,
  readStories,
  storyApp,
} from './story-app.mjs';

const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'stackblitz-'));

after(() => fs.rmSync(folder, { recursive: true }));

let count = 0;

function read(stories) {
  const file = path.join(folder, `${(count += 1)}.stories.gts`);

  fs.writeFileSync(file, stories);

  return new Module(file);
}

/** The app for the story called `Story` of a stories file. */
const storyOf = (module) =>
  storyApp(module, readStories(module).get('Story'), () => {
    throw new Error('it loads no other module');
  });

async function appOf(stories) {
  const { code } = storyOf(read(stories));

  return prettier.format(code, {
    parser: 'ember-template-tag',
    plugins: ['prettier-plugin-ember-template-tag'],
    singleQuote: true,
    templateSingleQuote: false,
  });
}

test("a component's args, without a render", async () => {
  assert.equal(
    await appOf(`
      import { fn } from 'storybook/test';
      import Tag from './tag.gts';

      const meta = preview.meta({
        title: 'Components/Tag',
        component: Tag,
        args: { size: 'md', filter: false, text: 'Tag', onClose: fn() },
      });

      export const Default = meta.story({ args: { text: 'Default' } });
      export const Story = Default.extend({
        args: { filter: true, size: undefined },
      });
    `),
    `const onClose = (...values: unknown[]) => console.log('onClose', ...values);

<template>
  <Tag @filter={{true}} @text="Default" @onClose={{onClose}} />
</template>
`,
  );
});

test('args go where a template uses them', async () => {
  assert.equal(
    await appOf(`
      const meta = preview.meta({ title: 'Components/Tag' });

      export const Story = meta.story({
        args: { size: 'lg', disabled: false, items: ['One', 'Two'], label: 'A "tag"' },
        render: (args) => <template>
          <Tag
            class={{if args.disabled "is-off" "is-on"}}
            @size={{args.size}}
            @type={{args.type}}
            @disabled={{args.disabled}}
            @label={{args.label}}
          >
            {{#if args.disabled}}Off{{else}}{{args.size}}{{/if}}
            {{#each args.items as |item|}}{{item}}{{/each}}
          </Tag>
        </template>,
      });
    `),
    `const items = ['One', 'Two'];

<template>
  <Tag class="is-on" @size="lg" @disabled={{false}} @label='A "tag"'>
    lg
    {{#each items as |item|}}{{item}}{{/each}}
  </Tag>
</template>
`,
  );
});

test('of blocks, those the args show', async () => {
  assert.equal(
    await appOf(`
      const meta = preview.meta({ title: 'Components/Tag' });

      export const Story = meta.story({
        args: { kind: 'none', size: 'lg' },
        render: (args) => <template>
          {{#if (eq args.kind "a")}}A{{else if (eq args.kind "b")}}B{{/if}}
          {{#if (eq args.kind "a")}}A{{else if (eq args.kind "none")}}None{{/if}}
          {{#if (eq args.kind "a")}}A{{else if (isLarge)}}{{args.size}}{{/if}}
          {{#if (isLarge)}}Large{{else if (eq args.kind "none")}}{{args.size}}{{/if}}
          {{#if (isLarge)}}Large{{else if (eq args.kind "a")}}{{args.size}}{{/if}}
        </template>,
      });
    `),
    `<template>
  None
  {{#if (isLarge)}}lg{{/if}}
  {{#if (isLarge)}}Large{{else}}lg{{/if}}
  {{#if (isLarge)}}Large{{/if}}
</template>
`,
  );
});

test('and where JavaScript does', async () => {
  assert.equal(
    await appOf(`
      const meta = preview.type<{ args: StoryArgs }>().meta({
        title: 'Components/Tag',
      });

      export const Story = meta.story({
        args: { size: 'lg', locked: false },
        render: (args) => {
          const size = (args.size ?? 'md').toUpperCase();
          const close = () => {
            if (args.locked) {
              return;
            }

            args.onClose?.();
            remove(args.locked ? 'locked' : args.size, args.type);
          };

          return <template><Tag {{on "click" close}}>{{size}}</Tag></template>;
        },
      });
    `),
    `const size = 'lg'.toUpperCase();
const close = () => {
  remove('lg', undefined);
};

<template>
  <Tag {{on "click" close}}>{{size}}</Tag>
</template>
`,
  );
});

test('an arg whose name is taken stays in an object', async () => {
  assert.equal(
    await appOf(`
      const meta = preview.meta({ title: 'Components/Tag' });

      export const Story = meta.story({
        args: { onChange: () => {}, size: 'lg' },
        render: (args) => {
          const onChange = (event) => args.onChange(event.target.value);

          return <template>
            <Tag @size={{args.size}} @onChange={{onChange}} />
          </template>;
        },
      });
    `),
    `const args = { onChange: () => {} };

const onChange = (event) => args.onChange(event.target.value);

<template><Tag @size="lg" @onChange={{onChange}} /></template>
`,
  );
});

test("the story's decorators go inside the page's", async () => {
  assert.equal(
    await appOf(`
      const inside = (RenderStory, context) => <template>
        <div class={{context.parameters.side}}><RenderStory /></div>
      </template>;

      const meta = preview.meta({
        title: 'Components/Tag',
        decorators: [(RenderStory) => <template><main><RenderStory /></main></template>],
      });

      export const Story = meta.story({
        decorators: [inside],
        parameters: { side: 'left' },
        render: () => <template><Tag /></template>,
      });
    `),
    `<template>
  <main>
    <div class="left"><Tag /></div>
  </main>
</template>
`,
  );
});

test('only the declarations that a story needs', async () => {
  assert.equal(
    await appOf(`
      const UNUSED = 1;
      const COUNTS = [2];
      // How many there are.
      const total = () => Math.max(...COUNTS);

      const meta = preview.meta({ title: 'Components/Tag' });

      export const Other = meta.story({ args: { count: UNUSED } });
      export const Story = meta.story({
        render: () => <template>{{(total)}}</template>,
      });
    `),
    `const COUNTS = [2];

// How many there are.
const total = () => Math.max(...COUNTS);

<template>{{(total)}}</template>
`,
  );
});

test('the whitespace around what args fill in', async () => {
  assert.equal(
    await appOf(`
      const meta = preview.meta({ title: 'Components/Tag' });

      export const Story = meta.story({
        args: { text: 'Text', isOff: false, isOn: true },
        render: (args) => <template>
          <b>
            {{~args.text~}}
          </b>
          <b>{{item.label~}}
          </b>
          <b>a{{#if args.isOn}} b{{/if}}</b>
          <b>a{{#if args.isOff}} b{{/if}}c</b>
          <b>
            {{~#if args.isOff}}b{{/if~}}
          </b>
          <b>a {{~args.unset}} c</b>
          <b>a {{args.unset~}} c</b>
          <b>a {{#if args.isOff}} b {{~else~}} d {{/if}} c</b>
        </template>,
      });
    `),
    `<template>
  <b>Text</b>
  <b>{{item.label~}}
  </b>
  <b>a b</b>
  <b>ac</b>
  <b></b>
  <b>a c</b>
  <b>a c</b>
  <b>a d c</b>
</template>
`,
  );
});

test("a render without args keeps its code's properties", async () => {
  assert.equal(
    await appOf(`
      const meta = preview.meta({ title: 'Components/Tag', args: { size: 'lg' } });

      export const Story = meta.story({
        render: () => {
          const rows = [...ROWS].sort();
          const size = measure().size;

          return <template><Tag @rows={{rows}} @size={{size}} /></template>;
        },
      });
    `),
    `const rows = [...ROWS].sort();
const size = measure().size;

<template><Tag @rows={{rows}} @size={{size}} /></template>
`,
  );
});

test('a render that returns a component', async () => {
  assert.equal(
    await appOf(`
      const renderSize = (size) => (args) => <template>{{size}}{{args.text}}</template>;
      const meta = preview.meta({ title: 'Components/Tag', args: { text: 'Text' } });

      export const Story = meta.story({ render: renderSize('lg') });
    `),
    `const renderSize = (size) => (args) => <template>
  {{size}}{{args.text}}
</template>;

const args = { text: 'Text' };

const Story = renderSize('lg')(args);

<template><Story /></template>
`,
  );
});

test('spies log under the name they have', async () => {
  assert.equal(
    await appOf(`
      import { fn as spy } from 'storybook/test';

      const press = (onPress = spy()) => onPress;
      const meta = preview.meta({
        title: 'Components/Tag',
        args: { actions: [{ onClick: spy() }, spy()] },
      });

      export const Story = meta.story({
        render: (args) => <template><Tag @actions={{args.actions}} @press={{press}} /></template>,
      });
    `),
    `const press = (
  onPress = (...values: unknown[]) => console.log('onPress', ...values),
) => onPress;

const actions = [
  { onClick: (...values: unknown[]) => console.log('onClick', ...values) },
  (...values: unknown[]) => console.log('actions', ...values),
];

<template><Tag @actions={{actions}} @press={{press}} /></template>
`,
  );
});

test("the page's parameters, under the story's own", () => {
  const module = read(`
    const meta = preview.meta({
      title: 'Components/Tag',
      parameters: { layout: 'fullscreen' },
    });

    export const Story = meta.story({
      parameters: { docs: {} },
      render: () => <template><Tag /></template>,
    });
  `);

  assert.equal(storyOf(module).layout, 'fullscreen');
});

test("stories that aren't on the docs page", () => {
  const stories = read(`
    const HIDDEN = ['!autodocs'];
    const meta = preview.meta({ title: 'Components/Tag', tags: ['!autodocs'] });
    const Base = meta.story({ tags: ['autodocs'] });

    export const Hidden = meta.story({});
    export const Shown = Base.extend({});
    export const HiddenToo = Base.extend({ tags: HIDDEN });
  `);

  assert.deepEqual(
    [...readStories(stories).keys()],
    ['Hidden', 'Shown', 'HiddenToo'],
  );
  assert.deepEqual([...readDocsStories(stories).keys()], ['Shown']);
});

test("what it can't read fails", async () => {
  await assert.rejects(
    appOf(`
      const meta = preview.meta({ title: 'Components/Tag' });

      export const Story = meta.story({ ...shared });
    `),
    /can't read shared/,
  );
  await assert.rejects(
    appOf(`
      const meta = preview.meta({
        title: 'Components/Tag',
        argTypes: { icon: { mapping: icons() } },
        args: { icon: 'Add' },
      });

      export const Story = meta.story({
        render: (args) => <template><Tag @icon={{args.icon}} /></template>,
      });
    `),
    /can't look up Add in icons\(\)/,
  );
});

test('an arg that argTypes map to a value', async () => {
  assert.equal(
    await appOf(`
      const ICONS = { Add: AddIcon };
      const ICON = { icon: { control: 'select', mapping: ICONS } };
      const meta = preview.meta({
        title: 'Components/Tag',
        argTypes: { ...ICON },
        args: { icon: 'Add', size: 1 },
      });

      export const Story = meta.story({
        argTypes: { icon: { control: 'radio' }, size: { mapping: { 1: 'lg' } } },
        render: (args) => <template><Tag @icon={{args.icon}} @size={{args.size}} /></template>,
      });
    `),
    '<template><Tag @icon={{AddIcon}} @size="lg" /></template>\n',
  );
});

test('the args a story reads', () => {
  const module = read(`
    import { withLayer } from '#storybook/decorators.gts';

    const open = (args, isOpen = args.open) => () => args.onOpen?.(isOpen);
    const meta = preview.meta({
      title: 'Components/Tag',
      decorators: [
        (Story, context) => <template>
          <div class={{context.args.theme}}>
            <RenderStory @story={{Story}} @args={{context.args}} />
          </div>
        </template>,
      ],
      render: (args) => <template><Tag @size={{args.size}} @args={{1}} /></template>,
    });

    export const Page = meta.story({ decorators: [withLayer] });
    export const Own = Page.extend({
      render: (args) => {
        const click = open(args);
        return <template><Tag @text={{args.text}} {{on "click" click}} /></template>;
      },
    });
    export const None = meta.story({ render: () => <template><Tag /></template> });
    export const Whole = meta.story({
      render: (args) => <template><TagStory @args={{args}} /></template>,
    });
  `);
  const reads = Object.fromEntries(
    [...readStories(module)].map(([name, objects]) => [
      name,
      readArgsOf(module, objects),
    ]),
  );

  assert.deepEqual(reads, {
    Page: ['size', 'theme'],
    Own: ['open', 'onOpen', 'text', 'theme'],
    None: ['theme'],
    Whole: undefined,
  });
});

test("a story without a render reads all its component's args", () => {
  const module = read(`
    const meta = preview.meta({ title: 'Components/Tag', component: Tag });

    export const Story = meta.story();
  `);

  assert.equal(readArgsOf(module, readStories(module).get('Story')), undefined);
});
