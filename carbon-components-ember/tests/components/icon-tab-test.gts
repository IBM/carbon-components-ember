import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { click, render } from '@ember/test-helpers';
import Tabs from '#src/components/tabs.gts';
import Activity from '#src/components/icons/activity.ts';
import Chat from '#src/components/icons/chat.ts';
import Notification from '#src/components/icons/notification.ts';

module('Integration | Component | IconTab', (hooks) => {
  setupRenderingTest(hooks);

  const tabs = () => Array.from(document.querySelectorAll('[role="tab"]'));

  test('it renders icon-only tabs named by their tooltips', async function (assert) {
    await render(
      <template>
        <Tabs as |TabList TabPanels|>
          <TabList aria-label="Tabs" @iconSize="default" as |Tab IconTab|>
            <IconTab @label="Activity" class="mine"><Activity /></IconTab>
            <IconTab @label="Chat"><Chat /></IconTab>
          </TabList>
          <TabPanels as |TabPanel|>
            <TabPanel>Activity panel</TabPanel>
            <TabPanel>Chat panel</TabPanel>
          </TabPanels>
        </Tabs>
      </template>,
    );

    assert
      .dom('.cds--tabs')
      .hasClass('cds--tabs__icon--default')
      .doesNotHaveClass('cds--tabs__icon--lg');
    const [activity, chat] = tabs();
    assert
      .dom(activity)
      .hasClass('cds--tabs__nav-item--icon-only')
      .hasClass('mine', 'attributes go on the tab');
    assert.dom(activity).doesNotHaveClass('cds--tabs__nav-item--icon-only__20');
    assert
      .dom(activity!.closest('.cds--popover-container'))
      .hasClass('cds--icon-tooltip')
      .hasClass('cds--popover--bottom');
    const name = document.getElementById(
      activity!.getAttribute('aria-labelledby')!,
    );
    assert.dom(name).hasText('Activity');

    await click(chat!);
    assert.dom(chat).hasAria('selected', 'true');
    assert.dom('[role="tabpanel"]:not([hidden])').hasText('Chat panel');
  });

  test('@iconSize="lg" and 20px icons', async function (assert) {
    await render(
      <template>
        <Tabs as |TabList|>
          <TabList aria-label="Tabs" @iconSize="lg" as |Tab IconTab|>
            <IconTab @label="Activity"><Activity @size={{20}} /></IconTab>
          </TabList>
        </Tabs>
      </template>,
    );

    assert
      .dom('.cds--tabs')
      .hasClass('cds--tabs__icon--lg')
      .hasClass('cds--layout--size-lg');
    assert.dom('[role="tab"]').hasClass('cds--tabs__nav-item--icon-only__20');
  });

  test('@badgeIndicator shows a dot, but not on a disabled tab', async function (assert) {
    await render(
      <template>
        <Tabs as |TabList|>
          <TabList aria-label="Tabs" as |Tab IconTab|>
            <IconTab @label="Notifications, new" @badgeIndicator={{true}}>
              <Notification />
            </IconTab>
            <IconTab
              @label="Chat"
              @badgeIndicator={{true}}
              @disabled={{true}}
            ><Chat /></IconTab>
          </TabList>
        </Tabs>
      </template>,
    );

    const [notifications, chat] = tabs();
    assert.dom('.cds--badge-indicator', notifications).exists({ count: 1 });
    assert
      .dom('.cds--badge-indicator', notifications)
      .doesNotHaveClass('cds--badge-indicator--count');
    assert.dom('.cds--badge-indicator', chat).doesNotExist();
  });

  test('@defaultOpen opens the tooltip', async function (assert) {
    await render(
      <template>
        <Tabs as |TabList|>
          <TabList aria-label="Tabs" as |Tab IconTab|>
            <IconTab @label="Activity" @defaultOpen={{true}}>
              <Activity />
            </IconTab>
            <IconTab @label="Chat"><Chat /></IconTab>
          </TabList>
        </Tabs>
      </template>,
    );

    const [activity, chat] = tabs();
    assert
      .dom(activity!.closest('.cds--popover-container'))
      .hasClass('cds--popover--open');
    assert
      .dom(chat!.closest('.cds--popover-container'))
      .doesNotHaveClass('cds--popover--open');
  });
});
