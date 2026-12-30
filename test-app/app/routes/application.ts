import Route from '@ember/routing/route';
import { service } from '@ember/service';

import type I18nService from 'carbon-components-ember/services/i18n';
import type ThemeService from 'carbon-components-ember/services/theme';

export default class ApplicationRoute extends Route {
  @service('carbon.i18n') declare carbonI18n: I18nService;
  @service('carbon.theme') declare carbonTheme: ThemeService;

  beforeModel() {
    this.carbonTheme.configure({
      light: 'white',
      dark: 'g100',
      preference: 'dark',
    });
    this.carbonI18n.configure({
      translate: (id) =>
        id === 'carbon.modal.close-button-label' ? 'Fermer' : undefined,
    });
  }
}
