import '@carbon/styles/css/styles.css';
import 'carbon-components-ember/styles.css';
import Application from '@ember/application';
import EmberRouter from '@ember/routing/router';
import { serviceModules } from 'carbon-components-ember/services';
import ApplicationTemplate from './templates/application.gts';
import './styles.css';

class Router extends EmberRouter {
  location = 'none' as const;
}

export default class App extends Application {
  modules = {
    './router': Router,
    './templates/application': ApplicationTemplate,
    ...serviceModules,
  };
}
