// The manifests the MCP server searches come from Carbon's files and
// stylesheets, so an upgrade can empty a part of them. Run by `test:scripts`.

import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { iconsManifest } from '../.storybook/icons-manifest.ts';
import { tokensManifest } from '../.storybook/tokens-manifest.ts';

const css = readFileSync(
  createRequire(import.meta.url).resolve('@carbon/styles/css/styles.css'),
  'utf8',
);

test('the icons manifest has every icon, with its module and aliases', () => {
  const { icons } = iconsManifest();
  const exported = readFileSync(
    new URL('../src/icons.ts', import.meta.url),
    'utf8',
  ).match(/^export/gm);

  assert.equal(icons.length, exported.length);

  const { aliases, ...trash } = icons.find(({ name }) => name === 'TrashCan');

  assert.deepEqual(trash, {
    name: 'TrashCan',
    module: 'trash-can',
    title: 'Trash can',
    category: 'Actions, Formatting',
  });
  assert.ok(aliases.includes('delete'));
  assert.match(
    icons.find(({ name }) => name === 'LogoTwitter').deprecated,
    /LogoX/,
  );
});

test("the tokens manifest has every color of Carbon's themes", () => {
  const { colors } = tokensManifest();
  const properties = colors.map(({ property }) => property);
  const [, theme] = css.match(/^\.cds--white \{([^}]*)\}/m);
  // The browser's own colors, not one to use.
  const inTheme = [...theme.matchAll(/(--cds-(?!color-scheme)[\w-]+): /g)].map(
    ([, property]) => property,
  );

  assert.deepEqual(
    inTheme.filter((property) => !properties.includes(property)),
    [],
  );

  for (const { property, description, values } of colors) {
    assert.ok(description, `${property} has a description`);
    assert.deepEqual(Object.keys(values), ['white', 'g10', 'g90', 'g100']);
    assert.ok(Object.values(values).every(Boolean), `${property} has values`);
  }

  // Those that follow the Layer they're in.
  const layered = colors.filter((color) => color.layered);

  assert.deepEqual(
    ['--cds-layer', '--cds-field', '--cds-border-subtle'].filter(
      (property) => !layered.some((color) => color.property === property),
    ),
    [],
  );
});

test('the tokens manifest has the spacing and type styles apps get', () => {
  const { spacing, type } = tokensManifest();

  assert.equal(spacing.length, 13);
  assert.deepEqual(
    type.find((style) => style.class === 'cds--type-body-01'),
    {
      class: 'cds--type-body-01',
      property: '--cds-body-01',
      fontSize: '0.875rem',
      fontWeight: '400',
      lineHeight: '1.42857',
      letterSpacing: '0.16px',
    },
  );
  assert.ok(
    type.some((style) => style.class.includes('fluid') && !style.property),
  );
});
