/**
 * The icons manifest, which the MCP server's `icons-search` tool and the Icon
 * library page read: every icon the package exports, with the names and aliases
 * @carbon/icons gives it.
 */

import { readFileSync } from 'node:fs';

interface CarbonIcon {
  name: string;
  friendlyName: string;
  aliases: string[];
  category: string;
  subcategory: string;
  deprecated?: boolean;
  reason?: string;
  output: { moduleName: string; size: number | 'glyph' }[];
}

const read = (file: string) =>
  readFileSync(new URL(file, import.meta.url), 'utf8');

function createIconsManifest() {
  // Written by `pnpm generate`.
  const modules = new Map(
    [
      ...read('../src/icons.ts').matchAll(
        /default as (\w+) \} from '\.\/components\/icons\/([^']+)\.ts'/g,
      ),
    ].map(([, name = '', module = '']) => [name, module]),
  );
  const metadata = JSON.parse(
    read('../node_modules/@carbon/icons/metadata.json'),
  ) as { icons: CarbonIcon[] };

  const names = new Map(
    metadata.icons.map((icon) => {
      const [first] = icon.output;

      // `TrashCan32` and `ChevronDownGlyph` are `TrashCan` and `ChevronDown`.
      return [
        icon.name,
        first!.moduleName.slice(0, -String(first!.size).length),
      ];
    }),
  );

  const icons = metadata.icons.map((icon) => {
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

/** Gives the Icon library page the manifest's icons. */
export const iconsModule = () => ({
  name: 'carbon:icons',
  resolveId: (id: string) => (id === MODULE ? `\0${MODULE}` : undefined),
  load: (id: string) =>
    id === `\0${MODULE}`
      ? `export default ${JSON.stringify(iconsManifest().icons)};`
      : undefined,
});
