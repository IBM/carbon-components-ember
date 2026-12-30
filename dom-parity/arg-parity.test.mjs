import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { test } from 'node:test';

import {
  compareArgs,
  compareOwnDefaults,
  diffKnown,
  fixDeclarations,
  formatComponent,
  readTypes,
  toKnown,
  withoutAccepted,
} from './arg-parity.mjs';
import { readElementTypes } from './lib/ai-chat-types.mjs';
import { readOwnTypes } from './lib/ember-types.mjs';

const fixtures = path.join(import.meta.dirname, 'arg-parity-fixtures');
const compare = () =>
  new Map(
    [
      ...readTypes({
        declarations: path.join(fixtures, 'ember'),
        react: path.join(fixtures, 'react/index.js'),
      }),
    ].map(([name, types]) => [name, compareArgs(types)]),
  );
const none = {
  missing: [],
  extra: [],
  required: [],
  values: [],
  defaults: [],
};

test('compares the components both libraries have', () => {
  // Tag's barrel line also exports a helper; OnlyEmber has no React match.
  assert.deepEqual(
    [...compare().keys()],
    ['Button', 'ButtonSet', 'Layer', 'Tag', 'Tooltip'],
  );
});

test("reports React's props we lack, our extra arguments and values", () => {
  assert.deepEqual(compare().get('Button'), {
    // Not children, className, aria-label, style, containerRef, the inherited HTML
    // attributes, the deprecated light, or onClick (a DOM event, so {{on}});
    // labelText is a block. onChange is a DOM event name but also takes
    // data, and onExpand isn't a DOM event.
    missing: ['hasIconOnly', 'onChange', 'onExpand'],
    // Not set, which ButtonSet binds when it yields Button.
    extra: ['loading'],
    required: [],
    values: [
      { name: 'isExpressive', react: 'boolean', ember: 'string' },
      { name: 'kind', missing: ['ghost'], extra: [] },
      { name: 'size', missing: ['lg'], extra: ['xl'] },
      // The HTML attribute React inherits.
      {
        name: 'type',
        missing: ['button', 'reset', 'submit'],
        extra: ['danger', 'primary'],
      },
    ],
    // Not kind, whose tag is React's, or labelText and onChange, whose
    // defaults are an empty string and a function.
    defaults: [
      { name: 'disabled', upstream: 'false', documented: undefined },
      { name: 'size', upstream: "'lg'", documented: "'md'" },
      { name: 'type', upstream: "'button'", documented: undefined },
    ],
  });
  assert.deepEqual(compare().get('ButtonSet'), none);
});

test("compares the defaults of our own components with their code's", () => {
  const types = readOwnTypes({
    declarations: path.join(fixtures, 'ember'),
    sources: path.join(fixtures, 'src'),
    barrels: { components: '', 'ai-chat': 'ai-chat/' },
  });
  assert.ok(types.has('Tag') && types.has('ai-chat/OnlyHere'));

  const difference = compareOwnDefaults(types.get('OnlyEmber'));
  // Not title, whose type could be anything's, or disabled, which is as good
  // as false without a tag. What -shared.gts declares and falls back to is.
  assert.deepEqual(difference, {
    ...none,
    defaults: [
      { name: 'align', code: "'top'", documented: undefined },
      { name: 'gap', code: "'md'", documented: "'sm'" },
      { name: 'label', type: 'string', documented: 'false' },
      { name: 'open', code: 'false', documented: 'true' },
      { name: 'size', code: "'lg'", documented: "'md'" },
      { name: 'width', type: '"lg", "sm"', documented: "'xl'" },
    ],
    own: true,
  });
  assert.equal(
    formatComponent('OnlyEmber', difference),
    `OnlyEmber
  defaults: @align (none documented; the code's is 'top'), @gap ('sm'; the code's is 'md'), @label (false; its type is string), @open (true; the code's is false), @size ('md'; the code's is 'lg'), @width ('xl'; its type is "lg", "sm")`,
  );
});

test("reads polymorphic and union props React's types obscure", () => {
  const differences = compare();
  // Layer's props come from LayerBaseProps, plus `as`.
  assert.deepEqual(differences.get('Layer'), none);
  // Tooltip takes Popover's autoAlign, but doesn't require its open.
  assert.deepEqual(differences.get('Tooltip'), none);
  // Tag's own props, not those of the DismissibleTag it also accepts.
  assert.deepEqual(differences.get('Tag'), {
    missing: ['size'],
    extra: [],
    required: ['type'],
    values: [],
    defaults: [],
  });
});

