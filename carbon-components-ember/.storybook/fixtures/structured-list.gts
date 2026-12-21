import { concat } from '@ember/helper';

import CheckmarkFilled from '../../src/components/icons/checkmark-filled.ts';
import Layer from '../../src/components/layer.gts';
import StructuredListBody from '../../src/components/structured-list/structured-list-body.gts';
import StructuredListCell from '../../src/components/structured-list/structured-list-cell.gts';
import StructuredListHead from '../../src/components/structured-list/structured-list-head.gts';
import StructuredListWrapper from '../../src/components/structured-list/structured-list-wrapper.gts';

import '#storybook/styles/fixtures/structured-list.css';

import type { TOC } from '@ember/component/template-only';

const SELECTION_ROWS = [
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

interface SelectionListSignature {
  Args: {
    ariaLabel: string;
    isCondensed?: boolean;
    selectedInitialRow?: string;
    /** Prefix for row ids and the input group name. */
    prefix: string;
    /**
     * The radio icons column (rows' `@selection`), as Carbon React's Feature
     * Flag page shows it, instead of the checkmark cell.
     */
    radioIcons?: boolean;
  };
}

// Carbon React's `structuredListBodyRowGenerator(4)` under a header row: each
// row has an input and a checkmark cell, which Carbon shows while it's
// selected.
export const SelectionList: TOC<SelectionListSignature> = <template>
  <StructuredListWrapper
    @selection={{true}}
    @isCondensed={{@isCondensed}}
    @selectedInitialRow={{@selectedInitialRow}}
    aria-label={{@ariaLabel}}
    as |StructuredListRow|
  >
    <StructuredListHead>
      <StructuredListRow @head={{true}} @selection={{@radioIcons}}>
        <StructuredListCell @head={{true}}>Environment</StructuredListCell>
        <StructuredListCell @head={{true}}>Region</StructuredListCell>
        <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
      </StructuredListRow>
    </StructuredListHead>
    <StructuredListBody>
      {{#each SELECTION_ROWS as |row index|}}
        <StructuredListRow
          @id={{concat @prefix "row-" index}}
          @selection={{@radioIcons}}
          as |StructuredListInput|
        >
          <StructuredListCell>{{row.environment}}</StructuredListCell>
          <StructuredListCell>{{row.region}}</StructuredListCell>
          <StructuredListCell>{{row.purpose}}</StructuredListCell>
          <StructuredListInput
            title={{row.environment}}
            name={{concat @prefix "row-0"}}
            aria-label={{row.environment}}
          />
          {{#unless @radioIcons}}
            <StructuredListCell>
              <CheckmarkFilled
                @svgClass="cds--structured-list-svg"
                @ariaLabel="select an option"
              />
            </StructuredListCell>
          {{/unless}}
        </StructuredListRow>
      {{/each}}
    </StructuredListBody>
  </StructuredListWrapper>
</template>;
