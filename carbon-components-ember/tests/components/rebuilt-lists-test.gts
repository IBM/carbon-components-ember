import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, findAll, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { LineChart as CarbonLineChart } from '@carbon/charts';
import CardFooter from '#src/components/ai-chat/card-footer.gts';
import ChatPanel from '#src/components/ai-chat/chat-panel.gts';
import ChatShell from '#src/components/ai-chat/chat-shell.gts';
import Toolbar from '#src/components/ai-chat/toolbar.gts';
import WorkspaceShellFooter from '#src/components/ai-chat/workspace-shell-footer.gts';
import ButtonSet from '#src/components/button-set.gts';
import LineChart from '#src/components/charts/line-chart.gts';
import ComposedModal from '#src/components/composed-modal.gts';
import Dialog from '#src/components/dialog.gts';
import Checkmark from '#src/components/icons/checkmark.ts';
import Menu from '#src/components/menu.gts';
import Modal from '#src/components/modal.gts';
import SidePanel from '#src/components/side-panel.gts';
import Tabs from '#src/components/tabs.gts';
import Tearsheet from '#src/components/tearsheet.gts';
import HeaderMenu from '#src/components/ui-shell/header-menu.gts';
import SideNavMenu from '#src/components/ui-shell/side-nav-menu.gts';

import type { ComponentLike } from '@glint/template';
import type { ChartData } from '#src/components/charts/-components/chart.gts';

/** Builds a list of two buttons, anew after each `next`. */
class Steps {
  @tracked count = 0;

  next = () => {
    this.count += 1;
  };

  /** A list `build` makes of a label and a click handler for each button. */
  list<T>(build: (label: string, onClick: () => void) => T) {
    const read = () => {
      void this.count;

      return [build('Back', () => {}), build('Next', this.next)];
    };

    return {
      get buttons() {
        return read();
      },
    };
  }
}

interface Case {
  component: (steps: Steps) => ComponentLike;
  /** The list's buttons. */
  buttons: string;
}

const secondary = (buttonText: string, onClick: () => void) => ({
  buttonText,
  onClick,
});
const action = (label: string, onClick: () => void) => ({ label, onClick });

const cases: Record<string, Case> = {
  Modal: {
    component: (steps) => {
      const list = steps.list(secondary);

      return <template>
        <Modal
          @open={{true}}
          @modalHeading="Steps"
          @primaryButtonText="Save"
          @secondaryButtons={{list.buttons}}
        />
      </template>;
    },
    buttons: '.cds--btn--secondary',
  },
  ModalFooter: {
    component: (steps) => {
      const list = steps.list(secondary);

      return <template>
        <ComposedModal @open={{true}} as |ModalHeader ModalBody ModalFooter|>
          <ModalHeader @title="Steps" />
          <ModalBody>Content</ModalBody>
          <ModalFooter
            @primaryButtonText="Save"
            @secondaryButtons={{list.buttons}}
          />
        </ComposedModal>
      </template>;
    },
    buttons: '.cds--btn--secondary',
  },
  DialogFooter: {
    component: (steps) => {
      const list = steps.list(secondary);

      return <template>
        <Dialog @open={{true}} aria-label="Steps" as |D|>
          <D.Footer @secondaryButtons={{list.buttons}} />
        </Dialog>
      </template>;
    },
    buttons: '.cds--btn--secondary',
  },
  TearsheetFooter: {
    component: (steps) => {
      const list = steps.list(action);

      return <template>
        <Tearsheet @open={{true}} aria-label="Steps">
          <:body as |Body|><Body>Content</Body></:body>
          <:footer as |Footer|><Footer @actions={{list.buttons}} /></:footer>
        </Tearsheet>
      </template>;
    },
    buttons: '.cds--tearsheet__footer .cds--btn',
  },
  "SidePanel's actions": {
    component: (steps) => {
      const list = steps.list(action);

      return <template>
        <SidePanel @open={{true}} @title="Steps" @actions={{list.buttons}}>
          Content
        </SidePanel>
      </template>;
    },
    buttons: '.cds--action-set__action-button',
  },
  "SidePanel's toolbar": {
    component: (steps) => {
      const list = steps.list((label, onClick) => ({
        label,
        onClick,
        leading: true,
      }));

      return <template>
        <SidePanel
          @open={{true}}
          @title="Steps"
          @actionToolbarButtons={{list.buttons}}
        >
          Content
        </SidePanel>
      </template>;
    },
    buttons: '.cds--side-panel__action-toolbar-button',
  },
  'AI Chat CardFooter': {
    component: (steps) => {
      const list = steps.list((label, onClick) => ({
        id: label,
        label,
        onClick,
      }));

      return <template><CardFooter @actions={{list.buttons}} /></template>;
    },
    buttons: '.cds-aichat-card-footer__actions .cds--btn',
  },
  "AI Chat CardFooter's icon buttons": {
    component: (steps) => {
      const list = steps.list((label, onClick) => ({
        id: label,
        label: '',
        tooltipText: label,
        icon: Checkmark,
        onClick,
      }));

      return <template><CardFooter @actions={{list.buttons}} /></template>;
    },
    buttons: '.cds-aichat-card-footer__icon-actions .cds--btn',
  },
  'AI Chat Toolbar': {
    component: (steps) => {
      const list = steps.list((text, onClick) => ({
        text,
        icon: Checkmark,
        onClick,
      }));

      return <template><Toolbar @actions={{list.buttons}} /></template>;
    },
    buttons: '.cds-aichat-toolbar__actions-container .cds--btn',
  },
  'AI Chat WorkspaceShellFooter': {
    component: (steps) => {
      const list = steps.list((label) => ({ label }));

      return <template>
        <WorkspaceShellFooter
          @actions={{list.buttons}}
          @onClick={{steps.next}}
        />
      </template>;
    },
    buttons: '.cds-aichat-workspace-shell__footer .cds--btn',
  },
};

