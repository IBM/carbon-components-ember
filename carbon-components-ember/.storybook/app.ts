import Application from '@ember/application';
import EmberRouter from '@ember/routing/router';
import { serviceModules } from '#src/services.ts';

class Router extends EmberRouter {
  location = 'none';
  rootURL = '/';
}

class App extends Application {
  modules = {
    './router': Router,
    // As an app without Embroider's compat layer registers them.
    ...serviceModules,
  };
}

Router.map(function () {});

export function createApp(options: Record<string, unknown> = {}) {
  return App.create({ ...options, autoboot: false }).buildInstance();
}
