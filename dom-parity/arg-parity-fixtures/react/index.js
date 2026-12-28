// The build that goes with index.d.ts, for the defaults of its props.
import { forwardRef } from 'react';
import { jsx } from 'react/jsx-runtime';

import { ButtonSet as Set } from './button-set.js';
import { defaults } from './defaults.js';

const defaultKind = 'primary';

const Button = forwardRef(
  (
    {
      kind = defaultKind,
      size = defaults.size,
      disabled = false,
      type: buttonType = 'button',
      labelText = '',
      onChange = () => {},
      ...rest
    },
    ref,
  ) => jsx('button', { ref, ...rest }),
);

function Tag(props) {
  const { size = 'md', ...rest } = props;
  return jsx('div', { size, ...rest });
}

export { Button, Set as ButtonSet, Tag };
