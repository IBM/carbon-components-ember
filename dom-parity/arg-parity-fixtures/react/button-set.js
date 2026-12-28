import { memo } from 'react';
import { jsx } from 'react/jsx-runtime';

const ButtonSetBase = ({ stacked = true }) => jsx('div', { stacked });

export const ButtonSet = memo(ButtonSetBase);
