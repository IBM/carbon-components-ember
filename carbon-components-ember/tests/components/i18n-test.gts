import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import {
  blur,
  click,
  fillIn,
  find,
  findAll,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
  waitUntil,
} from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { IntlMessageFormat } from 'intl-messageformat';
import Accordion from '#src/components/accordion.gts';
import AiChatCodeSnippet from '#src/components/ai-chat/code-snippet.gts';
import AiChatTable from '#src/components/ai-chat/table.gts';
import AudioPlayer from '#src/components/ai-chat/audio-player.gts';
import CardSteps from '#src/components/ai-chat/card-steps.gts';
import ChainOfThought from '#src/components/ai-chat/chain-of-thought.gts';
import ChainOfThoughtToggle from '#src/components/ai-chat/chain-of-thought-toggle.gts';
import ChatHeader from '#src/components/ai-chat/chat-header.gts';
import ChatPanel from '#src/components/ai-chat/chat-panel.gts';
import ChatShell from '#src/components/ai-chat/chat-shell.gts';
import ErrorMessage from '#src/components/ai-chat/error-message.gts';
import Feedback from '#src/components/ai-chat/feedback.gts';
import FeedbackButtons from '#src/components/ai-chat/feedback-buttons.gts';
import FileUploads from '#src/components/ai-chat/file-uploads.gts';
import Markdown from '#src/components/ai-chat/markdown.gts';
import PromptLineAutocomplete from '#src/components/ai-chat/prompt-line-autocomplete.gts';
import ReasoningStepsToggle from '#src/components/ai-chat/reasoning-steps-toggle.gts';
import SessionShell from '#src/components/ai-chat/session-shell.gts';
import ToolCallData from '#src/components/ai-chat/tool-call-data.gts';
import Transcript from '#src/components/ai-chat/transcript.gts';
import VideoPlayer from '#src/components/ai-chat/video-player.gts';
import AILabel from '#src/components/ai-label.gts';
import Breadcrumb from '#src/components/breadcrumb.gts';
import CardActions from '#src/components/card/card-actions.gts';
import CodeSnippet from '#src/components/code-snippet.gts';
import ComboBox from '#src/components/combo-box.gts';
import Button from '#src/components/button.gts';
import ComboButton from '#src/components/combo-button.gts';
import ComposedModal from '#src/components/composed-modal.gts';
import Carousel from '#src/components/ai-chat/carousel.gts';
import ConversationalSearchShell from '#src/components/ai-chat/conversational-search-shell.gts';
import Copy from '#src/components/copy.gts';
import CopyButton from '#src/components/copy-button.gts';
import DataTable from '#src/components/data-table.gts';
import DataTableSkeleton from '#src/components/data-table-skeleton.gts';
import DatePicker from '#src/components/date-picker.gts';
import Dialog from '#src/components/dialog.gts';
import DismissibleTag from '#src/components/dismissible-tag.gts';
import Dropdown from '#src/components/dropdown.gts';
import FileUploaderButton from '#src/components/file-uploader/file-uploader-button.gts';
import FileUploaderDropContainer from '#src/components/file-uploader/file-uploader-drop-container.gts';
import FileUploaderItem from '#src/components/file-uploader/file-uploader-item.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import InlineLoading from '#src/components/inline-loading.gts';
import InlineNotification from '#src/components/notification/inline-notification.gts';
import Loading from '#src/components/loading.gts';
import Modal from '#src/components/modal.gts';
import MultiSelect from '#src/components/multi-select.gts';
import NumberInput from '#src/components/number-input.gts';
import OverflowMenu from '#src/components/overflow-menu.gts';
import PageHeader from '#src/components/page-header.gts';
import Pagination from '#src/components/pagination.gts';
import PaginationNav from '#src/components/pagination-nav.gts';
import PasswordInput from '#src/components/password-input.gts';
import PreviewDatePicker from '#src/components/preview-date-picker.gts';
import ProgressIndicator from '#src/components/progress-indicator.gts';
import ProgressBar from '#src/components/progress-bar.gts';
import Resizer from '#src/components/resizer.gts';
import Search from '#src/components/search.gts';
import Select from '#src/components/select.gts';
import SidePanel from '#src/components/side-panel.gts';
import SideNavFooter from '#src/components/ui-shell/side-nav-footer.gts';
import SkipToContent from '#src/components/ui-shell/skip-to-content.gts';
import Slider from '#src/components/slider.gts';
import SliderSkeleton from '#src/components/slider-skeleton.gts';
import StructuredListCell from '#src/components/structured-list/structured-list-cell.gts';
import StructuredListHead from '#src/components/structured-list/structured-list-head.gts';
import StructuredListWrapper from '#src/components/structured-list/structured-list-wrapper.gts';
import Add from '#src/components/icons/add.ts';
import TableBody from '#src/components/table/table-body.gts';
import TableHead from '#src/components/table/table-head.gts';
import TableRow from '#src/components/table/table-row.gts';
import TableCell from '#src/components/table/table-cell.gts';
import TableBatchAction from '#src/components/table/table-batch-action.gts';
import TableBatchActions from '#src/components/table/table-batch-actions.gts';
import TableSelectAll from '#src/components/table/table-select-all.gts';
import TableToolbarMenu from '#src/components/table/table-toolbar-menu.gts';
import Tag from '#src/components/tag.gts';
import TextArea from '#src/components/text-area.gts';
import TextInput from '#src/components/text-input.gts';
import Tabs from '#src/components/tabs.gts';
import Tearsheet from '#src/components/tearsheet.gts';
import ExpandableTile from '#src/components/tile/expandable-tile.gts';
import TimePicker from '#src/components/time-picker.gts';
import Toggle from '#src/components/toggle.gts';
import Toggletip from '#src/components/toggletip.gts';
import styleModifier from 'ember-style-modifier';
import catalog from '../../translations/en.json';
import {
  findButton,
  nonce,
  setInputFiles,
  setupClipboard,
  waitForAnimationFrame,
} from '../helpers';

