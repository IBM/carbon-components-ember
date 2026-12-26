import '@carbon/styles/css/styles.css';
import 'carbon-components-ember/styles.css';
import Application from '@ember/application';
import EmberRouter from '@ember/routing/router';
import { serviceModules } from 'carbon-components-ember/services';
import ApplicationRoute from './routes/application.ts';
import ApplicationTemplate from './templates/application.gts';

class Router extends EmberRouter {
  location = 'history' as const;
  rootURL = '/';
}

export default class App extends Application {
  modules = {
    './router': Router,
    './routes/application': ApplicationRoute,
    './templates/application': ApplicationTemplate,
    ...serviceModules,
  };
}
