/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { getOwner } from '@ember/owner';

import type { MessageValues } from '../services/i18n.ts';

// Tolerates an app that doesn't register the service: its English stays.
const i18nFor = (context: object) =>
  getOwner(context)?.lookup('service:carbon.i18n');

// The service gets the values an ICU message can use, not `sortStates`.
const messageValues = (values: object | undefined) =>
  values &&
  Object.fromEntries<MessageValues[string]>(
    Object.entries(values).filter(([, value]) => typeof value !== 'object'),
  );

// A message's values are required unless its values type allows none.
type MessageArgs<Values> = undefined extends Values
  ? [values?: Values]
  : [values: Values];

/**
 * A component's text for each of its messages: what its `@translateWithId`
 * returns, else the app's translation from the `carbon.i18n` service, else
 * Carbon's English. The service gets React's id as `carbon.<component>.<id>`,
 * unless it already starts with `carbon.`.
 */
export function translator<
  Id extends string,
  Values extends object | undefined = undefined,
>(
  context: object,
  component: string,
  translateWithId: () =>
    ((id: Id, values: Values) => string | undefined) | undefined,
  english: Record<Id, string> | ((id: Id, values: Values) => string),
) {
  const i18n = i18nFor(context);

  return (id: Id, ...[values]: MessageArgs<Values>): string => {
    const own = translateWithId()?.(id, values as Values);

    if (own !== undefined) {
      return own;
    }

    const defaultMessage =
      typeof english === 'function'
        ? english(id, values as Values)
        : english[id];

    if (!i18n) {
      return defaultMessage;
    }

    return i18n.translate(
      id.startsWith('carbon.') ? id : `carbon.${component}.${id}`,
      messageValues(values),
      defaultMessage,
    );
  };
}

/**
 * The defaults of a component's text arguments, keyed by the argument's name
 * in kebab case: the app's translation of `carbon.<component>.<key>` from the
 * `carbon.i18n` service, else Carbon's English. The argument still wins:
 * `this.args.closeButtonLabel ?? this.defaultText('close-button-label')`.
 * Text that isn't an argument is keyed by what it is (`scroll-left`).
 */
export function textDefaults<
  Id extends string,
  Values extends object | undefined = undefined,
>(
  context: object,
  component: string,
  english: Record<Id, string> | ((id: Id, values: Values) => string),
) {
  return translator<Id, Values>(context, component, () => undefined, english);
}

/**
 * Reads the app's locale from the `carbon.i18n` service, if it gave a valid
 * one, canonicalized.
 */
export function appLocale(context: object) {
  const i18n = i18nFor(context);

  return () => {
    const tag = i18n?.locale;

    if (!tag) {
      return undefined;
    }

    try {
      return Intl.getCanonicalLocales(tag)[0];
    } catch {
      return undefined;
    }
  };
}
