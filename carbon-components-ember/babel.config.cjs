/**
 * This babel.config is not used for publishing.
 * It's only for the local editing experience
 * (and linting)
 */
const { buildMacros } = require('@embroider/macros/babel');
const { jsxWhitespace } = require('../dom-parity/lib/jsx-whitespace.mjs');

const macros = buildMacros({
  // Vitest sets NODE_ENV=test. Build the story tests in development, as
  // `pnpm storybook` is, or test waiters do nothing.
  configure(macros) {
    if (process.env.NODE_ENV === 'test') {
      macros.enablePackageDevelopment(process.cwd());
    }
  },
});

module.exports = {
  plugins: [
    // ember-concurrency's `task(async () => {})` syntax needs this transform.
    require.resolve('ember-concurrency/async-arrow-task-transform'),
    [
      '@babel/plugin-transform-typescript',
      {
        onlyRemoveTypeImports: true,
      },
    ],
    [
      'babel-plugin-ember-template-compilation',
      {
        transforms: [...macros.templateMacros],
      },
    ],
    [
      'module:decorator-transforms',
      {
        runtime: {
          import: require.resolve('decorator-transforms/runtime-esm'),
        },
      },
    ],
    ...macros.babelMacros,
  ],

  overrides: [
    {
      // Renders the text its JSX fixtures render, however it's formatted.
      test: /\/tests\/components\/dom-parity-test\.gts$/,
      plugins: [
        [
          'babel-plugin-ember-template-compilation',
          {
            transforms: [...macros.templateMacros, jsxWhitespace],
          },
        ],
      ],
    },
  ],

  generatorOpts: {
    compact: false,
  },
};
