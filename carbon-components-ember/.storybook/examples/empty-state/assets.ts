// The illustrations in .storybook/public/examples/empty-state/, which
// Storybook serves from its root: a relative URL works wherever it's deployed.
const FOLDER = 'examples/empty-state';

export type IllustrationKind =
  | 'error'
  | 'no-data'
  | 'no-tags'
  | 'not-found'
  | 'notification'
  | 'unauthorized';

export function illustration(
  kind: IllustrationKind,
  theme: 'light' | 'dark' = 'light',
) {
  return `${FOLDER}/${kind}-${theme}.svg`;
}

export const CUSTOM_ILLUSTRATION = `${FOLDER}/custom-illustration.svg`;

export const ISOMETRIC_ILLUSTRATIONS = {
  'No data': illustration('no-data'),
  'Not found': illustration('not-found'),
  Unauthorized: illustration('unauthorized'),
  Error: illustration('error'),
  Notification: illustration('notification'),
};

export type IsometricKey = keyof typeof ISOMETRIC_ILLUSTRATIONS;
