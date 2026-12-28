import assert from 'node:assert/strict';
import path from 'node:path';
import { test } from 'node:test';

import { argFallbacks, propDefaults } from './defaults.mjs';

const build = path.join(
  import.meta.dirname,
  '../arg-parity-fixtures/react/index.js',
);

test("reads the defaults a React component's build gives its props", () => {
  // From a constant, an imported object and a renamed prop. Not labelText's
  // empty string, or onChange's function.
  assert.deepEqual(
    [...propDefaults(build, 'Button')],
    [
      ['kind', "'primary'"],
      ['size', "'lg'"],
      ['disabled', 'false'],
      ['type', "'button'"],
    ],
  );
  // Exported from another module, in memo().
  assert.deepEqual(
    [...propDefaults(build, 'ButtonSet')],
    [['stacked', 'true']],
  );
  // Destructured in the component.
  assert.deepEqual([...propDefaults(build, 'Tag')], [['size', "'md'"]]);
  assert.deepEqual([...propDefaults(build, 'Missing')], []);
});

test("reads what a component's source falls back to", () => {
  const source = `
export default class Example extends Component<ExampleSignature> {
  defaultText = textDefaults(this, 'example', {
    label: 'Close',
    'long-label': "Don't close",
  });

  get size() {
    return this.args.size ?? 'lg';
  }

  get label() {
    return this.args.label ?? this.defaultText('label');
  }

  get rest() {
    const { rows = 1_000, kind, longLabel = this.defaultText('long-label') } = this.args;

    // Neither falls back to one plain value.
    return this.args.other ?? 'a' + kind + (this.args.value ?? this.rows) + rows + longLabel;
  }

  get border() {
    return this.args.border !== false;
  }

  <template>
    <div class="{{or @size 'md'}} {{unless (eq @caret false) 'caret'}}">
      {{~or @title (this.defaultText "label")~}}
      {{if @align @align "top"}}
      {{if @inline @kind "ghost"}}
      {{or @open false}}
    </div>
  </template>
}`;

  assert.deepEqual(Object.fromEntries(argFallbacks(source)), {
    size: ["'lg'", "'md'"],
    label: ["'Close'"],
    title: ["'Close'"],
    align: ["'top'"],
    open: ['false'],
    rows: ['1000'],
    longLabel: ['"Don\'t close"'],
    border: ['true'],
    caret: ['true'],
  });
});
