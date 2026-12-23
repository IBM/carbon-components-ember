import EmberApp from '@ember/application';
import EmberRouter from '@ember/routing/router';
import * as QUnit from 'qunit';
import { setApplication } from '@ember/test-helpers';
import { setup } from 'qunit-dom';
import { start as qunitStart, setupEmberOnerrorValidation } from 'ember-qunit';
import { setTesting } from '@embroider/macros';
import { setupSnapshot } from './setup-snapshot.ts';
import { serviceModules } from '#src/services.ts';

import {
  enableCarbonStyles,
  failOnCspViolations,
  installCarbonStyles,
} from './helpers/index.ts';
import { addLeakTests, failOnLeaks } from './helpers/leaks.gts';
import '#src/styles.scss';

// `@carbon/styles` itself, ahead of the addon's stylesheets (its type
// classes and spacing tokens above, and the ones its components import) as
// in an app.
// Style snapshots turn it off for their unstyled baseline; turn it back on
// after every test in case one failed before doing so itself.
installCarbonStyles();
QUnit.hooks.afterEach(() => enableCarbonStyles());

failOnCspViolations();

// `pnpm test:leaks`, or `?leaks` on the tests page.
const checkLeaks = new URLSearchParams(location.search).has('leaks');

if (checkLeaks) {
  failOnLeaks();
}

class Router extends EmberRouter {
  location = 'none';
  rootURL = '/';
}

class TestApp extends EmberApp {
  modules = {
    './router': Router,
    // As an app without Embroider's compat layer registers them.
    ...serviceModules,
  };
}

Router.map(function () {});

export function start() {
  setTesting(true);
  setApplication(
    TestApp.create({
      autoboot: false,
      rootElement: '#ember-testing',
    }),
  );
  setup(QUnit.assert);
  setupSnapshot(QUnit.assert);
  setupEmberOnerrorValidation();

  if (checkLeaks) {
    addLeakTests();
  }

  qunitStart();
}
