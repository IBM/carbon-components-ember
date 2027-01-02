# Changelog

## Release (2027-01-02)

* carbon-components-ember 4.0.0 (major)
* carbon-components-ember-mcp 0.1.0 (minor)

#### :boom: Breaking Change
* `carbon-components-ember`
  * [#1807](https://github.com/IBM/carbon-components-ember/pull/1807) feat!: fields take markup in their labels and in their helper, invalid and warning text ([@aklkv](https://github.com/aklkv))
  * [#1803](https://github.com/IBM/carbon-components-ember/pull/1803) feat!: icons take attributes and modifiers, as Carbon React's do ([@aklkv](https://github.com/aklkv))
  * [#1775](https://github.com/IBM/carbon-components-ember/pull/1775) fix: SessionShell's history works like upstream's, and its buttons are in the header ([@aklkv](https://github.com/aklkv))
  * [#1741](https://github.com/IBM/carbon-components-ember/pull/1741) feat!: apps can import only the public entry points, and need Ember 7.4 ([@aklkv](https://github.com/aklkv))
  * [#1691](https://github.com/IBM/carbon-components-ember/pull/1691) feat!: `TextDirection` takes `@getTextDirection`, which reaches components' own text ([@aklkv](https://github.com/aklkv))
  * [#1696](https://github.com/IBM/carbon-components-ember/pull/1696) AI Chat's components take the slots and arguments upstream's do ([@aklkv](https://github.com/aklkv))
  * [#1674](https://github.com/IBM/carbon-components-ember/pull/1674) refactor!: remove FormInput, which TextInput covers ([@aklkv](https://github.com/aklkv))
  * [#1660](https://github.com/IBM/carbon-components-ember/pull/1660) fix!: controlled fields go back when their value stays put ([@aklkv](https://github.com/aklkv))
  * [#1656](https://github.com/IBM/carbon-components-ember/pull/1656) feat!: drop the chart arguments that do nothing, and document the rest ([@aklkv](https://github.com/aklkv))
  * [#1649](https://github.com/IBM/carbon-components-ember/pull/1649) feat!: Pagination's renderPageSelect is a named block ([@aklkv](https://github.com/aklkv))
  * [#1619](https://github.com/IBM/carbon-components-ember/pull/1619) fix!: DatePicker's calendar goes to the body, as in Carbon React, so no ancestor clips it ([@aklkv](https://github.com/aklkv))
  * [#1615](https://github.com/IBM/carbon-components-ember/pull/1615) feat!: ClickableTile, SelectableTile and ExpandableTile are their own components, and tiles take a decorator, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1614](https://github.com/IBM/carbon-components-ember/pull/1614) fix!: Slider takes Carbon React's unstable_ upper-handle names, inputType and onInputKeyUp, and SliderSkeleton renders its handles ([@aklkv](https://github.com/aklkv))
  * [#1613](https://github.com/IBM/carbon-components-ember/pull/1613) fix!: CopyButton shows its feedback and copies nothing itself, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1607](https://github.com/IBM/carbon-components-ember/pull/1607) fix!: RadioButton and RadioButtonGroup take Carbon React's helper and validation text, and its value and state rules ([@aklkv](https://github.com/aklkv))
  * [#1576](https://github.com/IBM/carbon-components-ember/pull/1576) fix!: Toggle, Tag, ProgressBar and Accordion take Carbon React's arguments ([@aklkv](https://github.com/aklkv))
  * [#1571](https://github.com/IBM/carbon-components-ember/pull/1571) feat!: FileUploader reads Carbon React's enable-enhanced-file-uploader flag and renders React's markup ([@aklkv](https://github.com/aklkv))
  * [#1548](https://github.com/IBM/carbon-components-ember/pull/1548) fix!: Search renders Carbon React's markup and takes `@renderIcon`, without `@isLoading` ([@aklkv](https://github.com/aklkv))
  * [#1544](https://github.com/IBM/carbon-components-ember/pull/1544) fix!: Toggletip opens to the bottom and AILabel auto-aligns by default, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1527](https://github.com/IBM/carbon-components-ember/pull/1527) refactor!: Grid is the CSS grid and FlexGrid the flexbox grid, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1525](https://github.com/IBM/carbon-components-ember/pull/1525) refactor!: remove List, which StructuredList, Search and Pagination cover ([@aklkv](https://github.com/aklkv))
  * [#1501](https://github.com/IBM/carbon-components-ember/pull/1501) feat!: upgrade Carbon to @carbon/react 1.123 ([@aklkv](https://github.com/aklkv))
  * [#1486](https://github.com/IBM/carbon-components-ember/pull/1486) feat!: PageHeader, TruncatedText and FullPageError move to /components, as Carbon React's ([@aklkv](https://github.com/aklkv))
  * [#1483](https://github.com/IBM/carbon-components-ember/pull/1483) refactor!: inputs hand their events on through `{{on}}`, not `@onChange` ([@aklkv](https://github.com/aklkv))
  * [#1466](https://github.com/IBM/carbon-components-ember/pull/1466) feat: upgrade AI Chat components to @carbon/ai-chat-components 1.16 ([@aklkv](https://github.com/aklkv))
  * [#1470](https://github.com/IBM/carbon-components-ember/pull/1470) fix: Dropdown, ComboBox and MultiSelect settle their DOM differences from Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1469](https://github.com/IBM/carbon-components-ember/pull/1469) feat: Tooltip yields a trigger modifier, and IconButton renders where Carbon React renders it ([@aklkv](https://github.com/aklkv))
  * [#1459](https://github.com/IBM/carbon-components-ember/pull/1459) fix!: form components take field attributes as attributes, so a caller's win ([@aklkv](https://github.com/aklkv))
  * [#1447](https://github.com/IBM/carbon-components-ember/pull/1447) feat!: components take Carbon React's translateWithId ([@aklkv](https://github.com/aklkv))
  * [#1383](https://github.com/IBM/carbon-components-ember/pull/1383) feat!: upgrade Carbon to @carbon/react 1.122 ([@aklkv](https://github.com/aklkv))
  * [#1396](https://github.com/IBM/carbon-components-ember/pull/1396) feat!: DataTable takes Carbon React's API and yields its parts ([@aklkv](https://github.com/aklkv))
  * [#1376](https://github.com/IBM/carbon-components-ember/pull/1376) feat!: Checkbox takes Carbon React's props, with one tab stop ([@aklkv](https://github.com/aklkv))
  * [#1375](https://github.com/IBM/carbon-components-ember/pull/1375) feat!: Tile takes its content in its default block ([@aklkv](https://github.com/aklkv))
  * [#1345](https://github.com/IBM/carbon-components-ember/pull/1345) feat!: the app's theme as the carbon.theme service ([@aklkv](https://github.com/aklkv))
  * [#1367](https://github.com/IBM/carbon-components-ember/pull/1367) feat!: Toggle takes Carbon React's props ([@aklkv](https://github.com/aklkv))
  * [#1330](https://github.com/IBM/carbon-components-ember/pull/1330) feat!: Pagination takes Carbon React's API ([@aklkv](https://github.com/aklkv))
  * [#1291](https://github.com/IBM/carbon-components-ember/pull/1291) feat!: split StructuredList into Carbon React's parts ([@aklkv](https://github.com/aklkv))
  * [#1289](https://github.com/IBM/carbon-components-ember/pull/1289) feat!: split the UI Shell into Carbon React's parts ([@aklkv](https://github.com/aklkv))
  * [#1282](https://github.com/IBM/carbon-components-ember/pull/1282) feat!: compose Tabs from TabList, Tab, TabPanels and TabPanel ([@aklkv](https://github.com/aklkv))
  * [#1259](https://github.com/IBM/carbon-components-ember/pull/1259) feat!: Popover yields a trigger modifier for its trigger ([@aklkv](https://github.com/aklkv))
  * [#1257](https://github.com/IBM/carbon-components-ember/pull/1257) feat!: Popover yields its PopoverContent, bound to it ([@aklkv](https://github.com/aklkv))
  * [#1255](https://github.com/IBM/carbon-components-ember/pull/1255) refactor!: type every icon arg as IconComponent ([@aklkv](https://github.com/aklkv))
  * [#1267](https://github.com/IBM/carbon-components-ember/pull/1267) chore!: upgrade Carbon to @carbon/react 1.119 ([@aklkv](https://github.com/aklkv))
  * [#1237](https://github.com/IBM/carbon-components-ember/pull/1237) fix!: type every align as Carbon React's PopoverAlignment ([@aklkv](https://github.com/aklkv))
  * [#1223](https://github.com/IBM/carbon-components-ember/pull/1223) feat!: link ClickableTile and the UI Shell with @href or @route ([@aklkv](https://github.com/aklkv))
  * [#1218](https://github.com/IBM/carbon-components-ember/pull/1218) feat!: share the inputs' field state and messages, and link them by id as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1217](https://github.com/IBM/carbon-components-ember/pull/1217) fix!: render AI Chat's FileUploadItem as upstream does ([@aklkv](https://github.com/aklkv))
  * [#1211](https://github.com/IBM/carbon-components-ember/pull/1211) feat!: yield Menu's items bound to it ([@aklkv](https://github.com/aklkv))
  * [#1182](https://github.com/IBM/carbon-components-ember/pull/1182) feat!: call Search's `@onChange` with each input event, as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1181](https://github.com/IBM/carbon-components-ember/pull/1181) feat!: call the inputs' `@onChange` with the event, as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1189](https://github.com/IBM/carbon-components-ember/pull/1189) feat!: give CodeSnippet Carbon React's API and markup ([@aklkv](https://github.com/aklkv))
  * [#1186](https://github.com/IBM/carbon-components-ember/pull/1186) feat!: render icons at 16px by default, and import their artwork with them ([@aklkv](https://github.com/aklkv))
  * [#1184](https://github.com/IBM/carbon-components-ember/pull/1184) fix!: export the Terminal_3270 icon under its name, not Terminal_7032 ([@aklkv](https://github.com/aklkv))
  * [#1183](https://github.com/IBM/carbon-components-ember/pull/1183) feat!: remove ConfirmDialog and the carbon.dialog-manager service ([@aklkv](https://github.com/aklkv))
  * [#1175](https://github.com/IBM/carbon-components-ember/pull/1175) feat!: put attributes where Carbon React spreads its rest props on the rest of the components ([@aklkv](https://github.com/aklkv))
  * [#1174](https://github.com/IBM/carbon-components-ember/pull/1174) feat!: put the inputs' attributes on the `<input>`, and take React's className as @className ([@aklkv](https://github.com/aklkv))
  * [#1168](https://github.com/IBM/carbon-components-ember/pull/1168) feat!: take clicks as {{on "click"}} on CopyButton, OverflowMenuItem, Tile and FileUploaderDropContainer ([@aklkv](https://github.com/aklkv))
  * [#1153](https://github.com/IBM/carbon-components-ember/pull/1153) feat!: give OverflowMenu Carbon React's API, on our floating engine ([@aklkv](https://github.com/aklkv))
  * [#1159](https://github.com/IBM/carbon-components-ember/pull/1159) feat!: give Button Carbon React's API ([@aklkv](https://github.com/aklkv))
  * [#1156](https://github.com/IBM/carbon-components-ember/pull/1156) feat!: render icons bare, like @carbon/icons-react ([@aklkv](https://github.com/aklkv))
  * [#1144](https://github.com/IBM/carbon-components-ember/pull/1144) feat!: make Modal a native `<dialog>` with Carbon React's API ([@aklkv](https://github.com/aklkv))
  * [#1143](https://github.com/IBM/carbon-components-ember/pull/1143) feat!: give Breadcrumb Carbon React's BreadcrumbItem ([@aklkv](https://github.com/aklkv))
  * [#1138](https://github.com/IBM/carbon-components-ember/pull/1138) feat!: make Select a native `<select>`, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1142](https://github.com/IBM/carbon-components-ember/pull/1142) fix(time-picker-select)!: select its value on the first render ([@aklkv](https://github.com/aklkv))
  * [#1096](https://github.com/IBM/carbon-components-ember/pull/1096) feat!: split Notification into Carbon React's notification components ([@aklkv](https://github.com/aklkv))
  * [#1017](https://github.com/IBM/carbon-components-ember/pull/1017) refactor: colocate component styles and ship one compiled styles.css ([@aklkv](https://github.com/aklkv))
  * [#1011](https://github.com/IBM/carbon-components-ember/pull/1011) fix: apply component styles CSP-safely, and test under a strict CSP ([@aklkv](https://github.com/aklkv))
  * [#991](https://github.com/IBM/carbon-components-ember/pull/991) refactor: give the charts their own barrel, with charts-react's names ([@aklkv](https://github.com/aklkv))
  * [#990](https://github.com/IBM/carbon-components-ember/pull/990) refactor: stop re-exporting components into the app tree ([@aklkv](https://github.com/aklkv))
  * [#988](https://github.com/IBM/carbon-components-ember/pull/988) refactor: name each component's file after its export, with a barrel for AI Chat ([@aklkv](https://github.com/aklkv))
  * [#987](https://github.com/IBM/carbon-components-ember/pull/987) refactor: give FlexGrid its own module and Grid's parts React's names ([@aklkv](https://github.com/aklkv))
  * [#974](https://github.com/IBM/carbon-components-ember/pull/974) feat: add InlineLoading, and match Loading to Carbon React's ([@aklkv](https://github.com/aklkv))
  * [#954](https://github.com/IBM/carbon-components-ember/pull/954) feat: add AILabel and a decorator block on its hosts ([@aklkv](https://github.com/aklkv))
  * [#949](https://github.com/IBM/carbon-components-ember/pull/949) Clean up component signatures and forward ...attributes on every component ([@aklkv](https://github.com/aklkv))
  * [#932](https://github.com/IBM/carbon-components-ember/pull/932) refactor: use Ember 7's built-in helpers instead of addon helpers ([@aklkv](https://github.com/aklkv))

#### :rocket: Enhancement
* `carbon-components-ember-mcp`, `carbon-components-ember`
  * [#1783](https://github.com/IBM/carbon-components-ember/pull/1783) feat: icon and token search for agents, and examples with their whole module ([@aklkv](https://github.com/aklkv))
  * [#1150](https://github.com/IBM/carbon-components-ember/pull/1150) feat(skill): name reference pages after their components, and validate skills in CI ([@aklkv](https://github.com/aklkv))
  * [#986](https://github.com/IBM/carbon-components-ember/pull/986) feat: ship an agent skill with the addon ([@aklkv](https://github.com/aklkv))
  * [#971](https://github.com/IBM/carbon-components-ember/pull/971) feat(mcp): give apps' agents instructions for using the components ([@aklkv](https://github.com/aklkv))
  * [#957](https://github.com/IBM/carbon-components-ember/pull/957) feat: add carbon-components-ember-mcp, an MCP server for consumers ([@aklkv](https://github.com/aklkv))
* `carbon-components-ember`
  * [#1778](https://github.com/IBM/carbon-components-ember/pull/1778) feat: NumberInput reads enable-v12-release, as Carbon React's does ([@aklkv](https://github.com/aklkv))
  * [#1776](https://github.com/IBM/carbon-components-ember/pull/1776) feat: files in SessionShell, and the rest of the AI chat example ([@aklkv](https://github.com/aklkv))
  * [#1773](https://github.com/IBM/carbon-components-ember/pull/1773) feat: SessionShell draws Markdown answers, takes custom messages and announces answers ([@aklkv](https://github.com/aklkv))
  * [#1762](https://github.com/IBM/carbon-components-ember/pull/1762) feat: DataTable gives each row its original, typed record ([@aklkv](https://github.com/aklkv))
  * [#1753](https://github.com/IBM/carbon-components-ember/pull/1753) fix: what differed from Carbon's Storybooks in a review of every story ([@aklkv](https://github.com/aklkv))
  * [#1745](https://github.com/IBM/carbon-components-ember/pull/1745) feat: open a story in StackBlitz from its docs page ([@aklkv](https://github.com/aklkv))
  * [#1707](https://github.com/IBM/carbon-components-ember/pull/1707) feat: add HStack and VStack, and TabList's overflow button props ([@aklkv](https://github.com/aklkv))
  * [#1690](https://github.com/IBM/carbon-components-ember/pull/1690) feat: `CurrentLayer` and `CurrentTheme` tell a component which layer and theme it is in ([@aklkv](https://github.com/aklkv))
  * [#1700](https://github.com/IBM/carbon-components-ember/pull/1700) feat: apps can import what builds PromptLine's extensions ([@aklkv](https://github.com/aklkv))
  * [#1697](https://github.com/IBM/carbon-components-ember/pull/1697) AI Chat's prompt line takes its own suggestion list and tokens ([@aklkv](https://github.com/aklkv))
  * [#1689](https://github.com/IBM/carbon-components-ember/pull/1689) feat: AI Chat's ChatShell lays itself out by its width ([@aklkv](https://github.com/aklkv))
  * [#1679](https://github.com/IBM/carbon-components-ember/pull/1679) feat: AI Chat's Markdown renders tables and code in `Table` and `CodeSnippet` ([@aklkv](https://github.com/aklkv))
  * [#1678](https://github.com/IBM/carbon-components-ember/pull/1678) feat: add AI Chat's InputSendControl, StopStreamingButton and ErrorMessage ([@aklkv](https://github.com/aklkv))
  * [#1675](https://github.com/IBM/carbon-components-ember/pull/1675) feat: AI Chat's text goes through the `carbon.i18n` service ([@aklkv](https://github.com/aklkv))
  * [#1665](https://github.com/IBM/carbon-components-ember/pull/1665) feat: TextArea counts words and stops at the word limit, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1664](https://github.com/IBM/carbon-components-ember/pull/1664) feat: MenuItemSelectable takes @kind and @dangerDescription, and the remaining Carbon React differences have reasons ([@aklkv](https://github.com/aklkv))
  * [#1651](https://github.com/IBM/carbon-components-ember/pull/1651) feat: add AI Chat's ChatHeader and ChatPanel ([@aklkv](https://github.com/aklkv))
  * [#1650](https://github.com/IBM/carbon-components-ember/pull/1650) feat: AI Chat's Markdown takes markdown-it plugins and custom renderers ([@aklkv](https://github.com/aklkv))
  * [#1646](https://github.com/IBM/carbon-components-ember/pull/1646) feat: add Carbon React's preview DatePicker ([@aklkv](https://github.com/aklkv))
  * [#1634](https://github.com/IBM/carbon-components-ember/pull/1634) feat: AI Chat's ToolCallData and Transcript, icon-only ChatButton, autocomplete's `@attached`, and stories on Carbon AI Chat's pages ([@aklkv](https://github.com/aklkv))
  * [#1627](https://github.com/IBM/carbon-components-ember/pull/1627) feat: ContextMenu opens a Menu where the user right-clicks, as Carbon React's useContextMenu ([@aklkv](https://github.com/aklkv))
  * [#1628](https://github.com/IBM/carbon-components-ember/pull/1628) feat: AI Chat's MessagesShell, the message list's layout and autoscroll engine ([@aklkv](https://github.com/aklkv))
  * [#1621](https://github.com/IBM/carbon-components-ember/pull/1621) feat: add AI Chat's conversational search shell and citation card ([@aklkv](https://github.com/aklkv))
  * [#1618](https://github.com/IBM/carbon-components-ember/pull/1618) feat: add AI Chat's MessageItemShell, MessageByline, UserAvatar, UserMessageContent, SystemMessage and InlineError ([@aklkv](https://github.com/aklkv))
  * [#1620](https://github.com/IBM/carbon-components-ember/pull/1620) feat: add Carbon React's ChatButton and ChatButtonSkeleton ([@aklkv](https://github.com/aklkv))
  * [#1617](https://github.com/IBM/carbon-components-ember/pull/1617) feat: ClickableTile and RadioTile follow Carbon's v12 tile icon flags ([@aklkv](https://github.com/aklkv))
  * [#1612](https://github.com/IBM/carbon-components-ember/pull/1612) feat: Tooltip, Toggletip, ToggletipLabel and AILabel take the Popover props Carbon React passes on ([@aklkv](https://github.com/aklkv))
  * [#1611](https://github.com/IBM/carbon-components-ember/pull/1611) feat: Dropdown's selectedItem block, DatePicker's @invalid and @warn, and FilterableMultiSelect's @inputProps, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1610](https://github.com/IBM/carbon-components-ember/pull/1610) feat: charts take `@animations` ([@aklkv](https://github.com/aklkv))
  * [#1608](https://github.com/IBM/carbon-components-ember/pull/1608) feat: TextInput takes inline and xs, and TextInput, PasswordInput and TextArea render Carbon React's markup ([@aklkv](https://github.com/aklkv))
  * [#1581](https://github.com/IBM/carbon-components-ember/pull/1581) feat: ModalPresence, ComposedModalPresence and the enable-presence flag ([@aklkv](https://github.com/aklkv))
  * [#1579](https://github.com/IBM/carbon-components-ember/pull/1579) feat: NumberInput takes Carbon React's text mode, input attributes and stepper arguments ([@aklkv](https://github.com/aklkv))
  * [#1574](https://github.com/IBM/carbon-components-ember/pull/1574) feat: the list boxes read Carbon React's v12 floating flags, and Dropdown takes disabled items ([@aklkv](https://github.com/aklkv))
  * [#1551](https://github.com/IBM/carbon-components-ember/pull/1551) feat: add Carbon React's Tearsheet ([@aklkv](https://github.com/aklkv))
  * [#1537](https://github.com/IBM/carbon-components-ember/pull/1537) feat: a nested Layer is one level up, and FeatureFlags sets flags for part of the page ([@aklkv](https://github.com/aklkv))
  * [#1509](https://github.com/IBM/carbon-components-ember/pull/1509) feat: IconTab, TabsVertical and TabListVertical ([@aklkv](https://github.com/aklkv))
  * [#1504](https://github.com/IBM/carbon-components-ember/pull/1504) feat: text arguments' English defaults go through `carbon.i18n` ([@aklkv](https://github.com/aklkv))
  * [#1494](https://github.com/IBM/carbon-components-ember/pull/1494) feat: the `carbon.i18n` service translates the components' messages app-wide ([@aklkv](https://github.com/aklkv))
  * [#1495](https://github.com/IBM/carbon-components-ember/pull/1495) feat: FluidForm yields the inputs it makes fluid ([@aklkv](https://github.com/aklkv))
  * [#1487](https://github.com/IBM/carbon-components-ember/pull/1487) feat: DatePicker's month header, a fluid ButtonSet's order and Card's header actions, as Carbon React's ([@aklkv](https://github.com/aklkv))
  * [#1482](https://github.com/IBM/carbon-components-ember/pull/1482) feat: test helpers for apps, setupCarbon and selectItem ([@aklkv](https://github.com/aklkv))
  * [#1479](https://github.com/IBM/carbon-components-ember/pull/1479) feat: export the services for App#modules and engines ([@aklkv](https://github.com/aklkv))
  * [#1467](https://github.com/IBM/carbon-components-ember/pull/1467) feat: add Carbon React's Dialog ([@aklkv](https://github.com/aklkv))
  * [#1465](https://github.com/IBM/carbon-components-ember/pull/1465) feat: add Carbon React's PaginationNav ([@aklkv](https://github.com/aklkv))
  * [#1463](https://github.com/IBM/carbon-components-ember/pull/1463) feat: add Carbon React's ComboButton ([@aklkv](https://github.com/aklkv))
  * [#1462](https://github.com/IBM/carbon-components-ember/pull/1462) feat: add Carbon React's IconButton ([@aklkv](https://github.com/aklkv))
  * [#1455](https://github.com/IBM/carbon-components-ember/pull/1455) feat: add Carbon React's FluidDatePicker, FluidDatePickerInput and FluidDatePickerSkeleton ([@aklkv](https://github.com/aklkv))
  * [#1454](https://github.com/IBM/carbon-components-ember/pull/1454) feat: add Carbon React's FluidDropdown, FluidComboBox and FluidMultiSelect ([@aklkv](https://github.com/aklkv))
  * [#1452](https://github.com/IBM/carbon-components-ember/pull/1452) feat: add Carbon React's FluidSelect, FluidTextArea, FluidNumberInput, FluidTimePicker, FluidPasswordInput and FluidForm ([@aklkv](https://github.com/aklkv))
  * [#1446](https://github.com/IBM/carbon-components-ember/pull/1446) feat: add Carbon React's FluidSearch and FluidSearchSkeleton ([@aklkv](https://github.com/aklkv))
  * [#1434](https://github.com/IBM/carbon-components-ember/pull/1434) feat: Tag, Toggletip and TimePicker parity fixes ([@aklkv](https://github.com/aklkv))
  * [#1418](https://github.com/IBM/carbon-components-ember/pull/1418) feat: action and link objects take their elements' attributes ([@aklkv](https://github.com/aklkv))
  * [#1378](https://github.com/IBM/carbon-components-ember/pull/1378) feat: Menu and the multi-selects follow enable-v12-release ([@aklkv](https://github.com/aklkv))
  * [#1398](https://github.com/IBM/carbon-components-ember/pull/1398) feat: add Carbon React's Form ([@aklkv](https://github.com/aklkv))
  * [#1402](https://github.com/IBM/carbon-components-ember/pull/1402) feat: Dropdown takes Carbon React's autoAlign ([@aklkv](https://github.com/aklkv))
  * [#1372](https://github.com/IBM/carbon-components-ember/pull/1372) feat: ProgressBar and Popover follow Carbon's v12 flags ([@aklkv](https://github.com/aklkv))
  * [#1397](https://github.com/IBM/carbon-components-ember/pull/1397) feat: add Carbon React's CheckboxGroup ([@aklkv](https://github.com/aklkv))
  * [#1371](https://github.com/IBM/carbon-components-ember/pull/1371) feat: Carbon's feature flags as the carbon.feature-flags service ([@aklkv](https://github.com/aklkv))
  * [#1360](https://github.com/IBM/carbon-components-ember/pull/1360) feat: styles.css has Carbon's type classes and spacing tokens ([@aklkv](https://github.com/aklkv))
  * [#1359](https://github.com/IBM/carbon-components-ember/pull/1359) feat: the carbon.layers service's root, where layers render outside a modal ([@aklkv](https://github.com/aklkv))
  * [#1364](https://github.com/IBM/carbon-components-ember/pull/1364) feat: add Carbon React's ComposedModal ([@aklkv](https://github.com/aklkv))
  * [#1377](https://github.com/IBM/carbon-components-ember/pull/1377) feat: a toast from the notifications service takes attributes and content ([@aklkv](https://github.com/aklkv))
  * [#1313](https://github.com/IBM/carbon-components-ember/pull/1313) feat: TableHeader's AI label and Table's experimentalAutoAlign ([@aklkv](https://github.com/aklkv))
  * [#1316](https://github.com/IBM/carbon-components-ember/pull/1316) feat: export Carbon React's table toolbar and batch actions ([@aklkv](https://github.com/aklkv))
  * [#1315](https://github.com/IBM/carbon-components-ember/pull/1315) feat: add InlineCheckbox and Carbon React's table selection parts ([@aklkv](https://github.com/aklkv))
  * [#1314](https://github.com/IBM/carbon-components-ember/pull/1314) feat: export Carbon React's table expansion parts ([@aklkv](https://github.com/aklkv))
  * [#1298](https://github.com/IBM/carbon-components-ember/pull/1298) feat: link a Tab with @href or @route ([@aklkv](https://github.com/aklkv))
  * [#1338](https://github.com/IBM/carbon-components-ember/pull/1338) feat: DismissibleTag, OperationalTag and SelectableTag ([@aklkv](https://github.com/aklkv))
  * [#1308](https://github.com/IBM/carbon-components-ember/pull/1308) feat: export Carbon React's table parts ([@aklkv](https://github.com/aklkv))
  * [#1340](https://github.com/IBM/carbon-components-ember/pull/1340) feat: AccordionItem takes a title with markup in its title block ([@aklkv](https://github.com/aklkv))
  * [#1342](https://github.com/IBM/carbon-components-ember/pull/1342) feat: export DefinitionTooltip, as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1293](https://github.com/IBM/carbon-components-ember/pull/1293) feat: add Carbon for IBM Products' TruncatedText ([@aklkv](https://github.com/aklkv))
  * [#1276](https://github.com/IBM/carbon-components-ember/pull/1276) feat: add Carbon for IBM Products' PageHeader ([@aklkv](https://github.com/aklkv))
  * [#1268](https://github.com/IBM/carbon-components-ember/pull/1268) feat: add ButtonSet, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1270](https://github.com/IBM/carbon-components-ember/pull/1270) feat: add Carbon for IBM Products' EmptyState and FullPageError ([@aklkv](https://github.com/aklkv))
  * [#1266](https://github.com/IBM/carbon-components-ember/pull/1266) feat: add MenuButton, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1273](https://github.com/IBM/carbon-components-ember/pull/1273) feat: link out of an ember-engines engine with @externalRoute ([@aklkv](https://github.com/aklkv))
  * [#1271](https://github.com/IBM/carbon-components-ember/pull/1271) feat: add SidePanel, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1226](https://github.com/IBM/carbon-components-ember/pull/1226) feat: link a Tag's icon and label with @href or @route ([@aklkv](https://github.com/aklkv))
  * [#1227](https://github.com/IBM/carbon-components-ember/pull/1227) feat: link AI Chat Toolbar actions to the app's routes ([@aklkv](https://github.com/aklkv))
  * [#1240](https://github.com/IBM/carbon-components-ember/pull/1240) feat: add Card and AspectRatio, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1224](https://github.com/IBM/carbon-components-ember/pull/1224) feat: let a TreeNode be a link with @href or @route, as Carbon React's can ([@aklkv](https://github.com/aklkv))
  * [#1222](https://github.com/IBM/carbon-components-ember/pull/1222) feat: link to the app's routes with @route on Link, Button, BreadcrumbItem and OverflowMenuItem ([@aklkv](https://github.com/aklkv))
  * [#1213](https://github.com/IBM/carbon-components-ember/pull/1213) feat: show a Tag's cut-off label in a definition tooltip, as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1210](https://github.com/IBM/carbon-components-ember/pull/1210) feat: render menus, portals and toasts into an open Modal ([@aklkv](https://github.com/aklkv))
  * [#1200](https://github.com/IBM/carbon-components-ember/pull/1200) feat: add Copy, Carbon React's button with copy feedback ([@aklkv](https://github.com/aklkv))
  * [#1215](https://github.com/IBM/carbon-components-ember/pull/1215) feat: move between Menu's items with RovingFocus, adding Home and End ([@aklkv](https://github.com/aklkv))
  * [#1167](https://github.com/IBM/carbon-components-ember/pull/1167) feat: let BreadcrumbItem yield an OverflowMenu set up for a breadcrumb ([@aklkv](https://github.com/aklkv))
  * [#1161](https://github.com/IBM/carbon-components-ember/pull/1161) feat: give CodeSnippet Carbon React's row limits ([@aklkv](https://github.com/aklkv))
  * [#1136](https://github.com/IBM/carbon-components-ember/pull/1136) feat: add MultiSelect and FilterableMultiSelect, built on the ListBox parts ([@aklkv](https://github.com/aklkv))
  * [#1134](https://github.com/IBM/carbon-components-ember/pull/1134) feat: add ComboBox, built on the ListBox parts ([@aklkv](https://github.com/aklkv))
  * [#1135](https://github.com/IBM/carbon-components-ember/pull/1135) feat: let settled() wait for lazily loaded icons ([@aklkv](https://github.com/aklkv))
  * [#1111](https://github.com/IBM/carbon-components-ember/pull/1111) refactor: drop ember-primitives, showing OverflowMenu's tooltip with Tooltip ([@aklkv](https://github.com/aklkv))
  * [#1109](https://github.com/IBM/carbon-components-ember/pull/1109) feat(tooltip, toggletip): render through Popover, with floating auto-align ([@aklkv](https://github.com/aklkv))
  * [#1122](https://github.com/IBM/carbon-components-ember/pull/1122) feat: add the ListBox parts, and build Dropdown on them ([@aklkv](https://github.com/aklkv))
  * [#1127](https://github.com/IBM/carbon-components-ember/pull/1127) perf: declare sideEffects so barrel imports tree-shake ([@aklkv](https://github.com/aklkv))
  * [#1097](https://github.com/IBM/carbon-components-ember/pull/1097) feat(popover): position @autoAlign popovers with Floating UI in the top layer ([@aklkv](https://github.com/aklkv))
  * [#1114](https://github.com/IBM/carbon-components-ember/pull/1114) feat: add a copyToClipboard modifier, and copy through it ([@aklkv](https://github.com/aklkv))
  * [#1117](https://github.com/IBM/carbon-components-ember/pull/1117) feat(tabs): move between tabs with RovingFocus, keeping the tab stop on the selected tab ([@aklkv](https://github.com/aklkv))
  * [#1115](https://github.com/IBM/carbon-components-ember/pull/1115) feat: add a RovingFocus primitive, and keyboard navigation for TreeView ([@aklkv](https://github.com/aklkv))
  * [#955](https://github.com/IBM/carbon-components-ember/pull/955) feat: add Carbon React's skeleton components ([@aklkv](https://github.com/aklkv))
  * [#968](https://github.com/IBM/carbon-components-ember/pull/968) feat: AI labels on TextInput, NumberInput, Checkbox and RadioButton ([@aklkv](https://github.com/aklkv))
  * [#974](https://github.com/IBM/carbon-components-ember/pull/974) feat: add InlineLoading, and match Loading to Carbon React's ([@aklkv](https://github.com/aklkv))
  * [#954](https://github.com/IBM/carbon-components-ember/pull/954) feat: add AILabel and a decorator block on its hosts ([@aklkv](https://github.com/aklkv))
  * [#879](https://github.com/IBM/carbon-components-ember/pull/879) Carbon AI Chat: ChatSessionService persistence + chat-history integration ([@patricklx](https://github.com/patricklx))
  * [#880](https://github.com/IBM/carbon-components-ember/pull/880) Carbon AI Chat: multi-instance isolation for ChatSessionService (NamespaceService) ([@patricklx](https://github.com/patricklx))
  * [#876](https://github.com/IBM/carbon-components-ember/pull/876) Carbon AI Chat: port AudioPlayer and VideoPlayer components ([@patricklx](https://github.com/patricklx))
  * [#878](https://github.com/IBM/carbon-components-ember/pull/878) AI Chat: streaming cancellation for ChatSessionService ([@patricklx](https://github.com/patricklx))
  * [#877](https://github.com/IBM/carbon-components-ember/pull/877) Carbon AI Chat orchestration layer: carbon.ai-chat-session service + SessionShell ([@patricklx](https://github.com/patricklx))
  * [#870](https://github.com/IBM/carbon-components-ember/pull/870) Carbon AI Chat: port chat-history component family ([@patricklx](https://github.com/patricklx))
  * [#865](https://github.com/IBM/carbon-components-ember/pull/865) Carbon AI Chat batch 3: Processing, ChatButton, Toolbar, WorkspaceShell, FileUploads ([@patricklx](https://github.com/patricklx))
  * [#868](https://github.com/IBM/carbon-components-ember/pull/868) PromptLine: add the real suggestion popup (PromptLineAutocomplete) ([@patricklx](https://github.com/patricklx))
  * [#866](https://github.com/IBM/carbon-components-ember/pull/866) Add mention/command/autocomplete/starter Tiptap extensions to PromptLine ([@patricklx](https://github.com/patricklx))
  * [#864](https://github.com/IBM/carbon-components-ember/pull/864) PromptLine: IME composition guard + Tiptap preload fast path ([@patricklx](https://github.com/patricklx))
  * [#863](https://github.com/IBM/carbon-components-ember/pull/863) feat: add rich (Tiptap) editing mode to PromptLine ([@patricklx](https://github.com/patricklx))
  * [#862](https://github.com/IBM/carbon-components-ember/pull/862) feat: port Carbon AI Chat ChainOfThought, ReasoningSteps, Feedback, PromptLine components ([@patricklx](https://github.com/patricklx))
  * [#861](https://github.com/IBM/carbon-components-ember/pull/861) feat: port Carbon AI Chat Markdown component ([@patricklx](https://github.com/patricklx))
  * [#859](https://github.com/IBM/carbon-components-ember/pull/859) feat: port Carbon AI Chat Carousel component ([@patricklx](https://github.com/patricklx))
  * [#791](https://github.com/IBM/carbon-components-ember/pull/791) feat: implement Resizer component ([@patricklx](https://github.com/patricklx))
  * [#838](https://github.com/IBM/carbon-components-ember/pull/838) feat: port Carbon AI Chat Launcher and ChatShell components ([@patricklx](https://github.com/patricklx))

#### :bug: Bug Fix
* `carbon-components-ember`
  * [#1818](https://github.com/IBM/carbon-components-ember/pull/1818) SidePanel gives focus back when it closes ([@aklkv](https://github.com/aklkv))
  * [#1816](https://github.com/IBM/carbon-components-ember/pull/1816) fix: PageHeader stays above what scrolls under it ([@aklkv](https://github.com/aklkv))
  * [#1814](https://github.com/IBM/carbon-components-ember/pull/1814) fix: a field focused as a Modal opens isn't left under the fade ([@aklkv](https://github.com/aklkv))
  * [#1812](https://github.com/IBM/carbon-components-ember/pull/1812) fix: menus and clicks in a Modal whose content scrolls ([@aklkv](https://github.com/aklkv))
  * [#1808](https://github.com/IBM/carbon-components-ember/pull/1808) fix: focus goes back to the menu's trigger from a Modal an item opens ([@aklkv](https://github.com/aklkv))
  * [#1801](https://github.com/IBM/carbon-components-ember/pull/1801) fix: Tag needs no `@type`, and the feature flags no service ([@aklkv](https://github.com/aklkv))
  * [#1798](https://github.com/IBM/carbon-components-ember/pull/1798) fix: the published types name only types apps have ([@aklkv](https://github.com/aklkv))
  * [#1794](https://github.com/IBM/carbon-components-ember/pull/1794) VoiceOver reads a toast raised as a Modal or a menu closes ([@aklkv](https://github.com/aklkv))
  * [#1791](https://github.com/IBM/carbon-components-ember/pull/1791) Screen readers: a closed OverflowMenu reads as collapsed, and AI Chat's players say they're loading ([@aklkv](https://github.com/aklkv))
  * [#1777](https://github.com/IBM/carbon-components-ember/pull/1777) fix: AI Chat's code blocks count one line too many ([@aklkv](https://github.com/aklkv))
  * [#1766](https://github.com/IBM/carbon-components-ember/pull/1766) fix: screen readers read toasts, and toasts and Pagination don't lose focus ([@aklkv](https://github.com/aklkv))
  * [#1749](https://github.com/IBM/carbon-components-ember/pull/1749) fix: clamped texts notice more text arriving, and every PromptLine gets its rich editor ([@aklkv](https://github.com/aklkv))
  * [#1747](https://github.com/IBM/carbon-components-ember/pull/1747) fix: open Modals, Dialogs and popovers stay open when a keyed list moves them ([@aklkv](https://github.com/aklkv))
  * [#1743](https://github.com/IBM/carbon-components-ember/pull/1743) fix: vertical tabs in Firefox, and AI Chat's citation cards in the next Safari ([@aklkv](https://github.com/aklkv))
  * [#1731](https://github.com/IBM/carbon-components-ember/pull/1731) fix: form fields survive a form reset, and NumberInput keeps what's typed ([@aklkv](https://github.com/aklkv))
  * [#1737](https://github.com/IBM/carbon-components-ember/pull/1737) fix: AI Chat's Carousel follows views that are added, removed or moved ([@aklkv](https://github.com/aklkv))
  * [#1735](https://github.com/IBM/carbon-components-ember/pull/1735) fix: tabs count in page order, open panels keep the focus, and a Modal works inside a menu ([@aklkv](https://github.com/aklkv))
  * [#1733](https://github.com/IBM/carbon-components-ember/pull/1733) fix: typed and cleared dates in both date pickers, and their form reset ([@aklkv](https://github.com/aklkv))
  * [#1734](https://github.com/IBM/carbon-components-ember/pull/1734) fix: links in a SideNav that always shows can be reached with Tab, and other UI shell bugs ([@aklkv](https://github.com/aklkv))
  * [#1736](https://github.com/IBM/carbon-components-ember/pull/1736) fix: AI Chat keeps what's typed and the focus as its arguments and panels change ([@aklkv](https://github.com/aklkv))
  * [#1732](https://github.com/IBM/carbon-components-ember/pull/1732) fix: Slider's hidden inputs, steps and tooltip, and four form control bugs ([@aklkv](https://github.com/aklkv))
  * [#1727](https://github.com/IBM/carbon-components-ember/pull/1727) fix: list box gaps from Carbon React, and focus lost to a render ([@aklkv](https://github.com/aklkv))
  * [#1724](https://github.com/IBM/carbon-components-ember/pull/1724) fix: Modal's outside click, submitting on Enter, focus and presence ([@aklkv](https://github.com/aklkv))
  * [#1726](https://github.com/IBM/carbon-components-ember/pull/1726) fix: what counts as outside a Popover, and what's on top of what ([@aklkv](https://github.com/aklkv))
  * [#1725](https://github.com/IBM/carbon-components-ember/pull/1725) fix: rebuilding a list no longer loses focus or throws ([@aklkv](https://github.com/aklkv))
  * [#1718](https://github.com/IBM/carbon-components-ember/pull/1718) fix: a range picked in an open Popover keeps it open ([@aklkv](https://github.com/aklkv))
  * [#1701](https://github.com/IBM/carbon-components-ember/pull/1701) fix: StructuredList end-aligns the cell after its input, and DOM parity compares how components look ([@aklkv](https://github.com/aklkv))
  * [#1693](https://github.com/IBM/carbon-components-ember/pull/1693) fix: UI shell items take `@ariaCurrent`, and DOM parity covers the shell and the skeletons ([@aklkv](https://github.com/aklkv))
  * [#1692](https://github.com/IBM/carbon-components-ember/pull/1692) fix: a field keeps its message's `aria-describedby` beside the caller's ([@aklkv](https://github.com/aklkv))
  * [#1699](https://github.com/IBM/carbon-components-ember/pull/1699) AI Chat's components and stories look like upstream's ([@aklkv](https://github.com/aklkv))
  * [#1687](https://github.com/IBM/carbon-components-ember/pull/1687) fix: compare the floating and list box components' DOM with Carbon React's ([@aklkv](https://github.com/aklkv))
  * [#1686](https://github.com/IBM/carbon-components-ember/pull/1686) fix: Tearsheet plays its exit animation when it closes ([@aklkv](https://github.com/aklkv))
  * [#1673](https://github.com/IBM/carbon-components-ember/pull/1673) fix: AI Chat's toggles and steps keep up with `@open` and `@expanded` ([@aklkv](https://github.com/aklkv))
  * [#1662](https://github.com/IBM/carbon-components-ember/pull/1662) fix: what the user checks or opens in AI Chat's Markdown stays with its item ([@aklkv](https://github.com/aklkv))
  * [#1658](https://github.com/IBM/carbon-components-ember/pull/1658) test: fail tests that leave something behind ([@aklkv](https://github.com/aklkv))
  * [#1655](https://github.com/IBM/carbon-components-ember/pull/1655) fix(charts): follow the theme, and keep the points as data changes ([@aklkv](https://github.com/aklkv))
  * [#1653](https://github.com/IBM/carbon-components-ember/pull/1653) fix: components keep up with the arguments that set their state ([@aklkv](https://github.com/aklkv))
  * [#1648](https://github.com/IBM/carbon-components-ember/pull/1648) fix: close PreviewDatePicker's calendar on a click outside while a range's end is still to pick ([@aklkv](https://github.com/aklkv))
  * [#1645](https://github.com/IBM/carbon-components-ember/pull/1645) fix(ai-chat): name the Table's filter field and download button by default ([@aklkv](https://github.com/aklkv))
  * [#1632](https://github.com/IBM/carbon-components-ember/pull/1632) fix: PromptLine calls `@onReady` once, and a chip's `onSelect` on undo and redo ([@aklkv](https://github.com/aklkv))
  * [#1631](https://github.com/IBM/carbon-components-ember/pull/1631) fix: Menu opens at `@x` in a right-to-left page, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1630](https://github.com/IBM/carbon-components-ember/pull/1630) fix: Dropdown handles typing, Home, End, PageUp and PageDown as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1625](https://github.com/IBM/carbon-components-ember/pull/1625) fix: an Escape a part uses in a Modal sends the dialog no cancel ([@aklkv](https://github.com/aklkv))
  * [#1616](https://github.com/IBM/carbon-components-ember/pull/1616) fix: DataTable, HeaderPanel and AI Chat's ChatButton and Toolbar take upstream's fixes ([@aklkv](https://github.com/aklkv))
  * [#1580](https://github.com/IBM/carbon-components-ember/pull/1580) fix: Modal opens with focus on its primary button, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1568](https://github.com/IBM/carbon-components-ember/pull/1568) fix: a custom icon gets no `@size` where Carbon React passes none ([@aklkv](https://github.com/aklkv))
  * [#1570](https://github.com/IBM/carbon-components-ember/pull/1570) fix: Enter or Space on a MenuItem closes its menu, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1550](https://github.com/IBM/carbon-components-ember/pull/1550) fix: Modal and ComposedModal stay open while `@open` stays true ([@aklkv](https://github.com/aklkv))
  * [#1528](https://github.com/IBM/carbon-components-ember/pull/1528) fix: Tooltip doesn't open on focus from a mouse press, as in Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1496](https://github.com/IBM/carbon-components-ember/pull/1496) fix: picking an autocomplete suggestion keeps the chips before it ([@aklkv](https://github.com/aklkv))
  * [#1489](https://github.com/IBM/carbon-components-ember/pull/1489) fix: a clickable Card leaves the controls inside it their keys ([@aklkv](https://github.com/aklkv))
  * [#1476](https://github.com/IBM/carbon-components-ember/pull/1476) fix: AI Chat autocomplete gets chips' text, and a reordered history menu closes ([@aklkv](https://github.com/aklkv))
  * [#1437](https://github.com/IBM/carbon-components-ember/pull/1437) fix: DatePicker closes on outside clicks and keeps typed dates as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1439](https://github.com/IBM/carbon-components-ember/pull/1439) fix: a read-only Select or TimePickerSelect keeps its option on type-ahead ([@aklkv](https://github.com/aklkv))
  * [#1445](https://github.com/IBM/carbon-components-ember/pull/1445) fix: Search keeps its bottom border ([@aklkv](https://github.com/aklkv))
  * [#1436](https://github.com/IBM/carbon-components-ember/pull/1436) fix: DatePicker handles the keyboard as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1422](https://github.com/IBM/carbon-components-ember/pull/1422) fix: Checkbox, RadioButton, TableExpandRow and DatePicker parity fixes ([@aklkv](https://github.com/aklkv))
  * [#1417](https://github.com/IBM/carbon-components-ember/pull/1417) fix: FormInput's root renders only Carbon's classes ([@aklkv](https://github.com/aklkv))
  * [#1416](https://github.com/IBM/carbon-components-ember/pull/1416) fix: CodeSnippet's language label holds a test waiter until it shows ([@aklkv](https://github.com/aklkv))
  * [#1366](https://github.com/IBM/carbon-components-ember/pull/1366) fix: keep a caller's placeholder, disabled and readonly attributes on form controls ([@aklkv](https://github.com/aklkv))
  * [#1365](https://github.com/IBM/carbon-components-ember/pull/1365) fix: type Link's element as the anchor it renders ([@aklkv](https://github.com/aklkv))
  * [#1353](https://github.com/IBM/carbon-components-ember/pull/1353) fix: keep DataTable's search results in a plain array ([@aklkv](https://github.com/aklkv))
  * [#1333](https://github.com/IBM/carbon-components-ember/pull/1333) fix: templates render no whitespace around their text ([@aklkv](https://github.com/aklkv))
  * [#1327](https://github.com/IBM/carbon-components-ember/pull/1327) fix: an Escape pressed anywhere closes an open Tooltip ([@aklkv](https://github.com/aklkv))
  * [#1329](https://github.com/IBM/carbon-components-ember/pull/1329) fix: Modal focuses its close button when it opens, as Carbon React ([@aklkv](https://github.com/aklkv))
  * [#1322](https://github.com/IBM/carbon-components-ember/pull/1322) fix: an overflow menu's link items line their text up with its buttons ([@aklkv](https://github.com/aklkv))
  * [#1328](https://github.com/IBM/carbon-components-ember/pull/1328) fix: Link puts no space around its text ([@aklkv](https://github.com/aklkv))
  * [#1278](https://github.com/IBM/carbon-components-ember/pull/1278) fix: take externalRoute in EmptyState's action and link ([@aklkv](https://github.com/aklkv))
  * [#1225](https://github.com/IBM/carbon-components-ember/pull/1225) fix: line up TreeView rows with icons with the tree's edge ([@aklkv](https://github.com/aklkv))
  * [#1199](https://github.com/IBM/carbon-components-ember/pull/1199) fix: show Close in SideNav's footer while the side nav is open, as Carbon React does ([@aklkv](https://github.com/aklkv))
  * [#1236](https://github.com/IBM/carbon-components-ember/pull/1236) fix: declare the list boxes' sizes once, as Carbon React's ListBoxSize ([@aklkv](https://github.com/aklkv))
  * [#1197](https://github.com/IBM/carbon-components-ember/pull/1197) fix: re-run modifiers when their args change ([@aklkv](https://github.com/aklkv))
  * [#1195](https://github.com/IBM/carbon-components-ember/pull/1195) fix: replace bare setTimeout with ember-concurrency tasks ([@aklkv](https://github.com/aklkv))
  * [#1198](https://github.com/IBM/carbon-components-ember/pull/1198) fix: draw Pagination's arrows with Carbon React's carets ([@aklkv](https://github.com/aklkv))
  * [#1185](https://github.com/IBM/carbon-components-ember/pull/1185) fix: render DataTable's @isLoading as DataTableSkeleton does ([@aklkv](https://github.com/aklkv))
  * [#1162](https://github.com/IBM/carbon-components-ember/pull/1162) fix: apply defaults where each argument is read ([@aklkv](https://github.com/aklkv))
  * [#1141](https://github.com/IBM/carbon-components-ember/pull/1141) fix(pagination): bring the page back within range when @length shrinks ([@aklkv](https://github.com/aklkv))
  * [#1098](https://github.com/IBM/carbon-components-ember/pull/1098) fix: keep Popover and Toggletip open after a drag that ends outside ([@aklkv](https://github.com/aklkv))
  * [#1016](https://github.com/IBM/carbon-components-ember/pull/1016) fix(code-snippet): give CodeMirror's styles the page's CSP nonce ([@aklkv](https://github.com/aklkv))
  * [#1013](https://github.com/IBM/carbon-components-ember/pull/1013) fix(resizer): measure the siblings' initial sizes after they render ([@aklkv](https://github.com/aklkv))
  * [#969](https://github.com/IBM/carbon-components-ember/pull/969) fix: OverflowMenu placement, and the DataTable row menu ([@aklkv](https://github.com/aklkv))
  * [#970](https://github.com/IBM/carbon-components-ember/pull/970) fix(ai-chat): card footer buttons fill the footer ([@aklkv](https://github.com/aklkv))
  * [#975](https://github.com/IBM/carbon-components-ember/pull/975) fix(button): let a type="submit" Button submit its form ([@aklkv](https://github.com/aklkv))
  * [#942](https://github.com/IBM/carbon-components-ember/pull/942) fix: update the app re-export map for the chart parts ([@aklkv](https://github.com/aklkv))
  * [#934](https://github.com/IBM/carbon-components-ember/pull/934) fix(charts): derive chart state from its parts instead of render side effects ([@aklkv](https://github.com/aklkv))
  * [#933](https://github.com/IBM/carbon-components-ember/pull/933) fix(data-table): make expandable rows expand ([@aklkv](https://github.com/aklkv))
  * [#924](https://github.com/IBM/carbon-components-ember/pull/924) fix: component bugs found by the Storybook port ([@aklkv](https://github.com/aklkv))
  * [#881](https://github.com/IBM/carbon-components-ember/pull/881) fix: chat-history overflow-menu icon alignment + New chat button color ([@patricklx](https://github.com/patricklx))
* Other
  * [#1711](https://github.com/IBM/carbon-components-ember/pull/1711) fix: keep Storybook from running out of memory ([@aklkv](https://github.com/aklkv))

#### :memo: Documentation
* `carbon-components-ember`
  * [#1826](https://github.com/IBM/carbon-components-ember/pull/1826) docs: Modal's guide says when a click outside closes it ([@aklkv](https://github.com/aklkv))
  * [#1813](https://github.com/IBM/carbon-components-ember/pull/1813) docs: what loses focus after a Modal, and where a PageHeader goes ([@aklkv](https://github.com/aklkv))
  * [#1799](https://github.com/IBM/carbon-components-ember/pull/1799) docs: load Carbon in an app that has its own styles ([@aklkv](https://github.com/aklkv))
  * [#1787](https://github.com/IBM/carbon-components-ember/pull/1787) docs: the arguments tables list every argument and its default ([@aklkv](https://github.com/aklkv))
  * [#1788](https://github.com/IBM/carbon-components-ember/pull/1788) docs: an icon library page, to find an icon by what it shows ([@aklkv](https://github.com/aklkv))
  * [#1784](https://github.com/IBM/carbon-components-ember/pull/1784) docs: Menu's guide ([@aklkv](https://github.com/aklkv))
  * [#1771](https://github.com/IBM/carbon-components-ember/pull/1771) docs: a whole AI chat as an example ([@aklkv](https://github.com/aklkv))
  * [#1770](https://github.com/IBM/carbon-components-ember/pull/1770) docs: every section is in view in a docs page's menu ([@aklkv](https://github.com/aklkv))
  * [#1769](https://github.com/IBM/carbon-components-ember/pull/1769) docs: stories before the API on docs pages, and IBM's footer ([@aklkv](https://github.com/aklkv))
  * [#1754](https://github.com/IBM/carbon-components-ember/pull/1754) docs: stories have controls only for the args they read ([@aklkv](https://github.com/aklkv))
  * [#1752](https://github.com/IBM/carbon-components-ember/pull/1752) docs: give the AI labels a header cell in TableExpandRow's example ([@aklkv](https://github.com/aklkv))
  * [#1750](https://github.com/IBM/carbon-components-ember/pull/1750) docs: every story's example shows how to use the component ([@aklkv](https://github.com/aklkv))
  * [#1717](https://github.com/IBM/carbon-components-ember/pull/1717) docs: a Welcome page that says which Carbon we're synced with, and About preview ([@aklkv](https://github.com/aklkv))
  * [#1715](https://github.com/IBM/carbon-components-ember/pull/1715) docs: wait for an issue to be assigned before opening a pull request ([@aklkv](https://github.com/aklkv))
  * [#1705](https://github.com/IBM/carbon-components-ember/pull/1705) docs: links under the title, a table of contents and feedback on every docs page ([@aklkv](https://github.com/aklkv))
  * [#1688](https://github.com/IBM/carbon-components-ember/pull/1688) docs: bring the core stories and their parity notes up to date ([@aklkv](https://github.com/aklkv))
  * [#1672](https://github.com/IBM/carbon-components-ember/pull/1672) docs: every component's description reaches agents, and the parity report is current ([@aklkv](https://github.com/aklkv))
  * [#1641](https://github.com/IBM/carbon-components-ember/pull/1641) docs: describe every argument, and the stories Carbon React's pages describe ([@aklkv](https://github.com/aklkv))
  * [#1640](https://github.com/IBM/carbon-components-ember/pull/1640) docs: Carbon React's header links on every docs page ([@aklkv](https://github.com/aklkv))
  * [#1629](https://github.com/IBM/carbon-components-ember/pull/1629) docs: Storybook's toolbar sets the text direction, as Carbon React's does ([@aklkv](https://github.com/aklkv))
  * [#1626](https://github.com/IBM/carbon-components-ember/pull/1626) docs: port Carbon React's Icons, IBM Plex and HideAtBreakpoint pages, and stories missing from seven components ([@aklkv](https://github.com/aklkv))
  * [#1575](https://github.com/IBM/carbon-components-ember/pull/1575) docs: Carbon React's Examples/EmptyState page ([@aklkv](https://github.com/aklkv))
  * [#1542](https://github.com/IBM/carbon-components-ember/pull/1542) docs: Carbon React's Feature Flag pages for the floating components ([@aklkv](https://github.com/aklkv))
  * [#1497](https://github.com/IBM/carbon-components-ember/pull/1497) docs(storybook): Tooltip's Default is Carbon React's icon trigger, and each Label in Name skip says why ([@aklkv](https://github.com/aklkv))
  * [#1415](https://github.com/IBM/carbon-components-ember/pull/1415) docs: an app without Embroider's compat layer registers the services itself ([@aklkv](https://github.com/aklkv))
  * [#1252](https://github.com/IBM/carbon-components-ember/pull/1252) docs: list every component that takes @route in the agent skill ([@aklkv](https://github.com/aklkv))
  * [#1151](https://github.com/IBM/carbon-components-ember/pull/1151) docs: point references to the moved AGENTS.md sections at the skills ([@aklkv](https://github.com/aklkv))
* Other
  * [#1790](https://github.com/IBM/carbon-components-ember/pull/1790) docs: links to a story work from the docs' root address ([@aklkv](https://github.com/aklkv))
  * [#1530](https://github.com/IBM/carbon-components-ember/pull/1530) docs: say on an issue that you're taking it before you start ([@aklkv](https://github.com/aklkv))
  * [#1442](https://github.com/IBM/carbon-components-ember/pull/1442) docs: give the Stable milestone only to what the stable release needs ([@aklkv](https://github.com/aklkv))
  * [#1362](https://github.com/IBM/carbon-components-ember/pull/1362) docs: check Carbon v12 before building or changing a component ([@aklkv](https://github.com/aklkv))
  * [#1261](https://github.com/IBM/carbon-components-ember/pull/1261) docs: take a new contributor from clone to pull request ([@aklkv](https://github.com/aklkv))
  * [#1166](https://github.com/IBM/carbon-components-ember/pull/1166) docs(track-work): put HTML tags in PR titles in backticks ([@aklkv](https://github.com/aklkv))
* `carbon-components-ember-mcp`, `carbon-components-ember`
  * [#1714](https://github.com/IBM/carbon-components-ember/pull/1714) docs: agent setup steps that work in an app ([@aklkv](https://github.com/aklkv))
  * [#1708](https://github.com/IBM/carbon-components-ember/pull/1708) docs: add Carbon React's guidance to our docs pages ([@aklkv](https://github.com/aklkv))
  * [#1243](https://github.com/IBM/carbon-components-ember/pull/1243) docs: install the MCP server and set skills.dirs in the agent setup ([@aklkv](https://github.com/aklkv))

#### :house: Internal
* Other
  * [#1825](https://github.com/IBM/carbon-components-ember/pull/1825) ci: compare a pull request's story screenshots on GitHub ([@aklkv](https://github.com/aklkv))
  * [#1819](https://github.com/IBM/carbon-components-ember/pull/1819) chore: update ws, glob and minimatch past their advisories ([@aklkv](https://github.com/aklkv))
  * [#1793](https://github.com/IBM/carbon-components-ember/pull/1793) The screen reader workflow records everything VoiceOver says ([@aklkv](https://github.com/aklkv))
  * [#1763](https://github.com/IBM/carbon-components-ember/pull/1763) test: run the screen reader script with NVDA and VoiceOver in CI ([@aklkv](https://github.com/aklkv))
  * [#1758](https://github.com/IBM/carbon-components-ember/pull/1758) ci: lint the workflows with zizmor, and pin actions by commit ([@aklkv](https://github.com/aklkv))
  * [#1757](https://github.com/IBM/carbon-components-ember/pull/1757) ci: read-only preview builds, job timeouts, and Publish only for releases ([@aklkv](https://github.com/aklkv))
  * [#1703](https://github.com/IBM/carbon-components-ember/pull/1703) chore: the docs check records deliberate gaps, with their reasons ([@aklkv](https://github.com/aklkv))
  * [#1677](https://github.com/IBM/carbon-components-ember/pull/1677) feat: the argument check covers AI Chat's components ([@aklkv](https://github.com/aklkv))
  * [#1663](https://github.com/IBM/carbon-components-ember/pull/1663) chore: clear the dev tooling security alerts (CVE-2026-133245) ([@aklkv](https://github.com/aklkv))
  * [#1636](https://github.com/IBM/carbon-components-ember/pull/1636) chore: hold Rollup majors in Dependabot until @embroider/addon-dev accepts Rollup 5 ([@aklkv](https://github.com/aklkv))
  * [#1635](https://github.com/IBM/carbon-components-ember/pull/1635) chore(parity): compare docs with Carbon React's ([@aklkv](https://github.com/aklkv))
  * [#1609](https://github.com/IBM/carbon-components-ember/pull/1609) fix: the parity check stops asking to investigate FeatureFlags, and 14 caught-up components are synced ([@aklkv](https://github.com/aklkv))
  * [#1540](https://github.com/IBM/carbon-components-ember/pull/1540) test: DOM parity keeps comparing below a tag difference ([@aklkv](https://github.com/aklkv))
  * [#1515](https://github.com/IBM/carbon-components-ember/pull/1515) ci: run Release Plan Review by hand after relabeling, not on `pull_request_target` ([@aklkv](https://github.com/aklkv))
  * [#1430](https://github.com/IBM/carbon-components-ember/pull/1430) fix: the parity check compares with the Carbon release we pin ([@aklkv](https://github.com/aklkv))
  * [#1391](https://github.com/IBM/carbon-components-ember/pull/1391) chore: regenerate the ember-storybook patch from our rebased upstream PRs ([@aklkv](https://github.com/aklkv))
  * [#1389](https://github.com/IBM/carbon-components-ember/pull/1389) fix: dom-parity reads jsdom 31's inline styles as Chrome writes them ([@aklkv](https://github.com/aklkv))
  * [#1358](https://github.com/IBM/carbon-components-ember/pull/1358) chore: exclude IBM Products' ExpressiveCard and ProductiveCard from the parity check ([@aklkv](https://github.com/aklkv))
  * [#1354](https://github.com/IBM/carbon-components-ember/pull/1354) chore: send the parity check's GitHub requests on API version 2026-03-10 ([@aklkv](https://github.com/aklkv))
  * [#1296](https://github.com/IBM/carbon-components-ember/pull/1296) chore: carry ember-storybook's Blocks table fixes in our patch ([@aklkv](https://github.com/aklkv))
  * [#1220](https://github.com/IBM/carbon-components-ember/pull/1220) docs: check upstream-watch issues when upgrading Carbon ([@aklkv](https://github.com/aklkv))
  * [#1192](https://github.com/IBM/carbon-components-ember/pull/1192) chore: resolve the Node runtime to 24.22.1 ([@aklkv](https://github.com/aklkv))
  * [#1193](https://github.com/IBM/carbon-components-ember/pull/1193) ci: deploy gh-pages to GitHub Pages from a workflow ([@aklkv](https://github.com/aklkv))
  * [#1191](https://github.com/IBM/carbon-components-ember/pull/1191) ci: show what changed in each story that differs, in the PR comment ([@aklkv](https://github.com/aklkv))
  * [#1180](https://github.com/IBM/carbon-components-ember/pull/1180) ci: wait for main's screenshots of the branch's base while its run is going ([@aklkv](https://github.com/aklkv))
  * [#1177](https://github.com/IBM/carbon-components-ember/pull/1177) ci: report every scenario check, even when the addon didn't change ([@aklkv](https://github.com/aklkv))
  * [#1148](https://github.com/IBM/carbon-components-ember/pull/1148) chore(deps): keep markdown-it on ai-chat-components' major, and label Dependabot's PRs ([@aklkv](https://github.com/aklkv))
  * [#1058](https://github.com/IBM/carbon-components-ember/pull/1058) chore: add issue forms, a pull request template and a track-work skill ([@aklkv](https://github.com/aklkv))
  * [#1007](https://github.com/IBM/carbon-components-ember/pull/1007) chore: use pnpm 12.11.2 ([@aklkv](https://github.com/aklkv))
  * [#956](https://github.com/IBM/carbon-components-ember/pull/956) chore(parity): compare stories with Carbon React's ([@aklkv](https://github.com/aklkv))
  * [#973](https://github.com/IBM/carbon-components-ember/pull/973) chore(parity): compare each component's arguments with React's props ([@aklkv](https://github.com/aklkv))
  * [#945](https://github.com/IBM/carbon-components-ember/pull/945) chore: only run the build scripts we need ([@aklkv](https://github.com/aklkv))
  * [#941](https://github.com/IBM/carbon-components-ember/pull/941) fix(storybook): show each story's own code in "Show code" ([@aklkv](https://github.com/aklkv))
  * [#943](https://github.com/IBM/carbon-components-ember/pull/943) ci: remove a PR's docs preview whenever the PR closes ([@aklkv](https://github.com/aklkv))
  * [#890](https://github.com/IBM/carbon-components-ember/pull/890) docs: record dom-parity coverage inventory, schedule follow-up todos ([@patricklx](https://github.com/patricklx))
  * [#887](https://github.com/IBM/carbon-components-ember/pull/887) test: add DOM-parity harness comparing Ember components against @carbon/react ([@patricklx](https://github.com/patricklx))
  * [#885](https://github.com/IBM/carbon-components-ember/pull/885) fix: root-cause 3 CI-flaky test-app timing races ([@patricklx](https://github.com/patricklx))
  * [#882](https://github.com/IBM/carbon-components-ember/pull/882) fix(docs-app): resolve .module.scss?inline imports before embroider-resolver drops the query ([@patricklx](https://github.com/patricklx))
  * [#869](https://github.com/IBM/carbon-components-ember/pull/869) fix: docs-app default 'white' theme never got real custom-property injection ([@patricklx](https://github.com/patricklx))
* `carbon-components-ember`
  * [#1824](https://github.com/IBM/carbon-components-ember/pull/1824) chore: pnpm install writes the icon components ([@aklkv](https://github.com/aklkv))
  * [#1823](https://github.com/IBM/carbon-components-ember/pull/1823) test: the AI chat example's tests don't slow down its answers ([@aklkv](https://github.com/aklkv))
  * [#1792](https://github.com/IBM/carbon-components-ember/pull/1792) docs: the icon library page loads its icons in one file ([@aklkv](https://github.com/aklkv))
  * [#1786](https://github.com/IBM/carbon-components-ember/pull/1786) test: story tests that raced with a font, a fade and a scroll ([@aklkv](https://github.com/aklkv))
  * [#1779](https://github.com/IBM/carbon-components-ember/pull/1779) chore: Vite 8.4.6 ([@aklkv](https://github.com/aklkv))
  * [#1782](https://github.com/IBM/carbon-components-ember/pull/1782) test: story screenshots show the whole page ([@aklkv](https://github.com/aklkv))
  * [#1781](https://github.com/IBM/carbon-components-ember/pull/1781) ci: compare a pull request's size and lint time with its base ([@aklkv](https://github.com/aklkv))
  * [#1780](https://github.com/IBM/carbon-components-ember/pull/1780) test: run the QUnit suite on four pages at once ([@aklkv](https://github.com/aklkv))
  * [#1764](https://github.com/IBM/carbon-components-ember/pull/1764) test: name the style snapshots so Windows can check them out ([@aklkv](https://github.com/aklkv))
  * [#1756](https://github.com/IBM/carbon-components-ember/pull/1756) test: a new Ember app installs the packed addon every week ([@aklkv](https://github.com/aklkv))
  * [#1751](https://github.com/IBM/carbon-components-ember/pull/1751) test: story tests press real keys, and run in Firefox and WebKit every night ([@aklkv](https://github.com/aklkv))
  * [#1742](https://github.com/IBM/carbon-components-ember/pull/1742) test: CI builds an app with the built package ([@aklkv](https://github.com/aklkv))
  * [#1657](https://github.com/IBM/carbon-components-ember/pull/1657) test: stories fail on a `<style>` element without the page's nonce ([@aklkv](https://github.com/aklkv))
  * [#1642](https://github.com/IBM/carbon-components-ember/pull/1642) chore(deps): move to ember-storybook 0.7.0 ([@aklkv](https://github.com/aklkv))
  * [#1639](https://github.com/IBM/carbon-components-ember/pull/1639) test: accepted DOM differences, and a full run fails on stale entries ([@aklkv](https://github.com/aklkv))
  * [#1633](https://github.com/IBM/carbon-components-ember/pull/1633) fix: DatePicker's merge helpers stay out of the components barrel, and CI checks the barrels are committed ([@aklkv](https://github.com/aklkv))
  * [#1534](https://github.com/IBM/carbon-components-ember/pull/1534) test: wait for running transitions before a style snapshot, not a fixed delay ([@aklkv](https://github.com/aklkv))
  * [#1533](https://github.com/IBM/carbon-components-ember/pull/1533) refactor: Tooltip waits out a render with afterRender, not the run loop ([@aklkv](https://github.com/aklkv))
  * [#1524](https://github.com/IBM/carbon-components-ember/pull/1524) test: keep only the optimizeDeps the Storybook tests' scan can't find ([@aklkv](https://github.com/aklkv))
  * [#1521](https://github.com/IBM/carbon-components-ember/pull/1521) chore: sass-embedded 2, and hold Storybook majors in Dependabot until ember-storybook supports 11 ([@aklkv](https://github.com/aklkv))
  * [#1514](https://github.com/IBM/carbon-components-ember/pull/1514) chore(storybook): drop `oxc: false` from the story tests' Vite config ([@aklkv](https://github.com/aklkv))
  * [#1512](https://github.com/IBM/carbon-components-ember/pull/1512) chore: lint type imports, braces and blank lines, and keep eslint.config.mjs as the blueprint's ([@aklkv](https://github.com/aklkv))
  * [#1385](https://github.com/IBM/carbon-components-ember/pull/1385) chore(storybook): add `ibm-common.js` to manager/preview pages ([@kennylam](https://github.com/kennylam))
  * [#1491](https://github.com/IBM/carbon-components-ember/pull/1491) test: PageHeader's DOM parity no longer races its observers, and differences print as JSON ([@aklkv](https://github.com/aklkv))
  * [#1478](https://github.com/IBM/carbon-components-ember/pull/1478) chore: align with @ember/addon-blueprint 0.23.2 ([@aklkv](https://github.com/aklkv))
  * [#1433](https://github.com/IBM/carbon-components-ember/pull/1433) chore: story args and the Storybook theme type-check on Storybook 11 ([@aklkv](https://github.com/aklkv))
  * [#1404](https://github.com/IBM/carbon-components-ember/pull/1404) test: compare the outline shorthand in either browser order ([@aklkv](https://github.com/aklkv))
  * [#1346](https://github.com/IBM/carbon-components-ember/pull/1346) chore(deps): update ember-storybook to 0.5.1 ([@aklkv](https://github.com/aklkv))
  * [#1253](https://github.com/IBM/carbon-components-ember/pull/1253) refactor: observe Tabs' and AI Chat CodeSnippet's size through observeResize ([@aklkv](https://github.com/aklkv))
  * [#1254](https://github.com/IBM/carbon-components-ember/pull/1254) refactor: share the copied capture modifier, Enter/Space check and media timeout ([@aklkv](https://github.com/aklkv))
  * [#1256](https://github.com/IBM/carbon-components-ember/pull/1256) refactor: declare the form-field args once ([@aklkv](https://github.com/aklkv))
  * [#1214](https://github.com/IBM/carbon-components-ember/pull/1214) feat: add a reactive media query, with Carbon's breakpoints from @carbon/layout ([@aklkv](https://github.com/aklkv))
  * [#1238](https://github.com/IBM/carbon-components-ember/pull/1238) refactor: declare the notifications' shared args once ([@aklkv](https://github.com/aklkv))
  * [#1235](https://github.com/IBM/carbon-components-ember/pull/1235) docs: declare each arg, type and helper once, and lint shared args ([@aklkv](https://github.com/aklkv))
  * [#1242](https://github.com/IBM/carbon-components-ember/pull/1242) test: wait for images before story screenshots, and report why a tooltip stays open ([@aklkv](https://github.com/aklkv))
  * [#1188](https://github.com/IBM/carbon-components-ember/pull/1188) test: don't load Kaltura's page in the VideoPlayer test ([@aklkv](https://github.com/aklkv))
  * [#1172](https://github.com/IBM/carbon-components-ember/pull/1172) chore: check Markdown's spelling with cspell ([@aklkv](https://github.com/aklkv))
  * [#1155](https://github.com/IBM/carbon-components-ember/pull/1155) test(storybook): compare each story with its screenshot from main ([@aklkv](https://github.com/aklkv))
  * [#1147](https://github.com/IBM/carbon-components-ember/pull/1147) test(dom-parity): ignore whitespace in path data, and accept deliberate arg differences ([@aklkv](https://github.com/aklkv))
  * [#1119](https://github.com/IBM/carbon-components-ember/pull/1119) perf: share one ResizeObserver, delivering in the next frame ([@aklkv](https://github.com/aklkv))
  * [#1121](https://github.com/IBM/carbon-components-ember/pull/1121) refactor: defer work past the render with afterRender instead of ember-lifeline ([@aklkv](https://github.com/aklkv))
  * [#1112](https://github.com/IBM/carbon-components-ember/pull/1112) chore: import ember-modifier's modifier under its own name ([@aklkv](https://github.com/aklkv))
  * [#1095](https://github.com/IBM/carbon-components-ember/pull/1095) chore: lint stylesheets with Stylelint ([@aklkv](https://github.com/aklkv))
  * [#1074](https://github.com/IBM/carbon-components-ember/pull/1074) chore: patch Vite's dependency optimizer to hash scanned deps once ([@aklkv](https://github.com/aklkv))
  * [#1089](https://github.com/IBM/carbon-components-ember/pull/1089) chore: drop the classic compat build and ember-strict-application-resolver ([@aklkv](https://github.com/aklkv))
  * [#1080](https://github.com/IBM/carbon-components-ember/pull/1080) refactor: import icons from their own modules inside the addon ([@aklkv](https://github.com/aklkv))
  * [#1015](https://github.com/IBM/carbon-components-ember/pull/1015) test: run the stories under a strict CSP ([@aklkv](https://github.com/aklkv))
  * [#1012](https://github.com/IBM/carbon-components-ember/pull/1012) ci(stories): log requests that fail or are cut off ([@aklkv](https://github.com/aklkv))
  * [#992](https://github.com/IBM/carbon-components-ember/pull/992) chore: split create-files.mjs into icons.mjs and barrels.mjs, as `pnpm generate` ([@aklkv](https://github.com/aklkv))
  * [#1009](https://github.com/IBM/carbon-components-ember/pull/1009) test: fix the flaky IconIndicator and VideoPlayer stories ([@aklkv](https://github.com/aklkv))
  * [#972](https://github.com/IBM/carbon-components-ember/pull/972) chore: pin Carbon and TypeScript in pnpm catalogs, upgraded by hand ([@aklkv](https://github.com/aklkv))
  * [#952](https://github.com/IBM/carbon-components-ember/pull/952) docs(storybook): match Carbon React's story pages, names and Layer variants ([@aklkv](https://github.com/aklkv))
  * [#951](https://github.com/IBM/carbon-components-ember/pull/951) feat(storybook): serve the component docs to AI agents over MCP ([@aklkv](https://github.com/aklkv))
  * [#953](https://github.com/IBM/carbon-components-ember/pull/953) docs: rewrite the README and finish the Storybook intro ([@aklkv](https://github.com/aklkv))
  * [#950](https://github.com/IBM/carbon-components-ember/pull/950) chore: upgrade Octokit, jsdom, rollup, Babel and eslint-plugin-ember ([@aklkv](https://github.com/aklkv))
  * [#946](https://github.com/IBM/carbon-components-ember/pull/946) chore: workspace tooling for scripts and dom-parity, patch bumps and CI change detection ([@aklkv](https://github.com/aklkv))
  * [#940](https://github.com/IBM/carbon-components-ember/pull/940) chore: ESLint 10, Babel 8, and template linting through ESLint ([@aklkv](https://github.com/aklkv))
  * [#937](https://github.com/IBM/carbon-components-ember/pull/937) test: load Carbon's styles once instead of inlining them per test ([@aklkv](https://github.com/aklkv))
  * [#936](https://github.com/IBM/carbon-components-ember/pull/936) chore: replace ember-resources cells with tracked() values ([@aklkv](https://github.com/aklkv))
  * [#925](https://github.com/IBM/carbon-components-ember/pull/925) chore: retire docs-app; Storybook is the docs site ([@aklkv](https://github.com/aklkv))
  * [#923](https://github.com/IBM/carbon-components-ember/pull/923) feat: Storybook with every docs-app page ported (ember-storybook) ([@aklkv](https://github.com/aklkv))
  * [#921](https://github.com/IBM/carbon-components-ember/pull/921) chore: prune pnpm overrides and fix audit advisories ([@aklkv](https://github.com/aklkv))
  * [#919](https://github.com/IBM/carbon-components-ember/pull/919) chore: migrate to @ember/addon-blueprint and power-select 9 ([@aklkv](https://github.com/aklkv))
  * [#899](https://github.com/IBM/carbon-components-ember/pull/899) test: expand DOM-parity coverage to Accordion, Tabs/TabContent and StructuredList ([@patricklx](https://github.com/patricklx))
  * [#898](https://github.com/IBM/carbon-components-ember/pull/898) test: expand DOM-parity coverage to the indicator/progress family ([@patricklx](https://github.com/patricklx))
  * [#911](https://github.com/IBM/carbon-components-ember/pull/911) fix(icon): render Carbon's real svg root attributes for every icon ([@patricklx](https://github.com/patricklx))
  * [#895](https://github.com/IBM/carbon-components-ember/pull/895) test: expand DOM-parity coverage to static form controls ([@patricklx](https://github.com/patricklx))
  * [#894](https://github.com/IBM/carbon-components-ember/pull/894) test: expand DOM-parity coverage to the skeleton family ([@patricklx](https://github.com/patricklx))
  * [#889](https://github.com/IBM/carbon-components-ember/pull/889) fix: rework Tile selectable/expandable DOM shape, close dom-parity gaps ([@patricklx](https://github.com/patricklx))
  * [#888](https://github.com/IBM/carbon-components-ember/pull/888) test: expand DOM-parity coverage and fix gaps it surfaced ([@patricklx](https://github.com/patricklx))
  * [#883](https://github.com/IBM/carbon-components-ember/pull/883) fix: resolve or remove the 4 dead astroturf rules left by the .module.scss?inline fix ([@patricklx](https://github.com/patricklx))
* `carbon-components-ember-mcp`, `carbon-components-ember`
  * [#1484](https://github.com/IBM/carbon-components-ember/pull/1484) chore: update dependencies and pnpm, and drop the addon-dev patch ([@aklkv](https://github.com/aklkv))
  * [#1093](https://github.com/IBM/carbon-components-ember/pull/1093) chore: upgrade ember-source, Storybook, Vitest, Playwright and other patches ([@aklkv](https://github.com/aklkv))
* `carbon-components-ember-mcp`
  * [#1171](https://github.com/IBM/carbon-components-ember/pull/1171) chore: lint Markdown with markdownlint ([@aklkv](https://github.com/aklkv))

#### Committers: 3
- Alexey Kulakov ([@aklkv](https://github.com/aklkv))
- Patrick Pircher ([@patricklx](https://github.com/patricklx))
- [@kennylam](https://github.com/kennylam)

## Release (2026-09-10)

* carbon-components-ember 3.0.0 (major)

#### :boom: Breaking Change
* `carbon-components-ember`
  * [#792](https://github.com/IBM/carbon-components-ember/pull/792) fix: align Loading component with Carbon React API ([@patricklx](https://github.com/patricklx))
  * [#655](https://github.com/IBM/carbon-components-ember/pull/655) feat: rename SearchInput to Search for React parity ([@patricklx](https://github.com/patricklx))
  * [#656](https://github.com/IBM/carbon-components-ember/pull/656) feat: rename Menu to OverflowMenu for React parity ([@patricklx](https://github.com/patricklx))
  * [#649](https://github.com/IBM/carbon-components-ember/pull/649) feat: rename Radio/RadioGroup to RadioButton/RadioButtonGroup for React parity ([@patricklx](https://github.com/patricklx))
  * [#637](https://github.com/IBM/carbon-components-ember/pull/637) Rename UiShell export to UIShell for parity with React ([@patricklx](https://github.com/patricklx))

#### :rocket: Enhancement
* `carbon-components-ember`
  * [#830](https://github.com/IBM/carbon-components-ember/pull/830) feat: implement Layer component ([@patricklx](https://github.com/patricklx))
  * [#831](https://github.com/IBM/carbon-components-ember/pull/831) feat: implement Dropdown component ([@patricklx](https://github.com/patricklx))
  * [#834](https://github.com/IBM/carbon-components-ember/pull/834) feat: implement FileUploader component ([@patricklx](https://github.com/patricklx))
  * [#835](https://github.com/IBM/carbon-components-ember/pull/835) feat: implement DatePicker and DatePickerInput components ([@patricklx](https://github.com/patricklx))
  * [#793](https://github.com/IBM/carbon-components-ember/pull/793) feat: align CopyButton with React's public API ([@patricklx](https://github.com/patricklx))
  * [#768](https://github.com/IBM/carbon-components-ember/pull/768) feat: update Tabs for parity with Carbon React ([@patricklx](https://github.com/patricklx))
  * [#726](https://github.com/IBM/carbon-components-ember/pull/726) feat: add renderPageSelect and button tooltip position support to Pagination ([@patricklx](https://github.com/patricklx))
  * [#742](https://github.com/IBM/carbon-components-ember/pull/742) feat: add CSS Grid mode, ColumnHang and GridSettings to Grid ([@patricklx](https://github.com/patricklx))
  * [#767](https://github.com/IBM/carbon-components-ember/pull/767) feat: bring Tag component to parity with React ([@patricklx](https://github.com/patricklx))
  * [#738](https://github.com/IBM/carbon-components-ember/pull/738) feat: implement Menu component ([@patricklx](https://github.com/patricklx))
  * [#683](https://github.com/IBM/carbon-components-ember/pull/683) feat: implement NumberInput component ([@patricklx](https://github.com/patricklx))
  * [#678](https://github.com/IBM/carbon-components-ember/pull/678) feat: implement FluidTextInput component ([@patricklx](https://github.com/patricklx))
  * [#685](https://github.com/IBM/carbon-components-ember/pull/685) feat: implement remaining UIShell sub-components ([@patricklx](https://github.com/patricklx))
  * [#689](https://github.com/IBM/carbon-components-ember/pull/689) feat: implement IconIndicator component ([@patricklx](https://github.com/patricklx))
  * [#687](https://github.com/IBM/carbon-components-ember/pull/687) feat: implement FormGroup component ([@patricklx](https://github.com/patricklx))
  * [#675](https://github.com/IBM/carbon-components-ember/pull/675) feat: implement LayoutDirection component ([@patricklx](https://github.com/patricklx))
  * [#677](https://github.com/IBM/carbon-components-ember/pull/677) feat: implement PasswordInput component ([@patricklx](https://github.com/patricklx))
  * [#681](https://github.com/IBM/carbon-components-ember/pull/681) feat: implement FormItem component ([@patricklx](https://github.com/patricklx))
  * [#680](https://github.com/IBM/carbon-components-ember/pull/680) feat: implement OverflowMenuItem component ([@patricklx](https://github.com/patricklx))
  * [#679](https://github.com/IBM/carbon-components-ember/pull/679) feat: implement ListItem component ([@patricklx](https://github.com/patricklx))
  * [#674](https://github.com/IBM/carbon-components-ember/pull/674) feat: implement FormLabel component ([@patricklx](https://github.com/patricklx))
  * [#668](https://github.com/IBM/carbon-components-ember/pull/668) feat: implement Popover component ([@patricklx](https://github.com/patricklx))
  * [#670](https://github.com/IBM/carbon-components-ember/pull/670) feat: implement OrderedList component ([@patricklx](https://github.com/patricklx))
  * [#672](https://github.com/IBM/carbon-components-ember/pull/672) feat: implement TimePicker component ([@patricklx](https://github.com/patricklx))
  * [#673](https://github.com/IBM/carbon-components-ember/pull/673) feat: implement SelectItem component ([@patricklx](https://github.com/patricklx))
  * [#660](https://github.com/IBM/carbon-components-ember/pull/660) feat: implement Tooltip component ([@patricklx](https://github.com/patricklx))
  * [#663](https://github.com/IBM/carbon-components-ember/pull/663) feat: implement TileGroup component ([@patricklx](https://github.com/patricklx))
  * [#666](https://github.com/IBM/carbon-components-ember/pull/666) feat: implement Link component ([@patricklx](https://github.com/patricklx))
  * [#667](https://github.com/IBM/carbon-components-ember/pull/667) feat: implement Toggletip component ([@patricklx](https://github.com/patricklx))
  * [#665](https://github.com/IBM/carbon-components-ember/pull/665) feat: implement Layout component ([@patricklx](https://github.com/patricklx))
  * [#659](https://github.com/IBM/carbon-components-ember/pull/659) feat: implement TreeView component ([@patricklx](https://github.com/patricklx))
  * [#664](https://github.com/IBM/carbon-components-ember/pull/664) feat: implement TextInput component ([@patricklx](https://github.com/patricklx))
  * [#661](https://github.com/IBM/carbon-components-ember/pull/661) feat: implement Stack component ([@patricklx](https://github.com/patricklx))
  * [#650](https://github.com/IBM/carbon-components-ember/pull/650) feat: implement StructuredList component ([@patricklx](https://github.com/patricklx))
  * [#658](https://github.com/IBM/carbon-components-ember/pull/658) feat: implement ProgressIndicator component ([@patricklx](https://github.com/patricklx))
  * [#653](https://github.com/IBM/carbon-components-ember/pull/653) feat: implement TextArea component ([@patricklx](https://github.com/patricklx))
  * [#657](https://github.com/IBM/carbon-components-ember/pull/657) feat: implement Slider component ([@patricklx](https://github.com/patricklx))
  * [#652](https://github.com/IBM/carbon-components-ember/pull/652) feat: implement Portal component ([@patricklx](https://github.com/patricklx))
  * [#651](https://github.com/IBM/carbon-components-ember/pull/651) feat: implement SelectItemGroup component ([@patricklx](https://github.com/patricklx))
  * [#646](https://github.com/IBM/carbon-components-ember/pull/646) feat: implement SkeletonIcon component ([@patricklx](https://github.com/patricklx))
  * [#647](https://github.com/IBM/carbon-components-ember/pull/647) feat: implement Grid component ([@patricklx](https://github.com/patricklx))
  * [#648](https://github.com/IBM/carbon-components-ember/pull/648) feat: implement SkeletonText component ([@patricklx](https://github.com/patricklx))
  * [#642](https://github.com/IBM/carbon-components-ember/pull/642) Add Theme component (#499) ([@patricklx](https://github.com/patricklx))
  * [#635](https://github.com/IBM/carbon-components-ember/pull/635) Add ShapeIndicator component ([@patricklx](https://github.com/patricklx))
  * [#626](https://github.com/IBM/carbon-components-ember/pull/626) Add SkeletonPlaceholder component ([@patricklx](https://github.com/patricklx))
  * [#636](https://github.com/IBM/carbon-components-ember/pull/636) Add Text and TextDirection components ([@patricklx](https://github.com/patricklx))
  * [#632](https://github.com/IBM/carbon-components-ember/pull/632) Add UnorderedList component ([@patricklx](https://github.com/patricklx))
  * [#633](https://github.com/IBM/carbon-components-ember/pull/633) Add TabContent component ([@patricklx](https://github.com/patricklx))

#### :bug: Bug Fix
* `carbon-components-ember`
  * [#741](https://github.com/IBM/carbon-components-ember/pull/741) fix: update DataTable for xs sizing and header association (#707) ([@patricklx](https://github.com/patricklx))
  * [#735](https://github.com/IBM/carbon-components-ember/pull/735) fix: align TextArea with React parity ([@patricklx](https://github.com/patricklx))
  * [#734](https://github.com/IBM/carbon-components-ember/pull/734) fix: bump @carbon/styles for Link visited/icon display fixes ([@patricklx](https://github.com/patricklx))
  * [#736](https://github.com/IBM/carbon-components-ember/pull/736) fix: support xs size on PasswordInput ([@patricklx](https://github.com/patricklx))
  * [#725](https://github.com/IBM/carbon-components-ember/pull/725) fix: add autoAlign support to Tooltip ([@patricklx](https://github.com/patricklx))
  * [#654](https://github.com/IBM/carbon-components-ember/pull/654) fix: remove dead RadioGroup export breaking build ([@patricklx](https://github.com/patricklx))
  * [#336](https://github.com/IBM/carbon-components-ember/pull/336) search-input: use search task directly ([@patricklx](https://github.com/patricklx))
* Other
  * [#662](https://github.com/IBM/carbon-components-ember/pull/662) test: await settled() in OverflowMenu eventType regression test ([@patricklx](https://github.com/patricklx))

#### :house: Internal
* `carbon-components-ember`
  * [#850](https://github.com/IBM/carbon-components-ember/pull/850) refactor: migrate Popover off @ember/render-modifiers, unify close-on-outside-click with Toggletip ([@patricklx](https://github.com/patricklx))
  * [#846](https://github.com/IBM/carbon-components-ember/pull/846) refactor: migrate DataTable and Pagination off @ember/render-modifiers ([@patricklx](https://github.com/patricklx))
  * [#845](https://github.com/IBM/carbon-components-ember/pull/845) refactor: migrate Slider off @ember/render-modifiers, de-duplicate handle markup ([@patricklx](https://github.com/patricklx))
  * [#844](https://github.com/IBM/carbon-components-ember/pull/844) refactor: migrate simple render-modifiers components off @ember/render-modifiers ([@patricklx](https://github.com/patricklx))
  * [#842](https://github.com/IBM/carbon-components-ember/pull/842) refactor: retire bxClassNames decorator from Icon and Button ([@patricklx](https://github.com/patricklx))
  * [#843](https://github.com/IBM/carbon-components-ember/pull/843) refactor: type constructor owner as Owner instead of any ([@patricklx](https://github.com/patricklx))
  * [#688](https://github.com/IBM/carbon-components-ember/pull/688) chore(docs-app): upgrade @universal-ember/docs-support to 0.7.0 ([@patricklx](https://github.com/patricklx))
  * [#639](https://github.com/IBM/carbon-components-ember/pull/639) fix no live preview ([@patricklx](https://github.com/patricklx))
  * [#293](https://github.com/IBM/carbon-components-ember/pull/293) better docs support ([@patricklx](https://github.com/patricklx))
* Other
  * [#837](https://github.com/IBM/carbon-components-ember/pull/837) fix: explicitly install Playwright's chromium browser in CI ([@patricklx](https://github.com/patricklx))
  * [#829](https://github.com/IBM/carbon-components-ember/pull/829) feat(scripts): track carbon-ai-chat in parity-check alongside Carbon React ([@patricklx](https://github.com/patricklx))
  * [#832](https://github.com/IBM/carbon-components-ember/pull/832) fix: extract component name from any stories title depth in fix-parity-issue.sh ([@patricklx](https://github.com/patricklx))
  * [#833](https://github.com/IBM/carbon-components-ember/pull/833) fix: retry gh-pages push on race in deploy workflow ([@patricklx](https://github.com/patricklx))
  * [#743](https://github.com/IBM/carbon-components-ember/pull/743) docs(docs-app): wire up build-time .gjs.md docs, start .md migration ([@patricklx](https://github.com/patricklx))
  * [#755](https://github.com/IBM/carbon-components-ember/pull/755) fix(docs-app): remove dead docs-app.css link from index.html ([@patricklx](https://github.com/patricklx))
  * [#754](https://github.com/IBM/carbon-components-ember/pull/754) fix(docs): resolve the real source path for "Edit this page" ([@patricklx](https://github.com/patricklx))
  * [#745](https://github.com/IBM/carbon-components-ember/pull/745) docs: group related component docs into family folders ([@patricklx](https://github.com/patricklx))
  * [#744](https://github.com/IBM/carbon-components-ember/pull/744) chore(agents): teach parity + review loops idiomatic Ember patterns ([@patricklx](https://github.com/patricklx))
  * [#737](https://github.com/IBM/carbon-components-ember/pull/737) fix: retry gh-pages push on race with concurrent PR preview deploys ([@patricklx](https://github.com/patricklx))
  * [#722](https://github.com/IBM/carbon-components-ember/pull/722) fix(docs-app): re-implement live-demo shadow-DOM isolation as an opt-in rehype plugin ([@patricklx](https://github.com/patricklx))
  * [#662](https://github.com/IBM/carbon-components-ember/pull/662) test: await settled() in OverflowMenu eventType regression test ([@patricklx](https://github.com/patricklx))

#### Committers: 1
- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## Release (2025-06-23)

* carbon-components-ember 2.2.0 (minor)

#### :rocket: Enhancement
* `carbon-components-ember`
  * [#328](https://github.com/IBM/carbon-components-ember/pull/328) improve select component ([@patricklx](https://github.com/patricklx))

#### :bug: Bug Fix
* `carbon-components-ember`
  * [#335](https://github.com/IBM/carbon-components-ember/pull/335) fix radio input ([@patricklx](https://github.com/patricklx))
  * [#334](https://github.com/IBM/carbon-components-ember/pull/334) fix search input icons/label/placeholder ([@patricklx](https://github.com/patricklx))
  * [#333](https://github.com/IBM/carbon-components-ember/pull/333) fix form input component ([@patricklx](https://github.com/patricklx))
  * [#332](https://github.com/IBM/carbon-components-ember/pull/332) fix tile icons ([@patricklx](https://github.com/patricklx))
  * [#331](https://github.com/IBM/carbon-components-ember/pull/331) fix notification icons ([@patricklx](https://github.com/patricklx))
  * [#329](https://github.com/IBM/carbon-components-ember/pull/329) fix pagination component dropdowns to be inline ([@patricklx](https://github.com/patricklx))

#### Committers: 1
- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## Release (2025-06-19)

* carbon-components-ember 2.1.0 (minor)

#### :rocket: Enhancement
* `carbon-components-ember`
  * [#326](https://github.com/IBM/carbon-components-ember/pull/326) use dynamic import for carbon icons ([@patricklx](https://github.com/patricklx))

#### :bug: Bug Fix
* `carbon-components-ember`
  * [#327](https://github.com/IBM/carbon-components-ember/pull/327) fix menu ([@patricklx](https://github.com/patricklx))

#### Committers: 1
- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## Release (2025-06-09)

* carbon-components-ember 2.0.1 (patch)

#### :house: Internal
* `carbon-components-ember`
  * [#320](https://github.com/IBM/carbon-components-ember/pull/320) fix publish ([@patricklx](https://github.com/patricklx))
* Other
  * [#319](https://github.com/IBM/carbon-components-ember/pull/319) Prepare Release ([@github-actions[bot]](https://github.com/apps/github-actions))
  * [#318](https://github.com/IBM/carbon-components-ember/pull/318) Prepare Release ([@github-actions[bot]](https://github.com/apps/github-actions))
  * [#317](https://github.com/IBM/carbon-components-ember/pull/317) fix publish ([@patricklx](https://github.com/patricklx))

#### Committers: 2
- Patrick Pircher ([@patricklx](https://github.com/patricklx))
- [@github-actions[bot]](https://github.com/apps/github-actions)

## Release (2025-06-09)



#### :house: Internal
* [#318](https://github.com/IBM/carbon-components-ember/pull/318) Prepare Release ([@github-actions[bot]](https://github.com/apps/github-actions))
* [#317](https://github.com/IBM/carbon-components-ember/pull/317) fix publish ([@patricklx](https://github.com/patricklx))

#### Committers: 2
- Patrick Pircher ([@patricklx](https://github.com/patricklx))
- [@github-actions[bot]](https://github.com/apps/github-actions)

## Release (2025-06-09)



#### :house: Internal
* [#317](https://github.com/IBM/carbon-components-ember/pull/317) fix publish ([@patricklx](https://github.com/patricklx))

#### Committers: 1
- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## Release (2025-05-30)

* carbon-components-ember 2.0.0 (major)

#### :boom: Breaking Change
* `carbon-components-ember`
  * [#306](https://github.com/IBM/carbon-components-ember/pull/306) all icons as components ([@patricklx](https://github.com/patricklx))
  * [#303](https://github.com/IBM/carbon-components-ember/pull/303) use imported icons ([@patricklx](https://github.com/patricklx))
  * [#294](https://github.com/IBM/carbon-components-ember/pull/294) don't include full carbon styles ([@patricklx](https://github.com/patricklx))

#### :bug: Bug Fix
* `carbon-components-ember`
  * [#295](https://github.com/IBM/carbon-components-ember/pull/295) fix breadcrumbs for latest carbon styles ([@patricklx](https://github.com/patricklx))
  * [#272](https://github.com/IBM/carbon-components-ember/pull/272) fix modal service ([@patricklx](https://github.com/patricklx))

#### :house: Internal
* `carbon-components-ember`
  * [#305](https://github.com/IBM/carbon-components-ember/pull/305) improve tests ([@patricklx](https://github.com/patricklx))
  * [#302](https://github.com/IBM/carbon-components-ember/pull/302) use ember attacher ([@patricklx](https://github.com/patricklx))

#### Committers: 1
- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## Release (2024-11-16)

carbon-components-ember 1.0.2 (patch)

#### :bug: Bug Fix
* `carbon-components-ember`
  * [#246](https://github.com/IBM/carbon-components-ember/pull/246) fix accordion ([@patricklx](https://github.com/patricklx))

#### :house: Internal
* `carbon-components-ember`, `test-app`
  * [#232](https://github.com/IBM/carbon-components-ember/pull/232) update embroider vite ([@patricklx](https://github.com/patricklx))

#### Committers: 1
- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## Release (2024-07-14)

carbon-components-ember 1.0.1 (patch)

#### :bug: Bug Fix

- `carbon-components-ember`
  - [#231](https://github.com/IBM/carbon-components-ember/pull/231) fix missing declarations ([@patricklx](https://github.com/patricklx))

#### Committers: 1

- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## Release (2024-07-14)

carbon-components-ember 1.0.0 (major)

#### :boom: Breaking Change

- `carbon-components-ember`, `test-app`
  - [#217](https://github.com/IBM/carbon-components-ember/pull/217) v2 addon ([@patricklx](https://github.com/patricklx))
- Other
  - [#166](https://github.com/IBM/carbon-components-ember/pull/166) card component does not exist anymore ([@patricklx](https://github.com/patricklx))

#### :rocket: Enhancement

- [#178](https://github.com/IBM/carbon-components-ember/pull/178) data-table: fix search input & support expandable ([@patricklx](https://github.com/patricklx))
- [#172](https://github.com/IBM/carbon-components-ember/pull/172) add accordion ([@patricklx](https://github.com/patricklx))
- [#170](https://github.com/IBM/carbon-components-ember/pull/170) add radio button ([@patricklx](https://github.com/patricklx))
- [#168](https://github.com/IBM/carbon-components-ember/pull/168) data-table: support zebra style and size ([@patricklx](https://github.com/patricklx))

#### :bug: Bug Fix

- [#167](https://github.com/IBM/carbon-components-ember/pull/167) fix notifications style ([@patricklx](https://github.com/patricklx))

#### :house: Internal

- `carbon-components-ember`
  - [#225](https://github.com/IBM/carbon-components-ember/pull/225) Prepare Release ([@github-actions[bot]](https://github.com/apps/github-actions))
- Other
  - [#228](https://github.com/IBM/carbon-components-ember/pull/228) no chunks ([@patricklx](https://github.com/patricklx))
  - [#227](https://github.com/IBM/carbon-components-ember/pull/227) fix base ([@patricklx](https://github.com/patricklx))
  - [#226](https://github.com/IBM/carbon-components-ember/pull/226) build v2 first ([@patricklx](https://github.com/patricklx))
  - [#216](https://github.com/IBM/carbon-components-ember/pull/216) Delete .gitattributes ([@patricklx](https://github.com/patricklx))
  - [#213](https://github.com/IBM/carbon-components-ember/pull/213) fix ci ([@patricklx](https://github.com/patricklx))
  - [#212](https://github.com/IBM/carbon-components-ember/pull/212) Update nodejs.yml ([@patricklx](https://github.com/patricklx))
  - [#179](https://github.com/IBM/carbon-components-ember/pull/179) migrate toggle to gts ([@patricklx](https://github.com/patricklx))
  - [#171](https://github.com/IBM/carbon-components-ember/pull/171) add gts github highlighting ([@patricklx](https://github.com/patricklx))
  - [#169](https://github.com/IBM/carbon-components-ember/pull/169) process gts files for precompile ([@patricklx](https://github.com/patricklx))
  - [#164](https://github.com/IBM/carbon-components-ember/pull/164) migrate some components to gts ([@patricklx](https://github.com/patricklx))
  - [#165](https://github.com/IBM/carbon-components-ember/pull/165) fix ci ([@patricklx](https://github.com/patricklx))

#### Committers: 2

- Patrick Pircher ([@patricklx](https://github.com/patricklx))
- [@github-actions[bot]](https://github.com/apps/github-actions)

## Release (2024-07-14)

carbon-components-ember 1.0.0 (major)

#### :boom: Breaking Change

- `carbon-components-ember`, `test-app`
  - [#217](https://github.com/IBM/carbon-components-ember/pull/217) v2 addon ([@patricklx](https://github.com/patricklx))
- Other
  - [#166](https://github.com/IBM/carbon-components-ember/pull/166) card component does not exist anymore ([@patricklx](https://github.com/patricklx))

#### :rocket: Enhancement

- [#178](https://github.com/IBM/carbon-components-ember/pull/178) data-table: fix search input & support expandable ([@patricklx](https://github.com/patricklx))
- [#172](https://github.com/IBM/carbon-components-ember/pull/172) add accordion ([@patricklx](https://github.com/patricklx))
- [#170](https://github.com/IBM/carbon-components-ember/pull/170) add radio button ([@patricklx](https://github.com/patricklx))
- [#168](https://github.com/IBM/carbon-components-ember/pull/168) data-table: support zebra style and size ([@patricklx](https://github.com/patricklx))

#### :bug: Bug Fix

- [#167](https://github.com/IBM/carbon-components-ember/pull/167) fix notifications style ([@patricklx](https://github.com/patricklx))

#### :house: Internal

- [#228](https://github.com/IBM/carbon-components-ember/pull/228) no chunks ([@patricklx](https://github.com/patricklx))
- [#227](https://github.com/IBM/carbon-components-ember/pull/227) fix base ([@patricklx](https://github.com/patricklx))
- [#226](https://github.com/IBM/carbon-components-ember/pull/226) build v2 first ([@patricklx](https://github.com/patricklx))
- [#216](https://github.com/IBM/carbon-components-ember/pull/216) Delete .gitattributes ([@patricklx](https://github.com/patricklx))
- [#213](https://github.com/IBM/carbon-components-ember/pull/213) fix ci ([@patricklx](https://github.com/patricklx))
- [#212](https://github.com/IBM/carbon-components-ember/pull/212) Update nodejs.yml ([@patricklx](https://github.com/patricklx))
- [#179](https://github.com/IBM/carbon-components-ember/pull/179) migrate toggle to gts ([@patricklx](https://github.com/patricklx))
- [#171](https://github.com/IBM/carbon-components-ember/pull/171) add gts github highlighting ([@patricklx](https://github.com/patricklx))
- [#169](https://github.com/IBM/carbon-components-ember/pull/169) process gts files for precompile ([@patricklx](https://github.com/patricklx))
- [#164](https://github.com/IBM/carbon-components-ember/pull/164) migrate some components to gts ([@patricklx](https://github.com/patricklx))
- [#165](https://github.com/IBM/carbon-components-ember/pull/165) fix ci ([@patricklx](https://github.com/patricklx))

#### Committers: 1

- Patrick Pircher ([@patricklx](https://github.com/patricklx))

## 0.6.0 (2022-10-12)

#### :rocket: Enhancement

- [#19](https://github.com/patricklx/carbon-components-ember/pull/19) add full glint support ([@patricklx](https://github.com/patricklx))

#### Committers: 1

- Patrick Pircher ([@patricklx](https://github.com/patricklx))
