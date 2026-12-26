import { buildMacros } from '@embroider/macros/babel';
import { fileURLToPath } from 'node:url';

const macros = buildMacros();

export default {
  plugins: [
    'ember-concurrency/async-arrow-task-transform',
    [
      '@babel/plugin-transform-typescript',
      { allExtensions: true, onlyRemoveTypeImports: true },
    ],
    [
      'babel-plugin-ember-template-compilation',
      { transforms: [...macros.templateMacros] },
    ],
    [
      'module:decorator-transforms',
      {
        runtime: {
          import: fileURLToPath(
            import.meta.resolve('decorator-transforms/runtime-esm'),
          ),
        },
      },
    ],
    ...macros.babelMacros,
  ],
  generatorOpts: { compact: false },
};
