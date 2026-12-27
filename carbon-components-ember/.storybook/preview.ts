// Components import their own stylesheets; apps get them all in
// `carbon-components-ember/styles.css`, after this one, which starts with
// these.
import '@carbon/styles/css/styles.css';
import '../src/styles.scss';

import addonA11y from '@storybook/addon-a11y';
import addonDocs from '@storybook/addon-docs';
import addonThemes, { DecoratorHelpers } from '@storybook/addon-themes';
import addonVitest from '@storybook/addon-vitest';
import { definePreview } from 'ember-storybook';
import { configure } from 'storybook/test';

import { createApp } from './app.ts';
import { hideUnreadControls } from './controls.ts';
import { withDirection } from './decorators.gts';
import { configureDirection, directionGlobalType } from './direction.ts';
import docsPage from './docs-page.ts';
import { configureLocale, localeGlobalType } from './locale.ts';
import { useRealKeys } from './real-keys.ts';
import theme from './theme.ts';

import type Owner from '@ember/owner';
import type { CarbonTheme } from '../src/utils/theme.ts';

// Testing Library's 1s default for `waitFor`/`findBy*` is too short on CI for
// media metadata.
configure({ asyncUtilTimeout: 5000 });

const THEMES: Record<string, CarbonTheme> = {
  White: 'white',
  'Gray 10': 'g10',
  'Gray 90': 'g90',
  'Gray 100': 'g100',
};

// The theme toolbar, from addon-themes.
DecoratorHelpers.initializeThemeState(Object.keys(THEMES), 'White');

export default definePreview({
  addons: [addonDocs(), addonA11y(), addonThemes(), addonVitest()],

  globalTypes: {
    locale: localeGlobalType,
    dir: directionGlobalType,
  },
  initialGlobals: {
    locale: 'en',
    dir: 'ltr',
  },

  beforeEach: useRealKeys,

  decorators: [withDirection],

  argTypesEnhancers: [hideUnreadControls],

  parameters: {
    // By title, as in Carbon React's Storybook, but for these sections.
    options: {
      storySort: {
        method: 'alphabetical',
        order: [
          'Getting Started',
          ['Welcome', '*'],
          'Components',
          'AI Chat',
          'Preview',
          ['About preview', '*'],
          '*',
        ],
      },
    },
    // Accessibility violations (axe) fail the story tests.
    a11y: {
      test: 'error',
    },
    docs: {
      codePanel: true,
      theme,
      ...docsPage,
    },
    ember: {
      app: createApp,
      // The toolbar's theme is the app's, as Carbon React's Storybook wraps
      // stories in its `GlobalTheme`, and so is its locale. Its text
      // direction is the page's.
      updateGlobals: (globals: Record<string, unknown>, owner: Owner) => {
        const service = owner.lookup('service:carbon.theme');

        service.theme = THEMES[globals.theme as string] ?? 'white';
        configureLocale(owner, globals.locale);
        configureDirection(globals.dir);
      },
    },
  },

  tags: ['autodocs', 'vitest'],
});
