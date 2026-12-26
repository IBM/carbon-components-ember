/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { modifier } from 'ember-modifier';

type Control = HTMLInputElement | HTMLTextAreaElement | HTMLSelectElement;
type State = string | number | boolean | undefined;

// What the control shows at first. A <select>'s options render after this.
function shownBy(control: Control): State {
  if (control instanceof HTMLSelectElement) {
    return undefined;
  }

  if (control.type === 'checkbox' || control.type === 'radio') {
    return (control as HTMLInputElement).checked;
  }

  // An empty one is the default already.
  return control.value || undefined;
}

function setDefault(control: Control, state: State) {
  if (state === undefined) {
    return;
  }

  if (control instanceof HTMLSelectElement) {
    for (const option of control.options) {
      option.defaultSelected = option.value === String(state);
    }
  } else if (typeof state === 'boolean') {
    (control as HTMLInputElement).defaultChecked = state;
  } else {
    control.defaultValue = String(state);
  }
}

/**
 * Calls back when the control's form is reset, before the browser resets its
 * controls. Returns the teardown.
 */
export function onFormReset(control: Control, callback: () => void) {
  // Not on the form, which may change, and whose own listeners may cancel the
  // event. One that stops it there leaves the first default.
  const root = control.getRootNode();

  const handleReset = (event: Event) => {
    if (event.target === control.form && !event.defaultPrevented) {
      callback();
    }
  };

  root.addEventListener('reset', handleReset);

  return () => root.removeEventListener('reset', handleReset);
}

/**
 * Makes a form reset put a native control back to what it showed at first.
 * Templates set only its `value` or `checked` property, so a reset would empty
 * it, or uncheck it. `reset` puts the component's own state back, if it has
 * any, and returns what the control shows then: `@value`, say, which a reset
 * doesn't change. Undefined, or no `reset`, leaves the control's own default.
 */
export default modifier((control: Control, [reset]: [reset?: () => State]) => {
  setDefault(control, shownBy(control));

  return onFormReset(control, () => setDefault(control, reset?.()));
});
