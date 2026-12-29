/**
 * The icons manifest, which the MCP server's `icons-search` tool and the Icon
 * library page read: every icon the package exports, with the names and aliases
 * @carbon/icons gives it.
 */

import { readFileSync } from 'node:fs';

import type { IconType } from '../src/components/icon.gts';

interface CarbonIcon {
  name: string;
  friendlyName: string;
  aliases: string[];
  category: string;
  subcategory: string;
  deprecated?: boolean;
  reason?: string;
  output: {
    moduleName: string;
    size: number | 'glyph';
    descriptor: IconType;
  }[];
}

const read = (file: string) =>
  readFileSync(new URL(file, import.meta.url), 'utf8');

const readIcons = () =>
  (
    JSON.parse(read('../node_modules/@carbon/icons/metadata.json')) as {
      icons: CarbonIcon[];
    }
  ).icons;

function createIconsManifest() {
  // Written by `pnpm generate`.
  const modules = new Map(
    [
      ...read('../src/icons.ts').matchAll(
        /default as (\w+) \} from '\.\/components\/icons\/([^']+)\.ts'/g,
      ),
    ].map(([, name = '', module = '']) => [name, module]),
  );
  const metadata = readIcons();

  const names = new Map(
    metadata.map((icon) => {
      const [first] = icon.output;

      // `TrashCan32` and `ChevronDownGlyph` are `TrashCan` and `ChevronDown`.
      return [
        icon.name,
        first!.moduleName.slice(0, -String(first!.size).length),
      ];
    }),
  );

  const icons = metadata.map((icon) => {
    const name = names.get(icon.name)!;
    const module = modules.get(name);

    if (!module) {
      throw new Error(`src/icons.ts has no ${name}: run \`pnpm generate\`.`);
    }

    return {
      name,
      module,
      title: icon.friendlyName,
      aliases: icon.aliases,
      category: `${icon.category}, ${icon.subcategory}`,
      ...(icon.deprecated && {
        // It calls the icon to use instead by its id, such as `logo--x`.
        deprecated: icon.reason?.replace(
          /\w+(?:-+\w+)+/g,
          (id) => names.get(id) ?? id,
        ),
      }),
    };
  });

  return { v: 1, icons };
}

let manifest: ReturnType<typeof createIconsManifest> | undefined;

/** Built once: @carbon/icons' metadata is 26 MB. */
export const iconsManifest = () => (manifest ??= createIconsManifest());

const MODULE = 'virtual:carbon-icons';

// With each icon's 32px drawing, or its glyph where that's all it has. Importing
// their 2,800 components instead keeps Vite's dev server busy for ten seconds,
// and the story tests with it.
const withDrawings = () => {
  const drawings = readIcons().map(
    ({ output }) =>
      (output.find(({ size }) => size === 32) ?? output[0]!).descriptor,
  );

  return iconsManifest().icons.map((icon, i) => ({
    ...icon,
    drawing: drawings[i]!,
  }));
};

export type LibraryIcon = ReturnType<typeof withDrawings>[number];

/** Gives the Icon library page the manifest's icons. */
export const iconsModule = () => ({
  name: 'carbon:icons',
  resolveId: (id: string) => (id === MODULE ? `\0${MODULE}` : undefined),
  load: (id: string) =>
    id === `\0${MODULE}`
      ? `export default ${JSON.stringify(withDrawings())};`
      : undefined,
});