test('lists new differences and fixed known ones', () => {
  const differences = compare();
  assert.deepEqual(toKnown(differences), {
    Button: {
      missing: ['hasIconOnly', 'onChange', 'onExpand'],
      extra: ['loading'],
      values: ['isExpressive', 'kind', 'size', 'type'],
      defaults: ['disabled', 'size', 'type'],
    },
    Tag: { missing: ['size'], required: ['type'] },
  });

  assert.deepEqual(
    diffKnown(differences, {
      Button: {
        missing: ['hasIconOnly', 'isSelected', 'onChange'],
        extra: ['loading'],
        values: ['isExpressive', 'kind', 'size', 'type'],
        defaults: ['disabled', 'size', 'type'],
      },
      Tag: { missing: ['size'], required: ['type'] },
    }),
    {
      added: [{ component: 'Button', category: 'missing', name: 'onExpand' }],
      fixed: [{ component: 'Button', category: 'missing', name: 'isSelected' }],
    },
  );
});

test('leaves out accepted differences, and lists unused ones', () => {
  const { differences, unused } = withoutAccepted(compare(), {
    Tag: { missing: { size: 'A reason.' } },
    Button: { extra: { label: 'No longer an argument.' } },
  });
  assert.deepEqual(differences.get('Tag').missing, []);
  assert.deepEqual(unused, [
    { component: 'Button', category: 'extra', name: 'label' },
  ]);

  assert.throws(
    () => withoutAccepted(compare(), { Tag: { missng: { size: 'x' } } }),
    /Tag\.missng: use missing, extra, required, values, defaults/,
  );
  assert.throws(
    () => withoutAccepted(compare(), { Tag: { missing: ['size'] } }),
    /Tag\.missing: map each name to its reason/,
  );
});

test("compares AI Chat's components with the elements they port", () => {
  const differences = new Map(
    [
      ...readElementTypes({
        declarations: path.join(fixtures, 'ember'),
        root: path.join(fixtures, 'ai-chat'),
      }),
    ].map(([name, types]) => [name, compareArgs(types)]),
  );
  // OnlyHere ports no element.
  assert.deepEqual(
    [...differences.keys()],
    ['ai-chat/ChatPanel', 'ai-chat/Chip', 'ai-chat/cds-aichat-stop-button'],
  );
  assert.deepEqual(differences.get('ai-chat/ChatPanel'), {
    // Not panelID, which is @panelId; the header and header-after slots,
    // which are blocks; the icon slot, which is @icon; the deprecated old;
    // slot, which says where the panel goes; or the private and internal
    // fields. @label is the property, not the slot of its name. The manifest
    // lists neither the slots nor three of the events. The old-footer
    // slot is only in a comment.
    missing: [
      '<:bodyActions>',
      '<:default>',
      '<:label>',
      'cds-aichat-panel-body-toggled',
      'cds-aichat-panel-resize-end',
      'title',
    ],
    // Not onClose or onToggle, which stand in for panel-close-click and
    // panel-toggled. onToggle doesn't stand in for panel-body-toggled too.
    extra: ['padded'],
    required: [],
    values: [{ name: 'size', missing: ['md'], extra: [] }],
    // Not open, whose tag is the manifest's.
    defaults: [{ name: 'size', upstream: "'sm'", documented: undefined }],
  });
  assert.deepEqual(differences.get('ai-chat/Chip'), {
    missing: [],
    // Not disabled, which the element inherits from Carbon's. Every HTML
    // element has a title, so that isn't from Carbon.
    extra: ['title'],
    required: [],
    values: [{ name: 'label', react: 'number', ember: 'string' }],
    defaults: [],
  });
  assert.match(
    formatComponent('ai-chat/Chip', differences.get('ai-chat/Chip')),
    /@label \(string; Carbon AI Chat's is number\)/,
  );
  // An element without a component.
  assert.deepEqual(differences.get('ai-chat/cds-aichat-stop-button').missing, [
    'a component',
  ]);
});

test("fixes emitted declarations as the addon's build does", (t) => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'arg-parity-'));
  t.after(() => fs.rmSync(dir, { recursive: true }));
  fs.writeFileSync(
    path.join(dir, 'a.d.gts.ts'),
    "import B from './b.gts';\nexport type C = import('./c.gjs').C;\n",
  );

  fixDeclarations(dir);

  assert.deepEqual(fs.readdirSync(dir), ['a.d.ts']);
  assert.equal(
    fs.readFileSync(path.join(dir, 'a.d.ts'), 'utf-8'),
    "import B from './b';\nexport type C = import('./c').C;\n",
  );
});
