import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { service } from '@ember/service';
import { ChatShell, PromptLine } from 'carbon-components-ember/ai-chat';
import { buildCarbonExtensions } from 'carbon-components-ember/ai-chat/prompt-line';
import { SimpleBarChart } from 'carbon-components-ember/charts';
import {
  Button,
  Modal,
  TextInput,
  ToastNotificationList,
} from 'carbon-components-ember/components';
import Add from 'carbon-components-ember/components/icons/add';
import Tabs from 'carbon-components-ember/components/tabs';
import { NoDataEmptyState } from 'carbon-components-ember/ibm-products';
import { Save } from 'carbon-components-ember/icons';
import copyToClipboard from 'carbon-components-ember/modifiers/copy-to-clipboard';
import messages from 'carbon-components-ember/translations/en.json';

import type NotificationService from 'carbon-components-ember/services/notifications';

const keys = ['Qty', 'More'];
const values = [1, 2];

export default class ApplicationTemplate extends Component {
  @service('carbon.notifications') declare notifications: NotificationService;
  @tracked open = false;

  extensions = buildCarbonExtensions({
    command: { trigger: '/', items: [{ id: 'help', label: 'Help' }] },
  });
  closeLabel = messages['carbon.modal.close-button-label'].defaultMessage;

  save = () => this.notifications.success({ title: 'Saved' });
  show = () => (this.open = true);
  hide = () => (this.open = false);

  <template>
    <ToastNotificationList />
    <p id="message">{{this.closeLabel}}</p>
    <TextInput @labelText="Name" />
    <Button
      id="save"
      @renderIcon={{Save}}
      {{on "click" this.save}}
    >Save</Button>
    <Button
      id="open"
      @hasIconOnly={{true}}
      @renderIcon={{Add}}
      @iconDescription="Add"
      {{on "click" this.show}}
    />
    <button type="button" {{copyToClipboard text="text"}}>Copy</button>
    <Modal
      @open={{this.open}}
      @modalHeading="A modal"
      @primaryButtonText="OK"
      @onRequestClose={{this.hide}}
    >Body</Modal>
    <Tabs as |TabList|>
      <TabList aria-label="Tabs" as |Tab|>
        <Tab>One</Tab>
        <Tab>Two</Tab>
      </TabList>
    </Tabs>
    <SimpleBarChart @title="Bars" as |chart|>
      <chart.Axis @axis="left" @title="Sales" />
      <chart.Axis @axis="bottom" @title="Figures" @scaleType="labels" />
      <chart.TabularData @group="Name" @keys={{keys}} @values={{values}} />
    </SimpleBarChart>
    <NoDataEmptyState @title="No data" @subtitle="Nothing here" />
    <ChatShell>
      <:input><PromptLine
          @rich={{true}}
          @extensions={{this.extensions}}
        /></:input>
    </ChatShell>
  </template>
}
