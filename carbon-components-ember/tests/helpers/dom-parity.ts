import * as QUnit from 'qunit';
import {
  compareIn,
  takeStaleDifferences,
} from '../../../dom-parity/lib/diff-normalized.mjs';
import knownDifferences from '../../../dom-parity/known-differences.json';
import acceptedDifferences from '../../../dom-parity/accepted-differences.json';

/**
 * Once the module's tests have run, fails on the entries in
 * known-differences.json and accepted-differences.json that document nothing,
 * of the components they compared and of those `owns` says they compare: an
 * entry that matches no difference, or only differences other entries match
 * too. A filtered run doesn't compare every variant, so it checks nothing.
 */
export function failOnStaleDifferences(
  hooks: NestedHooks,
  owns?: (component: string) => boolean,
) {
  // Its own, so tests run in another order (QUnit's `reorder` and `seed`)
  // don't judge a component another module has compared only in part.
  const scope = Symbol();

  hooks.beforeEach(() => compareIn(scope));
  hooks.afterEach(() => compareIn(undefined));

  hooks.after(function (assert) {
    const stale = takeStaleDifferences(
      scope,
      [knownDifferences, acceptedDifferences],
      owns,
    );

    // QUnit leaves these unset without URL params, whatever its types say.
    const { filter, module, moduleId, testId }: Partial<typeof QUnit.config> =
      QUnit.config;

    if (filter || module || moduleId?.length || testId?.length) {
      return;
    }

    // As JSON: CI's TAP output prints objects as [object Object].
    assert.strictEqual(
      JSON.stringify(stale, null, 2),
      '[]',
      'every entry in dom-parity/known-differences.json and accepted-differences.json ' +
        'documents a difference: delete the ones listed, unless a test here failed, ' +
        'or was skipped or left out by `only`, before comparing',
    );
  });
}
