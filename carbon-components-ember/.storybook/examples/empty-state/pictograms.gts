// Each pictogram is imported from its own module: the package's index pulls
// in all ~1,500 of them.
import availability from '@carbon/pictograms/es/availability/index.js';
import cloudBuilderProfessionalServices from '@carbon/pictograms/es/cloud--builder--professional--services/index.js';
import container from '@carbon/pictograms/es/container/index.js';
import doNot from '@carbon/pictograms/es/do-not/index.js';
import doNot02 from '@carbon/pictograms/es/do-not--02/index.js';
import gear from '@carbon/pictograms/es/gear/index.js';
import lock02 from '@carbon/pictograms/es/lock--02/index.js';
import reliability from '@carbon/pictograms/es/reliability/index.js';
import reset from '@carbon/pictograms/es/reset/index.js';
import slider from '@carbon/pictograms/es/slider/index.js';
import visualInspection from '@carbon/pictograms/es/visual--inspection/index.js';
import warning01 from '@carbon/pictograms/es/warning--01/index.js';

import Icon from '../../../src/components/icon.gts';

import type { TOC } from '@ember/component/template-only';
import type {
  IconComponent,
  IconSignature,
  IconType,
} from '../../../src/components/icon.gts';

interface PictogramSignature {
  Args: {
    size?: IconSignature['Args']['size'];
    svgClass?: IconSignature['Args']['svgClass'];
    fill?: IconSignature['Args']['fill'];
    title?: IconSignature['Args']['title'];
    ariaLabel?: IconSignature['Args']['ariaLabel'];
  };
}

// A pictogram is an icon descriptor, so `Icon` draws it. It draws at its own
// size unless given one (64), as `@carbon/pictograms-react`'s do, where an
// icon defaults to 16.
function pictogram(descriptor: Omit<IconType, 'size'>): IconComponent {
  const size = Number(descriptor.attrs['width'] ?? 64);
  // `IconType` has a `size`, which pictograms don't; `Icon` never reads it.
  const icon: IconType = { ...descriptor, size };

  const Pictogram: TOC<PictogramSignature> = <template>
    <Icon
      @icon={{icon}}
      @size={{or @size size}}
      @svgClass={{@svgClass}}
      @fill={{@fill}}
      @title={{@title}}
      @ariaLabel={{@ariaLabel}}
    />
  </template>;

  return Pictogram;
}

export const PICTOGRAM_KEYS = [
  'First use',
  'Error',
  'Warning',
  'Success',
  'No access',
  'Prerequisites',
  'Retry',
  'Offline',
  'Maintenance',
  'Unavailable',
  'Search',
  'Filtered',
] as const;

export type PictogramKey = (typeof PICTOGRAM_KEYS)[number];

export const PICTOGRAMS: Record<PictogramKey, IconComponent> = {
  'First use': pictogram(container),
  Error: pictogram(doNot02),
  Warning: pictogram(warning01),
  Success: pictogram(reliability),
  'No access': pictogram(lock02),
  Prerequisites: pictogram(gear),
  Retry: pictogram(reset),
  Offline: pictogram(availability),
  Maintenance: pictogram(cloudBuilderProfessionalServices),
  Unavailable: pictogram(doNot),
  Search: pictogram(visualInspection),
  Filtered: pictogram(slider),
};
