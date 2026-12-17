/**
 * Copyright IBM Corp. 2025, 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import CarbonTruncatedText from '../-private/truncated-text.gts';
import './truncated-text.scss';

export type { TruncatedTextSignature } from '../-private/truncated-text.gts';

/** Carbon for IBM Products' `preview__TruncatedText`: Carbon React's, with `c4p--` classes. */
export default class TruncatedText extends CarbonTruncatedText {
  blockClass = 'c4p--truncated-text';
  componentName = undefined;
}
