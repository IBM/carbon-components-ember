// Controls only for the args a story reads: any other would do nothing. The Vite
// plugin in scripts/stackblitz calls `tellReadArgs` at the end of each stories
// file.

import type { ArgTypesEnhancer, Parameters } from 'storybook/internal/types';

/** Tells which args each story reads, by export name, where that's known. */
export function tellReadArgs(
  stories: Record<string, { input: { parameters?: Parameters } }>,
  readArgs: Record<string, string[] | undefined>,
) {
  for (const [name, { input }] of Object.entries(stories)) {
    input.parameters = { ...input.parameters, readArgs: readArgs[name] };
  }
}

/** Takes the control off the other args, which the page still describes. */
export const hideUnreadControls: ArgTypesEnhancer = ({
  argTypes,
  initialArgs,
  parameters,
}) => {
  const readArgs = parameters['readArgs'] as string[] | undefined;

  if (!readArgs) {
    return argTypes;
  }

  // Storybook adds the args that only the story has after this.
  const unread = Object.keys({ ...initialArgs, ...argTypes }).filter(
    (name) => !readArgs.includes(name),
  );

  return {
    ...argTypes,
    ...Object.fromEntries(
      unread.map((name) => [
        name,
        { name, ...argTypes[name], control: { disable: true } },
      ]),
    ),
  };
};
