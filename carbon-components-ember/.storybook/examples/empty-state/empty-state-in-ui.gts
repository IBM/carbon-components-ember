import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';

import Button from '../../../src/components/button.gts';
import DataTable from '../../../src/components/data-table.gts';
import Grid from '../../../src/components/grid.gts';
import Search from '../../../src/components/icons/search.ts';
import Tile from '../../../src/components/tile.gts';
import TableBody from '../../../src/components/table/table-body.gts';
import TableHead from '../../../src/components/table/table-head.gts';
import TableRow from '../../../src/components/table/table-row.gts';
import Content from '../../../src/components/ui-shell/content.gts';
import Header from '../../../src/components/ui-shell/header.gts';
import HeaderContainer from '../../../src/components/ui-shell/header-container.gts';
import HeaderGlobalAction from '../../../src/components/ui-shell/header-global-action.gts';
import HeaderGlobalBar from '../../../src/components/ui-shell/header-global-bar.gts';
import HeaderMenuButton from '../../../src/components/ui-shell/header-menu-button.gts';
import HeaderMenuItem from '../../../src/components/ui-shell/header-menu-item.gts';
import HeaderName from '../../../src/components/ui-shell/header-name.gts';
import HeaderNavigation from '../../../src/components/ui-shell/header-navigation.gts';
import SideNav from '../../../src/components/ui-shell/side-nav.gts';
import SkipToContent from '../../../src/components/ui-shell/skip-to-content.gts';
import { illustration } from './assets.ts';
import EmptyState from './empty-state.gts';

import '#storybook/styles/examples/empty-state.css';

import type { DataTableRenderProps } from '../../../src/components/data-table.gts';

// Carbon React's EmptyStateUnit: three empty states in a page, in a table
// with no search result, a tall tile and two wide ones.

const HEADERS = [
  { key: 'name', header: 'Name' },
  { key: 'protocol', header: 'Protocol' },
  { key: 'port', header: 'Port' },
  { key: 'rule', header: 'Rule' },
];

const ROWS = [
  {
    id: 'a',
    name: 'Load Balancer 1',
    protocol: 'HTTP',
    port: 443,
    rule: 'Round robin',
  },
  {
    id: 'b',
    name: 'Load Balancer 2',
    protocol: 'HTTP',
    port: 80,
    rule: 'DNS delegation',
  },
  {
    id: 'c',
    name: 'Load Balancer 3',
    protocol: 'HTTP',
    port: 3000,
    rule: 'Round robin',
  },
];

const SIDE_NAV_LINKS = [
  'Overview',
  'Assets',
  'Monitoring',
  'Activity',
  'Configuration',
  'Access',
  'Billing',
];

const LEARN_MORE =
  'https://carbondesignsystem.com/patterns/empty-states-pattern/';

export interface EmptyStateInUISignature {
  Args: {
    /** Where every empty state sits in its own container. Defaults to `left`. */
    placement?: 'left' | 'centre';
  };
}

export default class EmptyStateInUI extends Component<EmptyStateInUISignature> {
  // The search is controlled, so the empty state's button can clear it.
  @tracked search = '';

  get isCentre() {
    return this.args.placement === 'centre';
  }

  get notFound() {
    return illustration('not-found');
  }

  get error() {
    return illustration('error');
  }

  get unauthorized() {
    return illustration('unauthorized');
  }

  filter = (table: DataTableRenderProps, event: Event | '', value?: string) => {
    this.search = value ?? '';
    table.onInputChange(event, value);
  };

  clearSearch = (table: DataTableRenderProps) => {
    this.search = '';
    table.onInputChange('', '');
  };