import type { TOC } from '@ember/component/template-only';
import type { CardStep } from '#src/components/ai-chat/card-steps.gts';
import type { FileUpload } from '#src/components/ai-chat/file-uploads.gts';
import type { MessageValues } from '#src/services/i18n.ts';

type Catalog = Record<string, { defaultMessage: string; description: string }>;

const HEADERS = [
  { key: 'name', header: 'Name' },
  { key: 'port', header: 'Port' },
];

const ROWS = [
  { id: 'a', name: 'Load balancer 3', port: 3000 },
  { id: 'b', name: 'Load balancer 1', port: 443 },
];

const ITEMS = ['Apple', 'Banana', 'Cherry'];
const APPLE = ['Apple'];

const noop = () => {};

const CODE = Array.from({ length: 30 }, (_, i) => `line ${i + 1}`).join('\n');
const FENCED_CODE = '```\ncode\n```';
const LONG_TAG = 'Tag content with a long text description that goes on';
const PAGE_ACTIONS = ['one', 'two', 'three'].map((id) => ({
  id,
  body: <template>
    <button type="button" ...attributes>{{id}}</button>
  </template> as TOC<{ Element: HTMLButtonElement }>,
  menuItem: { label: id },
}));
const BREADCRUMB_ACTIONS = ['one', 'two', 'three'].map((id) => ({
  id,
  label: id,
  renderIcon: Add,
}));
const PAGE_SIZES = [10, 20];
const TAGS = ['a', 'b', 'c', 'd', 'e', 'f'];
const NARROW = { 'inline-size': '40px' };

const AUDIO =
  'data:audio/wav;base64,UklGRjgAAABXQVZFZm10IBAAAAABAAEAQB8AAIA+AAACABAAZGF0YRQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==';
const STEPS: CardStep[] = [{ title: 'Searching', kind: 'in-progress' }];
const CATEGORIES = ['Accurate'];
const CHATS = [{ id: 'a', name: 'First chat' }];
const LOG = new File(['log'], 'app.log');
const UPLOAD = {
  accept: '.log',
  maxFileSizeBytes: 3,
  maxFiles: 1,
  onFileUpload: () => Promise.reject(new Error('Full')),
};
const SUGGESTIONS = {
  items: [
    { id: '1', label: 'Alice' },
    { id: '2', label: 'Bob', groupId: 'team', groupTitle: 'Team' },
  ],
};
const COMMAND = {
  trigger: '/',
  items: (query: string) =>
    query === 'none' ? [] : [{ id: 's', label: 'summarize' }],
};

