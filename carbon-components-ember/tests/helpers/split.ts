import * as QUnit from 'qunit';

declare global {
  // New in QUnit 3, whose types aren't out yet.
  interface Config {
    testFilter?: (test: { testId: string; module: string }) => boolean;
  }
}

/**
 * Runs one page's share of the tests, as `?split=4&partition=1` asks: testem
 * runs the pages at the same time (testem.cjs). Each test goes to the page
 * with the fewest so far. Every page registers all of them in the same order,
 * so they agree on whose each one is.
 */
export function splitTests() {
  const params = new URLSearchParams(location.search);
  const split = Number(params.get('split'));

  if (!split) {
    return;
  }

  const partition = Number(params.get('partition'));
  const sizes = Array.from({ length: split }, () => 0);
  const assigned = new Map<string, number>();

  QUnit.config.testFilter = ({ testId, module }) => {
    // The DOM parity modules check that together their tests used every known
    // difference (helpers/dom-parity.ts), so each stays on one page.
    const [topModule = ''] = module.split(' > ');
    const key = topModule.startsWith('DOM parity') ? topModule : testId;

    if (!assigned.has(testId)) {
      const page = assigned.get(key) ?? sizes.indexOf(Math.min(...sizes));

      assigned.set(key, page);
      assigned.set(testId, page);
      sizes[page]!++;
    }

    return assigned.get(testId) === partition;
  };
}
