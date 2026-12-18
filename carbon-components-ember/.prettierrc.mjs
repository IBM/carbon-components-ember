export default {
  plugins: ['prettier-plugin-ember-template-tag'],
  overrides: [
    {
      files: '*.{js,gjs,ts,gts,mjs,mts,cjs,cts}',
      options: {
        singleQuote: true,
        templateSingleQuote: false,
      },
    },
    {
      // Whitespace with a line break in it doesn't render there (babel.config.cjs).
      files: 'tests/components/dom-parity-test.gts',
      options: {
        htmlWhitespaceSensitivity: 'ignore',
      },
    },
  ],
};