module('Integration | i18n', function (hooks) {
  setupRenderingTest(hooks);
  setupClipboard(hooks);

  test("the components send the catalog's ids, and its English matches theirs", async function (assert) {
    const calls: {
      id: string;
      values?: MessageValues;
      defaultMessage: string;
    }[] = [];
    const i18n = this.owner.lookup('service:carbon.i18n');

    i18n.configure({
      translate: (id, values, defaultMessage) => {
        calls.push({ id, values, defaultMessage });

        return undefined;
      },
    });

    const text = tracked('abc');
    const words = tracked('one two');
    const panelOpen = tracked(false);
    const shellWidth = tracked('700px');

    await render(
      <template>
        <NumberInput @label="Count" />
        <TextArea
          @labelText="Characters"
          @enableCounter={{true}}
          @maxCount={{5}}
          @value={{text.value}}
        />
        <TextArea
          @labelText="Words"
          @enableCounter={{true}}
          @counterMode="word"
          @maxCount={{4}}
          @value={{words.value}}
        />
        <TextInput
          @labelText="Characters"
          @enableCounter={{true}}
          @maxCount={{5}}
          @value={{text.value}}
        />
        <Slider @labelText="Slider" @min={{0}} @max={{100}} @value={{50}} />
        <TableBatchActions
          @shouldShowBatchActions={{true}}
          @totalSelected={{1}}
          @onSelectAll={{noop}}
          @onCancel={{noop}}
        />
        <PaginationNav @totalItems={{10}} />
        <ComboButton @label="Save" as |MenuItem|>
          <MenuItem @label="Save as" />
        </ComboButton>
        <Dropdown @titleText="Dropdown" @label="Pick" @items={{ITEMS}} />
        <ComboBox
          @titleText="ComboBox"
          @items={{ITEMS}}
          @initialSelectedItem="Apple"
        />
        <MultiSelect
          @titleText="MultiSelect"
          @label="Pick"
          @items={{ITEMS}}
          @initialSelectedItems={{ITEMS}}
        />
        <FilterableMultiSelect
          @titleText="FilterableMultiSelect"
          @items={{ITEMS}}
          @initialSelectedItems={{APPLE}}
        />
        <DataTable
          @rows={{ROWS}}
          @headers={{HEADERS}}
          @isSortable={{true}}
          as |table|
        >
          <table.TableToolbar as |Content|>
            <table.TableBatchActions @onSelectAll={{noop}} />
            <Content as |Search|>
              <Search @persistent={{true}} />
            </Content>
          </table.TableToolbar>
          <table.Table>
            <TableHead>
              <TableRow>
                <table.TableExpandHeader @enableToggle={{true}} />
                <table.TableSelectAll />
                {{#each table.headers as |header|}}
                  <table.TableHeader
                    @header={{header}}
                  >{{header.header}}</table.TableHeader>
                {{/each}}
              </TableRow>
            </TableHead>
            <TableBody>
              {{#each table.rows as |row|}}
                <table.TableExpandRow @row={{row}}>
                  <table.TableSelectRow @row={{row}} />
                  {{#each row.cells as |cell|}}
                    <table.TableCell
                      @cell={{cell}}
                    >{{cell.value}}</table.TableCell>
                  {{/each}}
                </table.TableExpandRow>
              {{/each}}
            </TableBody>
          </table.Table>
        </DataTable>
      </template>,
    );

    // Each message's other states, and each plural's other branch.
    for (const [characters, wordList] of [
      ['abcd', 'one two three'],
      ['abcde', 'one two three four'],
    ] as const) {
      text.value = characters;
      words.value = wordList;
      await settled();
    }

    await fillIn('.cds--slider-text-input', '500');
    await blur('.cds--slider-text-input');
    await click('.cds--dropdown .cds--list-box__field');
    await click('.cds--combo-box .cds--list-box__menu-icon');
    await click('tbody tr:first-child input[type="checkbox"]');
    await click('thead input[type="checkbox"]');
    await click('thead .cds--table-expand__button');

    for (let i = 0; i < 3; i++) {
      await click('.cds--table-sort');
    }

    // The text arguments' defaults.
    await render(
      <template>
        <style nonce={{nonce}}>
          .narrow {
            width: 140px;
          }
          .narrow .cds--page-header__breadcrumb-page-actions,
          .narrow .cds--page-header__content__page-actions {
            inline-size: 40px;
          }
        </style>
        <Accordion as |AccordionItem|>
          <AccordionItem />
        </Accordion>
        <AILabel />
        <AILabel @revertActive={{true}} />
        <Breadcrumb as |BreadcrumbItem|>
          <BreadcrumbItem @href="#a">A</BreadcrumbItem>
        </Breadcrumb>
        <CardActions />
        <CodeSnippet @type="multi">{{CODE}}</CodeSnippet>
        <ComboBox @items={{ITEMS}} />
        <ComposedModal as |ModalHeader|>
          <ModalHeader @title="Composed" />
        </ComposedModal>
        <Copy data-test-copy>npm install</Copy>
        <CopyButton data-test-copy-button />
        <DataTableSkeleton />
        <DatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
        <Dialog @open={{true}} as |D|>
          <D.CloseButton />
          <D.Footer />
        </Dialog>
        <DismissibleTag @text="Tag" @type="red" />
        <DismissibleTag @text={{LONG_TAG}} @type="red" data-test-long-tag />
        <FileUploaderButton />
        <FileUploaderDropContainer />
        <FileUploaderItem @name="report.pdf" @status="uploading" />
        <InlineLoading @status="active" />
        <InlineLoading @status="error" />
        <InlineNotification @kind="error" @title="Failed" />
        <InlineNotification @kind="info-square" @title="Note" />
        <InlineNotification @kind="warning-alt" @title="Careful" />
        <Loading @withOverlay={{false}} />
        <Modal />
        <MultiSelect
          @label="Pick"
          @items={{ITEMS}}
          @initialSelectedItems={{APPLE}}
          data-test-multi-select
        />
        <OverflowMenu as |OverflowMenuItem|>
          <OverflowMenuItem @itemText="A" />
        </OverflowMenu>
        <div class="narrow">
          <PageHeader as |PageHeader|>
            <PageHeader.BreadcrumbBar>
              <:pageActions>
                <PageHeader.BreadcrumbPageActions
                  @actions={{BREADCRUMB_ACTIONS}}
                />
              </:pageActions>
            </PageHeader.BreadcrumbBar>
            <PageHeader.Content @title="Title">
              <:pageActions>
                <PageHeader.ContentPageActions @actions={{PAGE_ACTIONS}} />
              </:pageActions>
            </PageHeader.Content>
            <PageHeader.TabBar>
              <:default>Tabs</:default>
              <:tags>
                <PageHeader.TagOverflow>
                  <:default>
                    {{#each TAGS as |tag|}}
                      <Tag @id={{tag}} @type="blue">{{tag}} tag</Tag>
                    {{/each}}
                  </:default>
                </PageHeader.TagOverflow>
              </:tags>
              <:scroller><PageHeader.ScrollButton /></:scroller>
            </PageHeader.TabBar>
          </PageHeader>
        </div>
        <Pagination @totalItems={{25}} @pageSizes={{PAGE_SIZES}} />
        <Pagination @totalItems={{5}} />
        <Pagination @totalItems={{25}}>
          <:renderPageSelect></:renderPageSelect>
        </Pagination>
        <Pagination @pagesUnknown={{true}} />
        <PasswordInput @labelText="Password" />
        <PreviewDatePicker @datePickerType="single" as |Input|>
          <Input @labelText="Date" data-test-preview-date-picker />
        </PreviewDatePicker>
        <Search @labelText="Search" data-test-search />
        <Select as |SelectItem|>
          <SelectItem @value="a" @text="A" />
        </Select>
        <SideNavFooter @expanded={{false}} @onToggle={{noop}} />
        <SkipToContent />
        <StructuredListWrapper @selection={{true}} as |StructuredListRow|>
          <StructuredListHead>
            <StructuredListRow @head={{true}} @selection={{true}}>
              <StructuredListCell @head={{true}}>Name</StructuredListCell>
            </StructuredListRow>
          </StructuredListHead>
        </StructuredListWrapper>
        <TableBatchAction @hasIconOnly={{true}} />
        <TableSelectAll @id="all" @name="all" @onSelect={{noop}} />
        <TableToolbarMenu />
        <TimePicker @labelText="Time" as |TimePickerSelect|>
          <TimePickerSelect><option value="AM">AM</option></TimePickerSelect>
        </TimePicker>
        <Carousel><div>Slide</div></Carousel>
        <ConversationalSearchShell @showCitationsToggle={{true}} />
        <ExpandableTile>
          <:above>Above</:above>
          <:below>Below</:below>
        </ExpandableTile>
        <Toggle @labelText="Wi-Fi" />
        <Toggle @labelText="Bluetooth" @defaultToggled={{true}} />
        <Toggletip as |t|>
          <t.Button>i</t.Button>
          <t.Content>More</t.Content>
        </Toggletip>
        <ToolCallData @toolName="search">
          <:input>query</:input>
          <:output>result</:output>
        </ToolCallData>
        <Transcript @text="Hello" />
        <Transcript @text="Hello" @expanded={{true}} />
        <AiChatTable />
      </template>,
    );

    await waitUntil(() => find('.cds--snippet-btn--expand'));
    await click('.cds--snippet-btn--expand');
    await click('[data-test-copy]');
    await click('[data-test-copy-button]');
    await waitUntil(() =>
      find('[data-test-long-tag] .cds--tag__close-icon')
        ?.getAttribute('aria-label')
        ?.includes('tag'),
    );
    await click(
      '.cds--page-header__breadcrumb-page-actions__overflow-item button',
    );
    await triggerKeyEvent(
      '[data-test-multi-select] .cds--list-box__field',
      'keydown',
      'Delete',
    );
    await click('.cds--text-input--password__visibility__toggle');
    await click('[data-test-preview-date-picker]');
    await fillIn('[data-test-search]', 'abc');
    await click('.cds--tile__chevron');

    await render(
      <template>
        <Tearsheet @open={{true}} @variant="narrow">
          <:header as |Header|>
            <Header as |HeaderContent NavigationBar|>
              <HeaderContent @title="Title">
                <:headerActions as |HeaderActions|>
                  <HeaderActions as |HeaderActionItem|>
                    {{#each TAGS}}
                      <HeaderActionItem @overflowItemLabel="Action">
                        <Button @kind="tertiary" @size="sm">Action</Button>
                      </HeaderActionItem>
                    {{/each}}
                  </HeaderActions>
                </:headerActions>
              </HeaderContent>
              <NavigationBar>
                <:default>Navigation</:default>
                <:scroller as |ScrollButton|>
                  <ScrollButton data-test-tearsheet-scroll />
                </:scroller>
              </NavigationBar>
            </Header>
          </:header>
          <:influencer as |Influencer|>
            <Influencer @influencerPanelOpen={{true}}>Influencer</Influencer>
          </:influencer>
          <:body as |Body|>
            <Body as |MainContent SummaryContent|>
              <MainContent>Main</MainContent>
              <SummaryContent
                @summaryPanelOpen={{true}}
              >Summary</SummaryContent>
            </Body>
          </:body>
        </Tearsheet>
      </template>,
    );
    await click('[data-test-tearsheet-scroll]');

    await render(
      <template>
        <SidePanel
          @open={{true}}
          @title="Steps"
          @currentStep={{1}}
          @resizable={{true}}
        />
        <div {{styleModifier NARROW}}>
          <CardActions data-test-hidden-actions as |Action|>
            {{#each TAGS}}<Action><Add /></Action>{{/each}}
          </CardActions>
        </div>
        <ProgressIndicator @currentIndex={{1}} as |ProgressStep|>
          <ProgressStep @label="Done" />
          <ProgressStep @label="Now" />
          <ProgressStep @label="Next" />
          <ProgressStep @label="Broken" @invalid={{true}} />
        </ProgressIndicator>
        <FileUploaderButton data-test-files />
        <ProgressBar @label="Upload" @helperText="Uploading" />
        <ProgressBar @label="Upload" @helperText="Done" @status="finished" />
        <ProgressBar @label="Upload" @helperText="Failed" @status="error" />
        <Resizer @orientation="horizontal" />
        <SliderSkeleton @twoHandles={{true}} />
        <Tabs @dismissable={{true}} as |TabList TabPanels|>
          <TabList aria-label="Tabs" as |Tab|>
            <Tab>One</Tab>
          </TabList>
          <TabPanels as |TabPanel|><TabPanel>Content</TabPanel></TabPanels>
        </Tabs>
      </template>,
    );
    const files = find('[data-test-files] ~ input') as HTMLInputElement;

    setInputFiles(files, [new File(['x'], 'a.pdf'), new File(['y'], 'b.pdf')]);
    await triggerEvent(files, 'change');
    await click('[data-test-hidden-actions] [data-offset] .cds--overflow-menu');
    await waitUntil(() =>
      find('.cds--tabs__nav-item--close-icon')
        ?.getAttribute('title')
        ?.includes('One'),
    );

    await render(
      <template>
        <div {{styleModifier inlineSize=shellWidth.value}}>
          <ChatShell @showHistory={{true}} @showWorkspace={{panelOpen.value}}>
            <:header>
              <ChatHeader @navigationType="back" @navigationBackIcon={{Add}} />
            </:header>
            <:panels><ChatPanel @open={{panelOpen.value}} /></:panels>
          </ChatShell>
        </div>
      </template>,
    );
    panelOpen.value = true;
    await settled();
    panelOpen.value = false;
    await settled();

    for (const width of ['300px', '700px']) {
      shellWidth.value = width;
      await settled();
      await waitForAnimationFrame();
      await settled();
    }

    await render(
      <template>
        <AudioPlayer @source={{AUDIO}} />
        <VideoPlayer @source="/test-fixtures/tiny.mp4" />
        <AiChatCodeSnippet @code={{CODE}} @language="javascript" />
        <AiChatCodeSnippet @code="" @editable={{true}} />
        <Markdown @markdown={{FENCED_CODE}} />
        <CardSteps @steps={{STEPS}} />
        <ChainOfThought as |Step|>
          <Step @title="One" />
          <Step @title="Two" @status="failure" />
          <Step @title="Three" @status="processing" />
        </ChainOfThought>
        <ErrorMessage @title="Oops" @description="Why" @collapsible={{true}} />
        <ChainOfThoughtToggle />
        <ChainOfThoughtToggle @open={{true}} />
        <ReasoningStepsToggle />
        <ReasoningStepsToggle @open={{true}} />
        <FeedbackButtons />
        <Feedback
          @isOpen={{true}}
          @showBody={{true}}
          @showTextArea={{true}}
          @categories={{CATEGORIES}}
        />
      </template>,
    );
    await waitUntil(
      () =>
        find('.cds-aichat-audio-player__provider--ready') &&
        find('.cds-aichat-video-player__provider--ready') &&
        findButton('Show more'),
      { timeout: 5000 },
    );
    await click(findButton('Show more'));
    await click(findButton('Expand error message'));

    const uploads = tracked<FileUpload[]>([]);
    const upload = (
      name: string,
      type: string,
      status: FileUpload['status'],
      isError = false,
    ): FileUpload => ({
      id: name,
      file: new File(['x'], name, { type }),
      status,
      isError,
    });

    await render(
      <template><FileUploads @uploads={{uploads.value}} /></template>,
    );
    uploads.value = [
      upload('', '', 'edit'),
      upload('a.png', 'image/png', 'edit'),
    ];
    await settled();
    uploads.value = [
      ...uploads.value,
      upload('b.mp4', 'video/mp4', 'edit'),
      upload('c.pdf', '', 'uploading'),
    ];
    await settled();
    uploads.value = [
      upload('c.pdf', '', 'success'),
      upload('d.pdf', '', 'edit', true),
      upload('e.pdf', '', 'uploading'),
      upload('f.pdf', '', 'uploading'),
    ];
    await settled();
    uploads.value = [upload('g.pdf', '', 'edit')];
    await settled();
    await click('.cds--file-close');

    const suggest = async (type: 'autocomplete' | 'command', query = '') => {
      await triggerEvent('[data-test-prompt]', 'cds-aichat-trigger-change', {
        detail: { type, query, triggerOffset: 0 },
      });
    };

    await render(
      <template>
        <div class="cds-aichat-prompt-line-shell" data-test-prompt>
          <PromptLineAutocomplete
            @autocomplete={{SUGGESTIONS}}
            @command={{COMMAND}}
          />
        </div>
      </template>,
    );
    await suggest('autocomplete');
    await triggerKeyEvent('[data-test-prompt]', 'keydown', 'ArrowDown');
    await click('.cds-aichat-autocomplete-item');
    await suggest('command');
    await click('.cds-aichat-autocomplete-item');
    await suggest('command', 'none');

    const chat = this.owner.lookup('service:carbon.ai-chat-session').default;

    await render(<template><SessionShell @historyItems={{CHATS}} /></template>);
    await click('.cds-aichat-launcher__button');
    chat.send('Hi');
    await settled();
    await click('.cds-aichat-session-shell__message-handle');
    chat.receive('Hel', { streaming: true });
    await settled();
    chat.cancelStreaming();
    await click(findButton('Chat history'));
    await click(findButton('Options'));
    await click('.cds--overflow-menu-options__option:first-child button');
    await triggerKeyEvent(
      '.cds-aichat-history-panel-item-input input',
      'keydown',
      'Escape',
    );
    await click(findButton('Options'));
    await click('.cds--overflow-menu-options__option:last-child button');
    await fillIn('.cds-aichat-history-toolbar input', 'No such chat');

    chat.addFiles([LOG], { onFileUpload: () => Promise.resolve() });
    await settled();
    chat.send();
    await render(<template><SessionShell @upload={{UPLOAD}} /></template>);
    await triggerEvent('input[type="file"]', 'change', {
      files: [
        new File([''], 'run.exe'),
        new File(['large'], 'large.log'),
        LOG,
        LOG,
      ],
    });

    const messages = catalog as Catalog;

    for (const { id, values, defaultMessage } of calls) {
      const message = messages[id];

      if (!message) {
        assert.ok(false, `${id} is in the catalog`);
        continue;
      }

      assert.strictEqual(
        new IntlMessageFormat(message.defaultMessage, 'en').format(values),
        defaultMessage,
        `${id} with ${JSON.stringify(values)}`,
      );
    }

    const sent = new Set(calls.map(({ id }) => id));

    assert.deepEqual(
      Object.keys(messages).filter((id) => !sent.has(id)),
      [],
      'every message is sent',
    );
  });

  test("@translateWithId wins over the app's translation, which wins over the English", async function (assert) {
    const language = tracked('de');
    const i18n = this.owner.lookup('service:carbon.i18n');

    i18n.configure({
      translate: (id) =>
        id === 'carbon.number-input.increment.number' && language.value === 'de'
          ? 'Erhöhen'
          : undefined,
    });
    const translate = (id: string) =>
      id === 'decrement.number' ? 'Verringern' : undefined;

    await render(
      <template>
        <NumberInput @label="App" data-test-app />
        <NumberInput
          @label="Own"
          @translateWithId={{translate}}
          data-test-own
        />
      </template>,
    );

    const label = (input: string, button: string) =>
      document
        .querySelector(`[data-test-${input}]`)
        ?.closest('.cds--number')
        ?.querySelector(`.cds--number__control-btn.${button}`)
        ?.getAttribute('aria-label');

    assert.strictEqual(label('app', 'up-icon'), 'Erhöhen');
    assert.strictEqual(label('app', 'down-icon'), 'Decrement number');
    assert.strictEqual(
      label('own', 'up-icon'),
      'Erhöhen',
      'undefined falls through',
    );
    assert.strictEqual(label('own', 'down-icon'), 'Verringern');

    language.value = 'en';
    await settled();
    assert.strictEqual(
      label('app', 'up-icon'),
      'Increment number',
      'a change translate reads re-renders',
    );

    i18n.configure({ translate: () => 'Neu' });
    await settled();
    assert.strictEqual(label('app', 'up-icon'), 'Neu', 'and so does configure');
    assert.strictEqual(label('own', 'down-icon'), 'Verringern');
  });

  test('the English defaults come from the app, and the arguments still win', async function (assert) {
    const language = tracked('de');
    const german: Record<string, (values?: MessageValues) => string> = {
      'carbon.search.placeholder': () => 'Suchen',
      'carbon.toggle.label-a': () => 'Aus',
      'carbon.pagination.backward-text': () => 'Vorherige Seite',
      'carbon.pagination.item-range-text': (values) =>
        `${values?.min}–${values?.max} von ${values?.total} Einträgen`,
      'carbon.tab.remove-title': (values) => `${values?.label} entfernen`,
      'carbon.file-uploader-button.files': (values) =>
        `${values?.count} Dateien`,
      'carbon.progress-step.current': () => 'Aktuell',
      'carbon.slider-skeleton.aria-label': () => 'Schieberegler-Griff',
      'carbon.slider-skeleton.unstable-aria-label-handle-upper': () =>
        'Oberer Schieberegler-Griff',
    };
    const ownRange = (min: number, max: number, total: number) =>
      `${min} to ${max} of ${total}`;
    const ownStep = (id: string) =>
      id === 'carbon.progress-step.current' ? 'Now' : undefined;

    this.owner.lookup('service:carbon.i18n').configure({
      translate: (id, values) =>
        language.value === 'de' ? german[id]?.(values) : undefined,
    });

    await render(
      <template>
        <Search @labelText="App" data-test-app-search />
        <Search @labelText="Own" placeholder="Find" data-test-own-search />
        <Toggle @labelText="App" data-test-app-toggle />
        <Toggle @labelText="Own" @labelA="Nope" data-test-own-toggle />
        <Pagination
          @totalItems={{25}}
          @pageSizes={{PAGE_SIZES}}
          data-test-app-pagination
        />
        <Pagination
          @totalItems={{25}}
          @pageSizes={{PAGE_SIZES}}
          @backwardText="Back a page"
          @itemRangeText={{ownRange}}
          data-test-own-pagination
        />
        <Tabs @dismissable={{true}} as |TabList TabPanels|>
          <TabList aria-label="Tabs" as |Tab|><Tab>Eins</Tab></TabList>
          <TabPanels as |TabPanel|><TabPanel>Inhalt</TabPanel></TabPanels>
        </Tabs>
        <FileUploaderButton data-test-files />
        <SliderSkeleton @twoHandles={{true}} data-test-app-slider />
        <SliderSkeleton
          @twoHandles={{true}}
          @ariaLabel="Own lower"
          @unstable_ariaLabelHandleUpper="Own upper"
          data-test-own-slider
        />
        <ProgressIndicator as |ProgressStep|>
          <ProgressStep @label="App" />
        </ProgressIndicator>
        <ProgressIndicator as |ProgressStep|>
          <ProgressStep @label="Own" @translateWithId={{ownStep}} />
          <ProgressStep @label="Later" @translateWithId={{ownStep}} />
        </ProgressIndicator>
      </template>,
    );
    const files = find('[data-test-files] ~ input') as HTMLInputElement;

    setInputFiles(files, [new File(['x'], 'a.pdf'), new File(['y'], 'b.pdf')]);
    await triggerEvent(files, 'change');
    const CLOSE = '.cds--tabs__nav-item--close-icon';

    await waitUntil(() => find(CLOSE)?.getAttribute('title')?.includes('Eins'));
    const stepText = () =>
      findAll('.cds--progress-step .cds--assistive-text').map(
        (element) => element.textContent,
      );

    const toggleText = (which: string) =>
      find(`[data-test-${which}-toggle]`)
        ?.closest('.cds--toggle')
        ?.querySelector('.cds--toggle__text')?.textContent;

    assert.dom('[data-test-app-search]').hasAttribute('placeholder', 'Suchen');
    assert.dom('[data-test-own-search]').hasAttribute('placeholder', 'Find');
    assert.strictEqual(toggleText('app'), 'Aus');
    assert.strictEqual(toggleText('own'), 'Nope');
    const APP = '[data-test-app-pagination]';
    const OWN = '[data-test-own-pagination]';

    assert
      .dom(`${APP} .cds--pagination__items-count`)
      .hasText('1–10 von 25 Einträgen', 'with the numbers as values');
    assert
      .dom(`${APP} .cds--pagination__button--backward`)
      .hasAria('label', 'Vorherige Seite');
    assert
      .dom(`${OWN} .cds--pagination__items-count`)
      .hasText('1 to 10 of 25', 'a text function wins');
    assert
      .dom(`${OWN} .cds--pagination__button--backward`)
      .hasAria('label', 'Back a page');
    assert.dom(CLOSE).hasAttribute('title', 'Eins entfernen', 'with its label');
    assert.dom('[data-test-files]').hasText('2 Dateien');
    const handles = (which: string) =>
      findAll(`[data-test-${which}-slider] svg`).map((svg) =>
        svg.getAttribute('aria-label'),
      );

    assert.deepEqual(handles('app'), [
      'Schieberegler-Griff',
      'Oberer Schieberegler-Griff',
    ]);
    assert.deepEqual(handles('own'), ['Own lower', 'Own upper']);
    assert.deepEqual(
      stepText(),
      ['Aktuell', 'Now', 'Incomplete'],
      "a ProgressStep's @translateWithId wins where it returns text",
    );

    language.value = 'en';
    await settled();
    assert.dom('[data-test-app-search]').hasAttribute('placeholder', 'Search');
    assert.strictEqual(toggleText('app'), 'Off');
    assert
      .dom(`${APP} .cds--pagination__items-count`)
      .hasText('1–10 of 25 items');
    assert
      .dom(`${APP} .cds--pagination__button--backward`)
      .hasAria('label', 'Previous page');
    assert.dom(CLOSE).hasAttribute('title', 'Remove Eins tab');
    assert.deepEqual(handles('app'), ['slider handle', 'upper slider handle']);
    assert
      .dom('[data-test-files]')
      .hasText('2 files', 'the chosen files follow the language');
  });

  test("DatePicker, MultiSelect and DataTable default their locale to the app's", async function (assert) {
    const locale = tracked<string | undefined>('sv-SE');

    this.owner
      .lookup('service:carbon.i18n')
      .configure({ locale: () => locale.value });
    const date = new Date(2024, 0, 10);
    const items = ['zebra', 'äpple'];
    const rows = [
      { id: 'a', name: 'äpple' },
      { id: 'b', name: 'zebra' },
    ];
    const headers = [{ key: 'name', header: 'Name' }];

    await render(
      <template>
        <DatePicker @datePickerType="single" @value={{date}} as |Input|>
          <Input @labelText="Date" />
        </DatePicker>
        <MultiSelect @titleText="Fruit" @label="Pick" @items={{items}} />
        <DataTable @rows={{rows}} @headers={{headers}} as |table|>
          <table.Table>
            <TableHead>
              <TableRow>
                {{#each table.headers as |header|}}
                  <table.TableHeader
                    @header={{header}}
                    @isSortable={{true}}
                  >{{header.header}}</table.TableHeader>
                {{/each}}
              </TableRow>
            </TableHead>
            <TableBody>
              {{#each table.rows as |row|}}
                <table.TableRow @row={{row}}>
                  {{#each row.cells as |cell|}}
                    <TableCell>{{cell.value}}</TableCell>
                  {{/each}}
                </table.TableRow>
              {{/each}}
            </TableBody>
          </table.Table>
        </DataTable>
      </template>,
    );

    const month = async () => {
      await click('input.cds--date-picker__input');
      await waitUntil(() => document.querySelector('.flatpickr-calendar.open'));

      return document.querySelector('.flatpickr-calendar .cur-month')
        ?.textContent;
    };

    const options = async () => {
      await click('.cds--multi-select .cds--list-box__field');
      const text = findAll('.cds--list-box__menu-item__option').map((item) =>
        item.textContent.trim(),
      );

      await click('.cds--multi-select .cds--list-box__field');

      return text;
    };

    const cells = () => findAll('tbody td').map((cell) => cell.textContent);
    const firstDay = () =>
      document.querySelector('.flatpickr-weekday')?.textContent?.trim();

    await click('.cds--table-sort');
    assert.strictEqual(await month(), 'januari');
    assert.deepEqual(
      await options(),
      ['zebra', 'äpple'],
      'Swedish sorts ä last',
    );
    assert.deepEqual(cells(), ['zebra', 'äpple']);

    locale.value = 'de-AT';
    await settled();
    assert.strictEqual(
      await month(),
      'Jänner',
      "flatpickr's code for a region",
    );
    assert.deepEqual(await options(), ['äpple', 'zebra']);
    assert.deepEqual(cells(), ['äpple', 'zebra']);

    locale.value = 'zh-Hant';
    await settled();
    await month();
    assert.true(firstDay()?.startsWith('週'), 'and for a script');

    locale.value = 'zh-Hans-TW';
    await settled();
    await month();
    assert.true(firstDay()?.startsWith('周'), 'the script before the region');

    locale.value = 'el';
    await settled();
    assert.strictEqual(await month(), 'Ιανουάριος', 'and for a language');

    locale.value = 'en_US';
    await settled();
    assert.strictEqual(await month(), 'January', 'English for an invalid tag');
    assert.deepEqual(await options(), ['äpple', 'zebra']);
    await click('.cds--table-sort');
    assert.deepEqual(cells(), ['zebra', 'äpple'], 'which sorts in English');

    locale.value = undefined;
    await settled();
    assert.strictEqual(await month(), 'January', 'and without one');
  });

  test("a DatePicker keeps its date and what's typed when the app's locale changes", async function (assert) {
    const locale = tracked<string | undefined>('en-US');
    const date = new Date(2024, 0, 10);

    this.owner
      .lookup('service:carbon.i18n')
      .configure({ locale: () => locale.value });

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @dateFormat="F j, Y"
          @value="January 10, 2024"
          as |Input|
        >
          <Input @id="single" @labelText="Date" />
        </DatePicker>
        <DatePicker @value="01/10/2024" as |Input|>
          <Input @id="simple" @labelText="Date" />
        </DatePicker>
        <DatePicker @dateFormat="F j, Y" @value={{date}} as |Input|>
          <Input @id="untouched" @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await fillIn('#simple', '02/20/2024');

    locale.value = 'fr-FR';
    await settled();
    await click('#single');
    await waitUntil(() => document.querySelector('.flatpickr-calendar.open'));

    assert
      .dom('.flatpickr-calendar .flatpickr-day.selected', document.body)
      .hasText('10', 'the date, which the English string no longer parses as');
    assert.dom('#single').hasValue('janvier 10, 2024');
    assert.dom('#simple').hasValue('02/20/2024', "what's typed");
    assert
      .dom('#untouched')
      .hasValue('janvier 10, 2024', 'but reformats what it wrote');
  });

  test("a DatePicker locale object extends the app's locale", async function (assert) {
    this.owner
      .lookup('service:carbon.i18n')
      .configure({ locale: () => 'de-DE' });
    const date = new Date(2024, 0, 10);
    // An unset `locale` too, as a wrapper forwarding its own optional one.
    const sundayFirst = { locale: undefined, firstDayOfWeek: 0 };

    await render(
      <template>
        <DatePicker
          @datePickerType="single"
          @locale={{sundayFirst}}
          @value={{date}}
          as |Input|
        >
          <Input @labelText="Date" />
        </DatePicker>
      </template>,
    );
    await click('input.cds--date-picker__input');
    await waitUntil(() => document.querySelector('.flatpickr-calendar.open'));

    assert
      .dom('.flatpickr-calendar .cur-month', document.body)
      .hasText('Januar', "the app's language");
    assert
      .dom('.flatpickr-weekday', document.body)
      .hasText('So', "the object's first day");
  });
});
