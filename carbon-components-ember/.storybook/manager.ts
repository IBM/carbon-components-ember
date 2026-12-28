import { addons } from 'storybook/manager-api';

import registerSiteTools from './site-tools.ts';
import theme from './theme.ts';

registerSiteTools();
addons.setConfig({
  theme,
  layoutCustomisations: {
    // The Icon library has no controls, and needs the room.
    showPanel: ({ storyId }, shown) =>
      storyId?.startsWith('elements-icon-library--') ? false : shown,
  },
});
