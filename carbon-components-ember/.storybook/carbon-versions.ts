/**
 * The Carbon packages this version is synced with, from the text of
 * pnpm-workspace.yaml, whose `carbon` catalog pins them. The introduction page
 * shows them, in the browser and, through manifests.ts, to agents.
 */
export function carbonVersions(workspace: string) {
  const version = (name: string) => {
    const pinned = workspace.match(
      new RegExp(`^ {4}'${name}': (\\d+\\.\\d+\\.\\d+)$`, 'm'),
    )?.[1];

    if (!pinned) {
      throw new Error(`pnpm-workspace.yaml no longer pins ${name}.`);
    }

    return pinned;
  };

  return {
    react: version('@carbon/react'),
    aiChat: version('@carbon/ai-chat-components'),
    ibmProducts: version('@carbon/ibm-products'),
  };
}