  <template>
    <HeaderContainer as |container|>
      <Header aria-label="IBM Platform">
        <SkipToContent />
        <HeaderMenuButton
          @ariaLabel={{if container.isSideNavExpanded "Close menu" "Open menu"}}
          @isActive={{container.isSideNavExpanded}}
          {{on "click" container.onClickSideNavExpand}}
        />
        <HeaderName @href="#" @prefix="IBM">[Platform]</HeaderName>
        <HeaderNavigation aria-label="IBM Platform">
          <HeaderMenuItem @href="#">Link</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link</HeaderMenuItem>
        </HeaderNavigation>
        <HeaderGlobalBar>
          <HeaderGlobalAction @ariaLabel="Search">
            <Search @size={{20}} />
          </HeaderGlobalAction>
        </HeaderGlobalBar>
        <SideNav
          aria-label="Side navigation"
          @expanded={{container.isSideNavExpanded}}
          @isPersistent={{false}}
          as |SideNavItems|
        >
          <SideNavItems as |SideNavLink|>
            {{#each SIDE_NAV_LINKS as |label|}}
              <SideNavLink @href="#">{{label}}</SideNavLink>
            {{/each}}
          </SideNavItems>
        </SideNav>
      </Header>
      <Content id="main-content">
        <Grid @withRowGap={{true}} as |g|>
          <g.Column @sm={{4}} @md={{6}} @lg={{12}}>
            <DataTable @rows={{ROWS}} @headers={{HEADERS}} as |table|>
              <table.TableContainer
                @title="Assets"
                @description="Search to filter results"
                as |Table|
              >
                <table.TableToolbar
                  aria-label="asset table toolbar"
                  as |ToolbarContent|
                >
                  <ToolbarContent as |ToolbarSearch ToolbarMenu|>
                    <ToolbarSearch
                      @persistent={{true}}
                      @value={{this.search}}
                      @onChange={{fn this.filter table}}
                    />
                    <ToolbarMenu as |Action|>
                      <Action>Action 1</Action>
                      <Action>Action 2</Action>
                    </ToolbarMenu>
                    <Button @kind="primary">Add asset</Button>
                  </ToolbarContent>
                </table.TableToolbar>
                <Table aria-label="assets table">
                  <TableHead>
                    <TableRow>
                      {{#each table.headers key="key" as |header|}}
                        <table.TableHeader
                          @header={{header}}
                        >{{header.header}}</table.TableHeader>
                      {{/each}}
                    </TableRow>
                  </TableHead>
                  <TableBody>
                    {{#each table.rows key="id" as |row|}}
                      <table.TableRow @row={{row}}>
                        {{#each row.cells key="id" as |cell|}}
                          <table.TableCell
                            @cell={{cell}}
                          >{{cell.value}}</table.TableCell>
                        {{/each}}
                      </table.TableRow>
                    {{/each}}
                  </TableBody>
                </Table>
                {{#unless table.rows.length}}
                  <div
                    class="examples-empty-state-story__empty-wrap
                      {{if
                        this.isCentre
                        'examples-empty-state-story__empty-wrap--centre'
                        'examples-empty-state-story__empty-wrap--left'
                      }}"
                  >
                    <EmptyState
                      @illustration={{this.notFound}}
                      @title="No results match the current search"
                      @subtitle="Clear the search field to see all results, or try a different search term."
                      @action={{hash
                        text="Clear search"
                        onClick=(fn this.clearSearch table)
                      }}
                    />
                  </div>
                {{/unless}}
              </table.TableContainer>
            </DataTable>
          </g.Column>

          <g.Column
            @sm={{4}}
            @md={{2}}
            @lg={{4}}
            class="examples-empty-state-story__col--span-2"
          >
            <Tile class="examples-empty-state-story__tile">
              <p class="examples-empty-state-story__tile-label">Label</p>
              <p class="examples-empty-state-story__tile-title">Title</p>
              <div
                class="examples-empty-state-story__tile-empty--vertical
                  {{if
                    this.isCentre
                    'examples-empty-state-story__tile-empty--vertical--centre'
                  }}"
              >
                <EmptyState
                  @size="sm"
                  @illustration={{this.error}}
                  @title="This insight is unavailable"
                  @subtitle="Try loading the page once again after adding an asset."
                  @link={{hash text="Learn more" href=LEARN_MORE}}
                />
              </div>
            </Tile>
          </g.Column>

          {{#each (array 0 1)}}
            <g.Column @sm={{2}} @md={{3}} @lg={{6}}>
              <Tile class="examples-empty-state-story__tile">
                <p class="examples-empty-state-story__tile-label">Label</p>
                <p class="examples-empty-state-story__tile-title">Title</p>
                <div
                  class="examples-empty-state-story__tile-empty--horizontal
                    {{if
                      this.isCentre
                      'examples-empty-state-story__tile-empty--horizontal--centre'
                    }}"
                >
                  <EmptyState
                    @size="sm"
                    @illustration={{this.unauthorized}}
                    @title="You do not have access"
                    @subtitle="Unlock product insights by requesting view access from your admin."
                    @action={{hash text="Request access"}}
                  />
                </div>
              </Tile>
            </g.Column>
          {{/each}}
        </Grid>
      </Content>
    </HeaderContainer>
  </template>
}
