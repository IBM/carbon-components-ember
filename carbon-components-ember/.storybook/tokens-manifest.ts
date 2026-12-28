/**
 * The tokens manifest, which the MCP server's `tokens-search` tool reads: the
 * CSS custom properties and type classes an app's own CSS and markup can use,
 * with Carbon's descriptions. Names and values come from the stylesheets apps
 * load, so it lists only what they define.
 */

import { readdirSync, readFileSync, realpathSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

import { compile } from 'sass-embedded';

type TokenFile = Record<
  string,
  {
    $value?: unknown;
    $description?: string;
    $extensions?: { 'com.ibm.carbon'?: { properties?: string[] } };
  }
>;

const root = fileURLToPath(new URL('..', import.meta.url));
const carbon = join(root, 'node_modules/@carbon');

/** The themes `carbon.theme` sets. */
const THEMES = ['white', 'g10', 'g90', 'g100'];
/** The files with tokens for any UI. The others hold a component's own. */
const GENERAL_FILES = ['theme', 'status'];
/** v10's names for type styles, which v11 renamed or deprecated. */
const OLD_TYPE_STYLES =
  /^(body-(short|long)|productive|expressive|quotation|display|caption|helper-text)-/;

/**
 * What the rules with exactly this selector declare. A property declared again
 * keeps its first value: a fluid type style's smallest size, before the `calc()`
 * that grows it.
 */
function declarations(css: string, selector: string) {
  const found = new Map<string, string>();

  for (const [, rule, body = ''] of css.matchAll(
    /^(\S[^{}\n]*) \{([^{}]*)\}/gm,
  )) {
    if (rule !== selector) {
      continue;
    }

    for (const [, name = '', value = ''] of body.matchAll(
      /([\w-]+): ([^;]+);/g,
    )) {
      if (!found.has(name)) {
        found.set(name, value);
      }
    }
  }

  if (!found.size) {
    throw new Error(`No ${selector} rule in Carbon's styles.`);
  }

  return found;
}

const tokenFile = (file: string) =>
  JSON.parse(readFileSync(join(carbon, file), 'utf8')) as TokenFile;

function colors() {
  const css = readFileSync(join(carbon, 'styles/css/styles.css'), 'utf8');
  const themes = THEMES.map(
    (theme) => [theme, declarations(css, `.cds--${theme}`)] as const,
  );
  const valuesOf = (property: string) =>
    Object.fromEntries(
      themes.map(([theme, values]) => [theme, values.get(property)]),
    );

  const folder = 'themes/tokens/themes/white';
  const files = readdirSync(join(carbon, folder)).map(
    (file) => file.split('.')[0]!,
  );
  const tokens = files.flatMap((file) =>
    Object.entries(tokenFile(`${folder}/${file}.tokens.json`))
      // Some are in the token files, but in no stylesheet.
      .filter(([name]) => themes[0]?.[1].has(`--cds-${name}`))
      .map(([name, token]) => ({
        property: `--cds-${name}`,
        description: token.$description,
        properties: token.$extensions?.['com.ibm.carbon']?.properties,
        ...(!GENERAL_FILES.includes(file) && { component: file }),
        values: valuesOf(`--cds-${name}`),
      })),
  );

  // The tokens that follow the Layer they're in have no entry in the files:
  // `--cds-layer` is `var(--cds-layer-01)` on `:root`, and the next inside a
  // Layer.
  const contextual = [...declarations(css, ':root')].flatMap(
    ([property, value]) => {
      const alias = value.match(/^var\((--[\w-]+)/)?.[1];
      const token = tokens.find((each) => each.property === alias);

      return token ? { ...token, property, layered: true } : [];
    },
  );

  return [...contextual, ...tokens];
}

function createTokensManifest() {
  const { css } = compile(join(root, 'src/styles.scss'), {
    // The second is where pnpm keeps the packages @carbon/styles uses.
    loadPaths: [
      join(root, 'node_modules'),
      join(realpathSync(join(carbon, 'styles')), '../..'),
    ],
  });
  const ours = declarations(css, ':root');
  const { spacing = {} } = tokenFile(
    'layout/tokens/layout.tokens.json',
  ) as unknown as Record<string, TokenFile>;

  return {
    v: 1,
    colors: colors(),
    spacing: Object.entries(spacing)
      .filter(([name]) => ours.has(`--cds-${name}`))
      .map(([name, token]) => ({
        property: `--cds-${name}`,
        description: token.$description,
        value: ours.get(`--cds-${name}`),
      })),
    type: [...new Set(css.match(/(?<=\.cds--type-)[a-z-]+-0\d/g))]
      .filter((name) => !OLD_TYPE_STYLES.test(name))
      .map((name) => {
        const style = declarations(css, `.cds--type-${name}`);
        const value = (property: string) =>
          ours.get(`--cds-${name}-${property}`) ?? style.get(property);

        return {
          class: `cds--type-${name}`,
          // A fluid style's size follows the viewport, so only its class has it.
          ...(ours.has(`--cds-${name}-font-size`) && {
            property: `--cds-${name}`,
          }),
          fontSize: value('font-size'),
          fontWeight: value('font-weight'),
          lineHeight: value('line-height'),
          letterSpacing: value('letter-spacing'),
        };
      }),
  };
}

let manifest: ReturnType<typeof createTokensManifest> | undefined;

/** Built once: it compiles Sass. */
export const tokensManifest = () => (manifest ??= createTokensManifest());