// Apps often build these arrays in a getter, so any change it reads makes new
// objects. React and Lit key the items, which keeps their elements.
module('Integration | buttons from an array built anew', (hooks) => {
  setupRenderingTest(hooks);

  for (const [name, { component, buttons }] of Object.entries(cases)) {
    test(`${name} keeps them, and focus`, async function (assert) {
      const steps = new Steps();
      const Component = component(steps);

      await render(<template><Component /></template>);

      const before = findAll(buttons);

      assert.strictEqual(before.length, 2);
      await click(before[1]!);
      assert.strictEqual(steps.count, 1, 'the click reached the list');

      const after = findAll(buttons);

      assert.true(
        after.length === 2 && after.every((button, i) => button === before[i]),
        'the same elements',
      );
      assert.strictEqual(document.activeElement, before[1], 'focus stays');
    });
  }
});

/** Two items, one of them marked, as new objects each time the mark moves. */
class Items {
  @tracked marked = 'a';

  get all() {
    const { marked } = this;

    return ['a', 'b'].map((id) => ({
      id,
      label: id,
      marked: id === marked,
      kind: id === marked ? ('primary' as const) : ('secondary' as const),
      icon: marked === 'b' ? Checkmark : undefined,
      role: marked === 'b' ? ('menuitemradio' as const) : ('menuitem' as const),
      secondaryLabel: marked === 'b' ? id : undefined,
      values: id === marked ? [1, 2] : [3, 4],
    }));
  }
}

const byText = (selector: string) =>
  Object.fromEntries(
    findAll(selector).map((el) => [el.textContent?.trim(), el]),
  );

// Keyed by position, a button would turn into another action.
module('Integration | buttons a component sorts', (hooks) => {
  setupRenderingTest(hooks);

  test('a SidePanel moves its buttons with their actions', async function (assert) {
    const items = new Items();
    const button = '.cds--action-set__action-button';

    await render(
      <template>
        <SidePanel @open={{true}} @title="Steps" @actions={{items.all}}>
          Content
        </SidePanel>
      </template>,
    );

    const before = byText(button);

    assert.deepEqual(Object.keys(before), ['b', 'a'], 'the primary is last');

    items.marked = 'b';
    await settled();

    const after = byText(button);

    assert.deepEqual(Object.keys(after), ['a', 'b']);
    assert.strictEqual(after['a'], before['a']);
    assert.strictEqual(after['b'], before['b']);
  });

  test('a WorkspaceShellFooter moves its buttons with their actions', async function (assert) {
    const items = new Items();
    const button = '.cds-aichat-workspace-shell__footer .cds--btn';

    await render(
      <template><WorkspaceShellFooter @actions={{items.all}} /></template>,
    );

    const before = byText(button);

    items.marked = 'b';
    await settled();

    const after = byText(button);

    assert.notDeepEqual(Object.keys(after), Object.keys(before), 'sorted');
    assert.strictEqual(after['a'], before['a']);
    assert.strictEqual(after['b'], before['b']);
  });
});

const KEYS = ['x', 'y'];

