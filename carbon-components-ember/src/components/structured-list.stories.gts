import { concat } from '@ember/helper';
import { trackedObject } from '@ember/reactive/collections';
import { expect } from 'storybook/test';

import {
  SELECTION_ROWS,
  WithLayer,
} from '#storybook/fixtures/structured-list.gts';
import preview from '#storybook/preview.ts';
import CheckmarkFilled from './icons/checkmark-filled.ts';
import Pagination from './pagination.gts';
import Search from './search.gts';
import StructuredListBody from './structured-list/structured-list-body.gts';
import StructuredListCell from './structured-list/structured-list-cell.gts';
import StructuredListHead from './structured-list/structured-list-head.gts';
import StructuredListWrapper from './structured-list/structured-list-wrapper.gts';
import StructuredListSkeleton from './structured-list-skeleton.gts';

import '#storybook/styles/structured-list.css';

import type { PaginationChange } from './pagination.gts';

// Ember-only stories: `Condensed`, `Flush` and `WithSearchAndPagination`.

type StoryArgs = {
  'aria-label': string;
  isCondensed: boolean;
  isFlush: boolean;
  selectedInitialRow?: string;
  rowCount?: number;
};

const meta = preview.type<{ args: StoryArgs }>().meta({
  title: 'Components/StructuredList',
  component: StructuredListWrapper,
  parameters: {
    docs: {
      description: {
        component: `Structured lists group related content, such as terms and their definitions, in rows and columns. Build one from Carbon React's parts, imported from \`carbon-components-ember/components\`: \`StructuredListWrapper\` yields the \`StructuredListRow\`, which goes in a \`StructuredListHead\` (with \`@head\`) or \`StructuredListBody\` and holds \`StructuredListCell\`s.

For a list the user picks one row from, give the wrapper \`@selection\`, each body row an \`@id\`, and each row the \`StructuredListInput\` it yields: a visually hidden radio for the keyboard, whose \`{{on "change"}}\` tells you the chosen row's \`@id\` (its \`value\`). A click on the row selects it too. \`@selectedInitialRow\` selects a row at first. Give a row \`@selection\` to show a radio icon in it.

\`\`\`gts
<StructuredListWrapper @selection={{true}} aria-label="Environments" as |StructuredListRow|>
  <StructuredListBody>
    <StructuredListRow @id="production" as |StructuredListInput|>
      <StructuredListCell>Production</StructuredListCell>
      <StructuredListInput aria-label="Production" {{on "change" this.choose}} />
    </StructuredListRow>
  </StructuredListBody>
</StructuredListWrapper>
\`\`\`

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/structured-list/structured-list-wrapper.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/structured-list/usage) | [Accessibility](https://www.carbondesignsystem.com/components/structured-list/accessibility)`,
      },
    },
  },
  args: {
    'aria-label': 'Service status',
    isCondensed: false,
    isFlush: false,
  },
  render: (args: StoryArgs) => <template>
    <StructuredListWrapper
      @isCondensed={{args.isCondensed}}
      @isFlush={{args.isFlush}}
      aria-label={{args.aria-label}}
      as |StructuredListRow|
    >
      <StructuredListHead>
        <StructuredListRow @head={{true}}>
          <StructuredListCell @head={{true}}>Service</StructuredListCell>
          <StructuredListCell @head={{true}}>Status</StructuredListCell>
          <StructuredListCell @head={{true}}>Description</StructuredListCell>
        </StructuredListRow>
      </StructuredListHead>
      <StructuredListBody>
        <StructuredListRow>
          <StructuredListCell @noWrap={{true}}>API gateway</StructuredListCell>
          <StructuredListCell>Online</StructuredListCell>
          <StructuredListCell>
            Routes and secures application traffic across environments.
          </StructuredListCell>
        </StructuredListRow>
        <StructuredListRow>
          <StructuredListCell @noWrap={{true}}>Data warehouse</StructuredListCell>
          <StructuredListCell>Maintenance</StructuredListCell>
          <StructuredListCell>
            Scheduled maintenance begins Friday at 22:00 UTC.
          </StructuredListCell>
        </StructuredListRow>
      </StructuredListBody>
    </StructuredListWrapper>
  </template>,
});

export const Default = meta.story({
  parameters: {
    docs: {
      description: {
        story:
          '`StructuredListWrapper` holds a `StructuredListHead` and a `StructuredListBody` of `StructuredListRow`s, each with its `StructuredListCell`s.',
      },
    },
    controls: { include: ['aria-label', 'isCondensed', 'isFlush'] },
  },
});

