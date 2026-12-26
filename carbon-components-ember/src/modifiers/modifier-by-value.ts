/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Modifier from 'ember-modifier';
import { registerDestructor } from '@ember/destroyable';

import type Owner from '@ember/owner';
import type { ModifierLike } from '@glint/template';
import type { ArgsFor } from 'ember-modifier';

interface ByValueSignature<E extends Element, P extends unknown[]> {
  Element: E;
  Args: { Positional: P };
}

/**
 * A modifier that runs again, teardown first, only when a positional argument's
 * value changes. A `modifier()` also re-runs when one is dirtied with the value
 * it had, which would restart a timer or undo a focus trap. Pass everything it
 * follows as an argument: tracked state that `run` reads doesn't run it again.
 */
export default function modifierByValue<E extends Element, P extends unknown[]>(
  run: (element: E, ...positional: P) => (() => void) | void,
): ModifierLike<{ Element: E; Args: { Positional: P } }> {
  return class extends Modifier<ByValueSignature<E, P>> {
    previous?: P;
    teardown?: (() => void) | void;

    constructor(owner: Owner, args: ArgsFor<ByValueSignature<E, P>>) {
      super(owner, args);
      registerDestructor(this, () => this.teardown?.());
    }

    modify(element: E, positional: P) {
      const values = [...positional] as P;

      if (this.previous?.every((value, index) => value === values[index])) {
        return;
      }

      this.teardown?.();
      this.previous = values;
      this.teardown = run(element, ...values);
    }
  };
}
