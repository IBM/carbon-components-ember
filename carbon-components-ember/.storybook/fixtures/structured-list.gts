import Layer from '../../src/components/layer.gts';

import '#storybook/styles/fixtures/structured-list.css';

import type { TOC } from '@ember/component/template-only';

// The rows of Carbon React's `structuredListBodyRowGenerator(4)`.
export const SELECTION_ROWS = [
  {
    environment: 'Production',
    region: 'Frankfurt',
    purpose: 'Runs customer-facing services',
  },
  {
    environment: 'Staging',
    region: 'Dallas',
    purpose: 'Validates releases before deployment',
  },
  {
    environment: 'Development',
    region: 'London',
    purpose: 'Supports feature development and integration',
  },
  {
    environment: 'Disaster recovery',
    region: 'Sydney',
    purpose: 'Provides a standby recovery environment',
  },
];

// Carbon React's `WithLayer` storybook template: the content on the
// background, then on two nested layers. Yields the layer index so each copy
// can use its own row ids and input names.
export const WithLayer: TOC<{ Blocks: { default: [number] } }> = <template>
  <div class="fixtures-structured-list-story__annotation">
    {{yield 0}}
  </div>
  <Layer @withBackground={{true}}>
    <div class="fixtures-structured-list-story__annotation">
      {{yield 1}}
    </div>
    <Layer @withBackground={{true}}>
      <div class="fixtures-structured-list-story__annotation">
        {{yield 2}}
      </div>
    </Layer>
  </Layer>
</template>;