const selectionList = (args: StoryArgs) => <template>
  <StructuredListWrapper
    @selection={{true}}
    @isCondensed={{args.isCondensed}}
    @selectedInitialRow={{args.selectedInitialRow}}
    aria-label={{args.aria-label}}
    as |StructuredListRow|
  >
    <StructuredListHead>
      <StructuredListRow @head={{true}}>
        <StructuredListCell @head={{true}}>Environment</StructuredListCell>
        <StructuredListCell @head={{true}}>Region</StructuredListCell>
        <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
      </StructuredListRow>
    </StructuredListHead>
    <StructuredListBody>
      {{#each SELECTION_ROWS as |row index|}}
        <StructuredListRow @id={{concat "row-" index}} as |StructuredListInput|>
          <StructuredListCell>{{row.environment}}</StructuredListCell>
          <StructuredListCell>{{row.region}}</StructuredListCell>
          <StructuredListCell>{{row.purpose}}</StructuredListCell>
          <StructuredListInput
            title={{row.environment}}
            name="row-0"
            aria-label={{row.environment}}
          />
          <StructuredListCell>
            <CheckmarkFilled
              @svgClass="cds--structured-list-svg"
              @ariaLabel="select an option"
            />
          </StructuredListCell>
        </StructuredListRow>
      {{/each}}
    </StructuredListBody>
  </StructuredListWrapper>
</template>;

export const Selection = meta.story({
  args: {
    'aria-label': 'Deployment environments',
  },
  parameters: {
    controls: { include: ['aria-label', 'isCondensed'] },
  },
  render: selectionList,
});

Selection.test('selects the clicked row', async ({ canvas, userEvent }) => {
  const staging = canvas.getByRole('radio', { name: 'Staging' });

  await expect(staging).not.toBeChecked();

  await userEvent.click(canvas.getByText('Dallas'));
  await expect(staging).toBeChecked();
  await expect(staging.closest('[role="row"]')).toHaveClass(
    'cds--structured-list-row--selected',
  );

  await userEvent.click(canvas.getByText('London'));
  await expect(staging).not.toBeChecked();
  await expect(
    canvas.getByRole('radio', { name: 'Development' }),
  ).toBeChecked();
});

export const InitialSelection = meta.story({
  args: {
    'aria-label': 'Deployment environments',
    selectedInitialRow: 'row-2',
  },
  argTypes: {
    selectedInitialRow: {
      control: { type: 'select' },
      options: ['row-0', 'row-1', 'row-2', 'row-3'],
    },
  },
  parameters: {
    docs: {
      description: {
        story:
          '`@selectedInitialRow` on `StructuredListWrapper` selects the row whose `@id` it names, with `@selection`, when the list renders.',
      },
    },
    controls: {
      include: ['aria-label', 'isCondensed', 'selectedInitialRow'],
    },
  },
  render: selectionList,
});

InitialSelection.test('seeds the selected row', async ({ canvas }) => {
  await expect(
    canvas.getByRole('radio', { name: 'Development' }),
  ).toBeChecked();
});

export const WithBackgroundLayer = meta.story({
  args: {
    'aria-label': 'Deployment environments',
  },
  parameters: {
    controls: { include: ['aria-label', 'isCondensed'] },
  },
  render: (args: StoryArgs) => <template>
    <WithLayer as |layer|>
      <StructuredListWrapper
        @selection={{true}}
        @isCondensed={{args.isCondensed}}
        aria-label={{args.aria-label}}
        as |StructuredListRow|
      >
        <StructuredListHead>
          <StructuredListRow @head={{true}}>
            <StructuredListCell @head={{true}}>Environment</StructuredListCell>
            <StructuredListCell @head={{true}}>Region</StructuredListCell>
            <StructuredListCell @head={{true}}>Purpose</StructuredListCell>
          </StructuredListRow>
        </StructuredListHead>
        <StructuredListBody>
          {{#each SELECTION_ROWS as |row index|}}
            <StructuredListRow
              @id={{concat "layer-" layer "-row-" index}}
              as |StructuredListInput|
            >
              <StructuredListCell>{{row.environment}}</StructuredListCell>
              <StructuredListCell>{{row.region}}</StructuredListCell>
              <StructuredListCell>{{row.purpose}}</StructuredListCell>
              <StructuredListInput
                title={{row.environment}}
                name={{concat "layer-" layer "-row-0"}}
                aria-label={{row.environment}}
              />
              <StructuredListCell>
                <CheckmarkFilled
                  @svgClass="cds--structured-list-svg"
                  @ariaLabel="select an option"
                />
              </StructuredListCell>
            </StructuredListRow>
          {{/each}}
        </StructuredListBody>
      </StructuredListWrapper>
    </WithLayer>
  </template>,
});

export const Condensed = Default.extend({
  args: {
    isCondensed: true,
  },
  parameters: {
    docs: {
      description: {
        story: '`@isCondensed` gives the rows less padding.',
      },
    },
  },
});

export const Flush = Default.extend({
  args: {
    isFlush: true,
  },
  parameters: {
    docs: {
      description: {
        story:
          "`@isFlush` removes the outer columns' side padding. It has no effect with `@selection`.",
      },
    },
  },
});

const SERVICES = [
  { service: 'API gateway', status: 'Online', region: 'Frankfurt' },
  { service: 'Data warehouse', status: 'Maintenance', region: 'Dallas' },
  { service: 'Identity', status: 'Online', region: 'London' },
  { service: 'Message queue', status: 'Online', region: 'Sydney' },
  { service: 'Object storage', status: 'Degraded', region: 'Tokyo' },
  { service: 'Search index', status: 'Online', region: 'Frankfurt' },
  { service: 'Billing', status: 'Online', region: 'Dallas' },
  { service: 'Notifications', status: 'Offline', region: 'London' },
];

const PAGE_SIZES = [5, 10];

interface ServiceQuery {
  query: string;
  page: number;
  pageSize: number;
}

const matching = (query: string) =>
  SERVICES.filter(({ service, region }) =>
    `${service} ${region}`.toLowerCase().includes(query.trim().toLowerCase()),
  );

const onPage = (services: typeof SERVICES, { page, pageSize }: ServiceQuery) =>
  services.slice((page - 1) * pageSize, page * pageSize);

export const WithSearchAndPagination = meta.story({
  args: {
    'aria-label': 'Services',
  },
  parameters: {
    controls: { include: ['aria-label'] },
    docs: {
      description: {
        story:
          'A list the user filters with `Search` and pages through with `Pagination`. The story keeps the term, page and page size, and renders the rows that match on the current page.',
      },
    },
  },
  render: (args: StoryArgs) => {
    const state = trackedObject<ServiceQuery>({
      query: '',
      page: 1,
      pageSize: 5,
    });

    const search = (event: Event) => {
      state.query = (event.target as HTMLInputElement).value;
      state.page = 1;
    };

    const turnPage = ({ page, pageSize }: PaginationChange) => {
      state.page = page;
      state.pageSize = pageSize;
    };

    return <template>
      <Search
        @labelText="Filter services"
        placeholder="Filter by service or region"
        {{on "input" search}}
      />
      {{#let (matching state.query) as |services|}}
        <StructuredListWrapper
          aria-label={{args.aria-label}}
          as |StructuredListRow|
        >
          <StructuredListHead>
            <StructuredListRow @head={{true}}>
              <StructuredListCell @head={{true}}>Service</StructuredListCell>
              <StructuredListCell @head={{true}}>Status</StructuredListCell>
              <StructuredListCell @head={{true}}>Region</StructuredListCell>
            </StructuredListRow>
          </StructuredListHead>
          <StructuredListBody>
            {{#each (onPage services state) as |row|}}
              <StructuredListRow>
                <StructuredListCell
                  @noWrap={{true}}
                >{{row.service}}</StructuredListCell>
                <StructuredListCell>{{row.status}}</StructuredListCell>
                <StructuredListCell>{{row.region}}</StructuredListCell>
              </StructuredListRow>
            {{/each}}
          </StructuredListBody>
        </StructuredListWrapper>
        <Pagination
          @page={{state.page}}
          @pageSize={{state.pageSize}}
          @pageSizes={{PAGE_SIZES}}
          @totalItems={{services.length}}
          @onChange={{turnPage}}
        />
      {{/let}}
    </template>;
  },
});

WithSearchAndPagination.test(
  'filters the rows and pages through them',
  async ({ canvas, userEvent }) => {
    // The first row is the header.
    const rows = () => canvas.getAllByRole('row').slice(1);

    await expect(rows()).toHaveLength(5);
    await userEvent.click(canvas.getByRole('button', { name: 'Next page' }));
    await expect(rows()).toHaveLength(3);

    await userEvent.type(canvas.getByRole('searchbox'), 'london');
    await expect(rows().map((row) => row.textContent?.trim())).toEqual([
      expect.stringContaining('Identity'),
      expect.stringContaining('Notifications'),
    ]);
  },
);

export const Skeleton = meta.story({
  args: {
    rowCount: 5,
  },
  parameters: {
    controls: { include: ['rowCount'] },
    docs: {
      description: {
        story:
          '`StructuredListSkeleton` stands in for the list while its content loads.',
      },
    },
  },
  render: (args: StoryArgs) => <template>
    <div class="structured-list-story__skeleton">
      <StructuredListSkeleton @rowCount={{args.rowCount}} />
    </div>
  </template>,
});