// A parent that reads its children's arguments itself does so before the
// `{{#each}}` has given them their new objects, which Ember throws on.
module('Integration | parts from a keyed list built anew', (hooks) => {
  setupRenderingTest(hooks);

  test('a fluid ButtonSet sorts its buttons again', async function (assert) {
    const items = new Items();

    await render(
      <template>
        <ButtonSet @fluid={{true}} as |Button|>
          {{#each items.all key="id" as |item|}}
            <Button @kind={{item.kind}}>{{item.id}}</Button>
          {{/each}}
        </ButtonSet>
      </template>,
    );

    const order = () => findAll('.cds--btn').map((el) => el.textContent);

    assert.deepEqual(order(), ['b', 'a'], 'the primary button is last');

    items.marked = 'b';
    await settled();
    assert.deepEqual(order(), ['a', 'b']);
  });

  test('a Menu makes room for icons and selected items', async function (assert) {
    const items = new Items();

    await render(
      <template>
        <Menu @open={{true}} @label="Actions" as |MenuItem|>
          {{#each items.all key="id" as |item|}}
            <MenuItem
              @label={{item.id}}
              @renderIcon={{item.icon}}
              @role={{item.role}}
            />
          {{/each}}
        </Menu>
      </template>,
    );

    const menu = '.cds--menu';

    assert
      .dom(menu, document.body)
      .doesNotHaveClass('cds--menu--with-icons')
      .doesNotHaveClass('cds--menu--with-selectable-items');

    items.marked = 'b';
    await settled();
    assert
      .dom(menu, document.body)
      .hasClass('cds--menu--with-icons')
      .hasClass('cds--menu--with-selectable-items');
  });

  test('contained Tabs grow for secondary labels', async function (assert) {
    const items = new Items();

    await render(
      <template>
        <Tabs as |TabList|>
          <TabList @contained={{true}} aria-label="Steps" as |Tab|>
            {{#each items.all key="id" as |item|}}
              <Tab @secondaryLabel={{item.secondaryLabel}}>{{item.id}}</Tab>
            {{/each}}
          </TabList>
        </Tabs>
      </template>,
    );

    assert.dom('.cds--tabs').doesNotHaveClass('cds--tabs--tall');

    items.marked = 'b';
    await settled();
    assert.dom('.cds--tabs').hasClass('cds--tabs--tall');
  });

  test('a HeaderMenu and a SideNavMenu follow their current item', async function (assert) {
    const items = new Items();
    const isCurrent = (id: string) => id === items.marked;

    await render(
      <template>
        {{#each items.all key="id" as |group|}}
          <ul>
            <HeaderMenu
              @menuLinkName={{group.id}}
              data-test-header={{group.id}}
              as |HeaderMenuItem|
            >
              {{#each items.all key="id" as |item|}}
                <HeaderMenuItem
                  @href="#"
                  @isActive={{if (isCurrent group.id) item.marked false}}
                >{{item.id}}</HeaderMenuItem>
              {{/each}}
            </HeaderMenu>
            <SideNavMenu
              @title={{group.id}}
              data-test-side={{group.id}}
              as |SideNavMenuItem|
            >
              {{#each items.all key="id" as |item|}}
                <SideNavMenuItem
                  @href="#"
                  @isActive={{if (isCurrent group.id) item.marked false}}
                >{{item.id}}</SideNavMenuItem>
              {{/each}}
            </SideNavMenu>
          </ul>
        {{/each}}
      </template>,
    );

    const header = '.cds--header__menu-title.cds--header__menu-item--current';
    const side = 'cds--side-nav__item--active';

    assert.dom(`[data-test-header="a"] ${header}`).exists();
    assert.dom(`[data-test-header="b"] ${header}`).doesNotExist();
    assert.dom('[data-test-side="a"]').hasClass(side);
    assert.dom('[data-test-side="b"]').doesNotHaveClass(side);

    items.marked = 'b';
    await settled();
    assert.dom(`[data-test-header="a"] ${header}`).doesNotExist();
    assert.dom(`[data-test-header="b"] ${header}`).exists();
    assert.dom('[data-test-side="a"]').doesNotHaveClass(side);
    assert.dom('[data-test-side="b"]').hasClass(side);
  });

  test('a chart draws the new data', async function (assert) {
    const items = new Items();
    const data: unknown[] = [];

    // Records the data the chart is given.
    class RecordingChart extends CarbonLineChart {
      constructor(...args: ConstructorParameters<typeof CarbonLineChart>) {
        super(...args);

        const { model } = this;
        const setData = model.setData.bind(model);

        model.setData = (points: ChartData[]) => {
          data.push(points.map(({ group, value }) => `${group}${value}`));
          setData(points);
        };
      }
    }

    class RecordingLineChart extends LineChart {
      ChartClass = RecordingChart;
    }

    await render(
      <template>
        <RecordingLineChart as |chart|>
          <chart.Axis @axis="left" @title="Sold" />
          <chart.Axis @axis="bottom" @title="Item" @scaleType="labels" />
          {{#each items.all key="id" as |item|}}
            <chart.TabularData
              @group={{item.id}}
              @keys={{KEYS}}
              @values={{item.values}}
            />
          {{/each}}
        </RecordingLineChart>
      </template>,
    );

    items.marked = 'b';
    await settled();
    assert.deepEqual(data.at(-1), ['a3', 'a4', 'b1', 'b2']);
  });

  test('a ChatShell shows the panel that opened', async function (assert) {
    const items = new Items();

    await render(
      <template>
        <ChatShell>
          <:messages>Messages</:messages>
          <:panels>
            {{#each items.all key="id" as |item|}}
              <ChatPanel @open={{item.marked}} data-test-panel={{item.id}} />
            {{/each}}
          </:panels>
        </ChatShell>
      </template>,
    );

    const open = 'cds-aichat-panel--open';

    assert.dom('[data-test-panel="a"]').hasClass(open);
    assert.dom('[data-test-panel="b"]').doesNotHaveClass(open);

    items.marked = 'b';
    await settled();
    assert.dom('[data-test-panel="a"]').doesNotHaveClass(open);
    assert
      .dom('[data-test-panel="b"]')
      .hasClass(open)
      .doesNotHaveAttribute('inert');
  });
});
