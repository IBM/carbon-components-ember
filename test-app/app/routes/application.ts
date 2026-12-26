import Route from '@ember/routing/route';
import { service } from '@ember/service';

import type ThemeService from 'carbon-components-ember/services/theme';

export default class ApplicationRoute extends Route {
  @service('carbon.theme') declare carbonTheme: ThemeService;

  beforeModel() {
    this.carbonTheme.configure({
      light: 'white',
      dark: 'g100',
      preference: 'dark',
    });
  }
}
