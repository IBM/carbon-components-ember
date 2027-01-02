# Components

Every docs page, with the first sentence of its description. Read a page for the component's import, guidance, arguments, blocks and examples.

## AI Chat

- [Audio player](components/audio-player.md): `AudioPlayer` plays audio for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
- [Audio player/Transcript](components/transcript.md): A transcript for audio or video, such as an `AudioPlayer`'s, behind a toggle that shows and hides it.
- [Card](components/ai-chat-card.md): `Card` is a card container for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat), typically rendered inside a message in `ChatShell`'s `<:messages>` block.
- [Card/Card Footer](components/card-footer.md): `CardFooter` renders a row of action buttons for a `Card`'s `<:footer>` block, driven entirely by an `@actions` array rather than yielded content.
- [Card/Preview Card](components/card-steps.md): `CardSteps` renders a vertical list of steps — e.g. an agent's reasoning or progress trail — for use inside a `Card`'s `<:body>` block.
- [Carousel](components/carousel.md): `Carousel` is a view-stack carousel for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
- [Chain of thought](components/chain-of-thought.md): `ChainOfThought` and its yielded `ChainOfThoughtStep` render a collapsible list of tool-call-style steps for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
- [Chain of thought/Step](components/chain-of-thought-step.md): One step of a `ChainOfThought`, the component it yields: a numbered title with a status icon, and a body that opens and closes.
- [Chain of thought/Toggle](components/chain-of-thought-toggle.md): A standalone disclosure button for a `ChainOfThought` panel.
- [Chain of thought/Tool call data](components/tool-call-data.md): A tool call's details, for the body of a `ChainOfThought` step: what it's for (`<:description>`), the tool's name, and what it was called with (`<:input>`) and returned (`<:output>`).
- [Chat button](components/ai-chat-chat-button.md): `ChatButton` is a button styled for AI Chat surfaces: a taller pill radius than this addon's plain `Button`, plus an `@isQuickAction` variant (a small, outlined chip used for quick-reply-style options) that can be marked `@isSelected` once chosen.
- [Chat button/Skeleton](components/chat-button-skeleton.md): Loading placeholder for `ChatButton`.
- [Chat history](components/chat-history.md): `ChatHistory` is the entry-point shell for the chat history feature: a `header`/`toolbar`/`content` block, assembled from `ChatHistoryHeader`, `ChatHistoryToolbar`, `ChatHistoryContent` and `ChatHistoryPanel` (in turn yielding `ChatHistoryPanelItems`, `ChatHistoryPanelItem` and `ChatHistoryPanelMenu`).
- [Chat history/Content](components/chat-history-content.md): Scroll container for a `ChatHistoryPanel` (or a `ChatHistoryLoading`), showing an optional live-announced results count above the list.
- [Chat history/Delete panel](components/chat-history-delete-panel.md): Confirmation overlay for deleting a chat history item, typically absolutely positioned over a `ChatHistoryPanel`.
- [Chat history/Header](components/chat-history-header.md): Title bar for a `ChatHistory`'s `header` block, with an optional close button.
- [Chat history/Loading](components/chat-history-loading.md): Loading placeholder rendered inside a `ChatHistoryContent` while chat history is being fetched: four short skeleton lines followed by four two-line skeleton paragraphs.
- [Chat history/Panel](components/chat-history-panel.md): A `cds--side-nav`-styled panel listing chat history items, yielding `ChatHistoryPanelItems` pre-bound with `@showActions`.
- [Chat history/Panel item](components/chat-history-panel-item.md): A single chat history entry: a selectable row with a name and an overflow-actions menu, or (when `@rename` is set) swapped for a `ChatHistoryPanelItemInput`.
- [Chat history/Panel item input](components/chat-history-panel-item-input.md): Rename input swapped in for a `ChatHistoryPanelItem` while `@rename` is set: a text field plus cancel/save icon buttons, auto-focused and selected on mount.
- [Chat history/Panel items](components/chat-history-panel-items.md): Plain list wrapper (`role='list'`) for a `ChatHistoryPanel`'s items - yields both `ChatHistoryPanelItem` and `ChatHistoryPanelMenu` pre-bound with `@showActions`, so top-level items and collapsible groups can be mixed directly in the default block.
- [Chat history/Panel menu](components/chat-history-panel-menu.md): A collapsible group of `ChatHistoryPanelItem`s (e.g. "Today", "Yesterday"), rendered inside a `ChatHistoryPanelItems`.
- [Chat history/Search item](components/chat-history-search-item.md): A single search-result row (name + date), typically rendered while a `ChatHistoryToolbar`'s search field has an active query.
- [Chat history/Toolbar](components/chat-history-toolbar.md): Toolbar for a `ChatHistory`'s `toolbar` block: an optional search field, plus a "new chat" icon button.
- [Chat shell](components/chat-shell.md): `ChatShell` is the layout shell for a [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat) window: header, messages, input, and an optional history and workspace.
- [Chat shell/Header](components/chat-header.md): Use `ChatHeader` for the header of a chat window, on top of `Toolbar`: navigation (a back button or an overflow menu), a title and name, actions that can overflow, and `title`, `navigation`, `decorator` and `fixedActions` blocks.
- [Chat shell/Input](components/prompt-line-shell-input.md): `ChatShell`'s `input` block holding a `PromptLineShell` with a `PromptLine`, as an app composes its input.
- [Chat shell/Panels](components/chat-panel.md): Use `ChatPanel` for panels over the chat, in `ChatShell`'s `panels` block, with `header`, `body` and `footer` blocks.
- [Code snippet](components/ai-chat-code-snippet.md): `CodeSnippet` is a CodeMirror 6 powered code display/editor: syntax highlighting, line folding, and a collapse/expand affordance for long snippets.
- [Conversational search/Citation card](components/citation-card.md): `CitationCard` shows one source for a conversational search answer.
- [Conversational search/Shell](components/conversational-search-shell.md): `ConversationalSearchShell` lays out an answer, a citations toggle and host-supplied citations.
- [Feedback](components/feedback.md): `Feedback` renders a panel requesting free-text and/or categorized feedback on a chat response, typically opened from a `FeedbackButtons` thumbs-down click.
- [Feedback/Buttons](components/feedback-buttons.md): `FeedbackButtons` renders a thumbs-up / thumbs-down pair used to collect quick feedback on a chat response, each optionally wired to its own details panel (typically a `Feedback`) via `aria-controls` (`@panelId` + `-feedback-positive`/`-feedback-negative`).
- [File uploads](components/file-uploads.md): `FileUploads` displays a list of staged file uploads with status indicators (uploading / done / error), and announces upload-state changes to screen readers.
- [File uploads/Item](components/file-upload-item.md): A single file chip with an optional media preview or file-type icon.
- [Launcher](components/launcher.md): `Launcher` is the floating button that opens a [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat) window.
- [Markdown](components/markdown.md): `Markdown` parses `@markdown` with `markdown-it` (CommonMark, plus tables, strikethrough, autolinking, GFM task lists, and `==highlight==` extended syntax) and renders it as sanitized, Carbon-styled HTML.
- [Message item shell](components/message-item-shell.md): `MessageItemShell` is the frame for one message row, with named blocks for the byline, the content (the default block), attachments and the footer.
- [Message item shell/Inline error](components/inline-error.md): `InlineError` is an error row: an error icon followed by error text.
- [Message item shell/Message byline](components/message-byline.md): `MessageByline` is the top section of a message: an optional avatar in a fixed square box, the sender label, a timestamp and optional reasoning controls.
- [Message item shell/System message](components/system-message.md): `SystemMessage` is a status line between messages.
- [Message item shell/User avatar](components/user-avatar.md): `UserAvatar` shows a person as a profile image, the first letter of their name, or a default user icon.
- [Message item shell/User message content](components/user-message-content.md): `UserMessageContent` renders a sent user message, which may include text, chips and host-owned custom nodes.
- [Messages shell](components/messages-shell.md): `MessagesShell` is the layout container for the chat message list.
- [Processing](components/processing.md): `Processing` renders a three-dot "processing"/"thinking" animation, used to indicate an in-progress assistant response.
- [Prompt line](components/prompt-line.md): `PromptLine` is the editing surface of the chat input stack, typically composed inside a `PromptLineShell`'s `<:editor>` block.
- [Prompt line/Autocomplete](components/prompt-line-autocomplete.md): The suggestion overlay for `PromptLine`'s mention (`@`), command (`/`), autocomplete, and starter-prompt Tiptap extensions, which `buildCarbonExtensions` from `carbon-components-ember/ai-chat/prompt-line` builds (see **AI Chat/Prompt line**).
- [Prompt line/Error message](components/error-message.md): `ErrorMessage` is an error above the prompt line, for `PromptLineShell`'s `<:fieldMessaging>`.
- [Prompt line/Input send control](components/input-send-control.md): `InputSendControl` is the prompt line's send button, for `PromptLineShell`'s `<:sendControl>`.
- [Prompt line shell](components/prompt-line-shell.md): Layout-only composer chrome for the chat input: `PromptLineShell` defines six named blocks (`<:editor>`, `<:messageActions>`, `<:fileUploads>`, `<:autocompleteContent>`, `<:fieldMessaging>`, `<:sendControl>`) and the spacing/border treatment around them.
- [Prompt line/Stop streaming button](components/stop-streaming-button.md): `StopStreamingButton` stops a response while it streams.
- [Reasoning steps](components/reasoning-steps.md): Displays a list of reasoning steps.
- [Reasoning steps/Step](components/reasoning-steps-step.md): Represents a single entry within the reasoning steps timeline.
- [Reasoning steps/Toggle](components/reasoning-steps-toggle.md): A dedicated toggle button for expanding or collapsing reasoning steps.
- [Session shell](components/session-shell.md): `SessionShell` is a whole chat: this addon's `Launcher`, `ChatShell`, `MessagesShell` and `PromptLine`, wired to the `carbon.ai-chat-session` service, which holds the messages and whether the chat is open.
- [Table](components/ai-chat-table.md): The AI Chat `Table` (exported as `Table`, not `DataTable` — see `DataTable` for the general-purpose Carbon data table) is a sortable, filterable, paginated table for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat), with a built-in CSV download action.
- [Toolbar](components/toolbar.md): `Toolbar` renders a horizontal action bar: a navigation area, a title, and a row of icon-button actions.
- [Truncated text](components/ai-chat-truncated-text.md): `TruncatedText` clamps text (or arbitrary block content) to a maximum number of `@lines`, revealing the rest via a tooltip (`@type="tooltip"`, the default) or an inline expand/collapse toggle (`@type="expand"`).
- [Video player](components/video-player.md): `VideoPlayer` plays video for [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat).
- [Workspace shell](components/workspace-shell.md): `WorkspaceShell` is the outer AI Chat "workspace" surface: a vertical stack of an optional toolbar, notification area, header, scrollable body and footer.
- [Workspace shell/Body](components/workspace-shell-body.md): The main, scrollable content area of a `WorkspaceShell`.
- [Workspace shell/Footer](components/workspace-shell-footer.md): The footer section of a `WorkspaceShell`: a row of action buttons that reorders (ghost/tertiary actions lead, primary trails) and stacks vertically once the shell narrows below 671px.
- [Workspace shell/Header](components/workspace-shell-header.md): The header section of a `WorkspaceShell`: a title, an optional subtitle/description, and action content - optionally collapsible.

## Charts

- [LineChart](components/line-chart.md): A line chart, rendered by `@carbon/charts`: one line per `TabularData` group.
- [PieChart](components/pie-chart.md): A pie chart, rendered by `@carbon/charts`: one slice per `TabularData` group.
- [SimpleBarChart](components/simple-bar-chart.md): A simple bar chart, rendered by `@carbon/charts`.

## Components

- [Accordion](components/accordion.md): An accordion component is an element that organizes content into collapsible sections, enabling users to expand or collapse them for efficient information presentation and navigation.
- [Accordion/AccordionSkeleton](components/accordion-skeleton.md): A loading placeholder for an `Accordion`: `@count` items, with the first one open unless `@open` is `false`.
- [AILabel](components/ai-label.md): An AI label marks content that AI generated or influenced.
- [AspectRatio](components/aspect-ratio.md): Keeps its content at a fixed width to height ratio, whatever its width.
- [Breadcrumb](components/breadcrumb.md): The breadcrumb is a secondary navigation pattern that helps a user understand the hierarchy among levels and navigate back through them.
- [Breadcrumb/BreadcrumbSkeleton](components/breadcrumb-skeleton.md): A loading placeholder for a `Breadcrumb` trail of `@items` items.
- [Button](components/button.md): Buttons are used to initialize an action.
- [Button/ButtonSkeleton](components/button-skeleton.md): A loading placeholder for a `Button`, in any of its sizes.
- [Button/Set Of Buttons](components/button-set.md): Buttons side by side, flush against each other, or stacked with `@stacked`.
- [Checkbox](components/checkbox.md): Checkboxes are used when there are multiple items to select in a list.
- [Checkbox/CheckboxGroup](components/checkbox-group.md): A `<fieldset>` that groups `Checkbox`es under a legend (`@legendText`, with `@legendId` for the fieldset to be labelled by), with `@helperText`, or `@invalidText` and `@warnText` for `@invalid` and `@warn`.
- [Checkbox/CheckboxSkeleton](components/checkbox-skeleton.md): A loading placeholder for a `Checkbox` and its label.
- [CodeSnippet](components/code-snippet.md): Code snippets are strings or small blocks of reusable code that can be copied and inserted in a code file.
- [CodeSnippet/CodeSnippetSkeleton](components/code-snippet-skeleton.md): A loading placeholder for a `CodeSnippet`: one line for `single`, three for `multi`.
- [ComboBox](components/combo-box.md): `ComboBox` is a text input with a listbox of items: typing narrows the choice, or with `@allowCustomValue`, sets a value of its own.
- [ComboBox/Feature Flag](components/combo-box-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the ComboBox's menu on its `@direction` side, as wide as the field, so an ancestor doesn't clip it.
- [ComboButton](components/combo-button.md): A primary action with a menu of additional actions.
- [ComboButton/Feature Flag](components/combo-button-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, the ComboButton's menu stays on its `@menuAlignment` side rather than flipping when there's no room, and stays shown when the ComboButton is scrolled out of view inside its container.
- [ComposedModal](components/composed-modal.md): A modal put together from parts: `ComposedModal` yields a `ModalHeader`, a `ModalBody` and a `ModalFooter` (`as |ModalHeader ModalBody ModalFooter|`), each already connected to it.
- [ComposedModal/Feature Flags](components/composed-modal-feature-flags.md): Carbon React's ComposedModal reads three flags.
- [Copy](components/copy.md): `Copy` is Carbon React's Copy: a button whose tooltip shows `@feedback` for `@feedbackTimeout` when it's clicked.
- [CopyButton](components/copy-button.md): `CopyButton` is an icon-only button that shows a "Copied!" tooltip when it's clicked.
- [DataTable/Basic](components/data-table-basic.md): Data tables organize and display data efficiently.
- [DataTable/Batch Actions](components/data-table-batch-actions.md): `table.TableBatchActions` is the batch bar for the table's selected rows, shown once a row is selected and wired to the table's `Cancel`.
- [DataTable/Dynamic](components/data-table-dynamic.md): `DataTable` follows the `@rows` and `@headers` it is given: rows and headers can be added at any time, and the sort, the filter, and the selection and expansion of the rows that stay carry over.
- [DataTable/Expansion](components/data-table-expansion.md): A `table.TableExpandRow @row={{row}}` toggles its row, and the table keeps which rows are expanded.
- [DataTable/Filtering](components/data-table-filtering.md): Give a `TableToolbarSearch` `@onChange={{table.onInputChange}}` and the table shows the rows with a cell that contains the search, ignoring case.
- [DataTable/Pagination](components/data-table-pagination.md): `DataTable` doesn't page its rows.
- [DataTable/Selection](components/data-table-selection.md): `table.TableSelectAll` and `table.TableSelectRow @row={{row}}` select rows, and the table keeps the selection: read it from the yielded `table.selectedRows`.
- [DataTable/Skeleton](components/data-table-skeleton.md): A loading placeholder for a table, as Carbon React's DataTableSkeleton.
- [DataTable/Sorting](components/data-table-sorting.md): `@isSortable` lets users sort by every header, and a header's own `isSortable` overrides it.
- [DataTable/Toolbar](components/data-table-toolbar.md): `table.TableToolbar` takes the table's size when it is `xs` or `sm`, and yields `Content`, which yields the toolbar's search and menu with that size.
- [DataTable/WithAILabel](components/data-table-with-ai-label.md): A row's AI label goes in the `<:decorator>` block of its `table.TableRow`, or of its `table.TableExpandRow` if it expands.
- [DatePicker](components/date-picker.md): DatePicker lets a user pick a date, or a range of dates, from a calendar dropdown, or type one into a plain field.
- [DatePicker/DatePickerInput](components/date-picker-input.md): The text `<input>` rendered for each field of a `DatePicker`: one for a `single` or `simple` picker, two (start and end) for a `range` picker.
- [DatePicker/DatePickerSkeleton](components/date-picker-skeleton.md): A loading placeholder for a `DatePicker`; `@range` shows two inputs.
- [DefinitionTooltip](components/definition-tooltip.md): A `DefinitionTooltip` explains a term in running text, such as an abbreviation or a date with its full timestamp.
- [Dropdown](components/dropdown.md): `Dropdown` is a single-select field that opens a listbox of items on click.
- [Dropdown/DropdownSkeleton](components/dropdown-skeleton.md): A loading placeholder for a `Dropdown`.
- [Dropdown/Feature Flag](components/dropdown-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the Dropdown's menu on its `@direction` side, as wide as the field and no taller than the room there, so an ancestor doesn't clip it.
- [FileUploader](components/file-uploader.md): `FileUploader` lets a user upload one or more files via a button that opens the native file picker, showing every selected file with the same `@filenameStatus`.
- [FileUploader/Feature Flag](components/file-uploader-feature-flag.md): With the `enable-enhanced-file-uploader` flag, `@onChange` reports every change to the files: adding, removing and clearing them, as its data's `action` says.
- [FileUploader/FileUploaderButton](components/file-uploader-button.md): A button that opens the native file picker for a hidden `<input type="file">`, and then shows the picked file name (or the number of files) as its label unless `@disableLabelChanges` is set.
- [FileUploader/FileUploaderDropContainer](components/file-uploader-drop-container.md): A drop target for files, with a hidden file picker as the click/keyboard fallback.
- [FileUploader/FileUploaderItem](components/file-uploader-item.md): One selected file in a `FileUploader`: its name plus a status icon that follows `@status` (`uploading`, `complete`, or `edit`, which shows a delete button that calls `@onDelete` with the item’s `@uuid`).
- [FileUploader/FileUploaderSkeleton](components/file-uploader-skeleton.md): A loading placeholder for a `FileUploader`: the title, the description and the button.
- [Fluid Components/FluidComboBox](components/fluid-combo-box.md): `FluidComboBox` is a `ComboBox` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider.
- [Fluid Components/FluidComboBox/FluidComboBoxSkeleton](components/fluid-combo-box-skeleton.md): A loading placeholder for a `FluidComboBox`.
- [Fluid Components/FluidDatePicker](components/fluid-date-picker.md): FluidDatePicker is a DatePicker in the fluid style, for fluid forms: the field fills its container and the invalid or warning text sits inside it.
- [Fluid Components/FluidDatePicker/FluidDatePickerSkeleton](components/fluid-date-picker-skeleton.md): A loading placeholder for a `FluidDatePicker`.
- [Fluid Components/FluidDropdown](components/fluid-dropdown.md): `FluidDropdown` is a `Dropdown` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider.
- [Fluid Components/FluidDropdown/FluidDropdownSkeleton](components/fluid-dropdown-skeleton.md): A loading placeholder for a `FluidDropdown`.
- [Fluid Components/FluidForm](components/fluid-form.md): FluidForm is a Form in the fluid style.
- [Fluid Components/FluidMultiSelect](components/fluid-multi-select.md): `FluidMultiSelect` is a `MultiSelect` in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and shows the invalid or warning text below it, after a divider.
- [Fluid Components/FluidMultiSelect/FluidMultiSelectSkeleton](components/fluid-multi-select-skeleton.md): A loading placeholder for a `FluidMultiSelect`.
- [Fluid Components/FluidNumberInput](components/fluid-number-input.md): FluidNumberInput is a NumberInput in the fluid style, for fluid forms: it fills its container and puts its label inside the field.
- [Fluid Components/FluidNumberInput/FluidNumberInputSkeleton](components/fluid-number-input-skeleton.md): A loading placeholder for a `FluidNumberInput`.
- [Fluid Components/FluidPasswordInput](components/fluid-password-input.md): FluidPasswordInput is a PasswordInput in the fluid style, for fluid forms: it fills its container, puts its label inside the field, and masks the value behind a show/hide toggle.
- [Fluid Components/FluidSearch](components/fluid-search.md): FluidSearch is a Search in the fluid style, for fluid forms: it fills its container and puts its label inside the field.
- [Fluid Components/FluidSearch/FluidSearchSkeleton](components/fluid-search-skeleton.md): A loading placeholder for a `FluidSearch`.
- [Fluid Components/FluidSelect](components/fluid-select.md): FluidSelect is a Select in the fluid style, for fluid forms: it fills its container, and its label and any invalid or warning text sit inside the field.
- [Fluid Components/FluidSelect/FluidSelectSkeleton](components/fluid-select-skeleton.md): A loading placeholder for a `FluidSelect`.
- [Fluid Components/FluidTextArea](components/fluid-text-area.md): FluidTextArea is a TextArea in the fluid style, for fluid forms: it fills its container, and its label and any invalid or warning text sit inside the field.
- [Fluid Components/FluidTextArea/FluidTextAreaSkeleton](components/fluid-text-area-skeleton.md): A loading placeholder for a `FluidTextArea`.
- [Fluid Components/FluidTextInput](components/fluid-text-input.md): FluidTextInput is a text input variant with fluid styling - a full-width bottom divider and inline validation message, intended for use in fluid forms.
- [Fluid Components/FluidTextInput/FluidTextInputSkeleton](components/fluid-text-input-skeleton.md): A loading placeholder for a `FluidTextInput`.
- [Fluid Components/FluidTimePicker](components/fluid-time-picker.md): FluidTimePicker is a time field in the fluid style, with the `FluidTimePickerSelect`s it yields beside it, such as for AM and PM or the time zone.
- [Fluid Components/FluidTimePicker/FluidTimePickerSelect](components/fluid-time-picker-select.md): A FluidSelect for beside a `FluidTimePicker`'s field, such as for AM and PM.
- [Fluid Components/FluidTimePicker/FluidTimePickerSkeleton](components/fluid-time-picker-skeleton.md): A loading placeholder for a `FluidTimePicker`: the time field and two selects, or one with `@isOnlyTwo`.
- [Form](components/form.md): `Form` renders a `<form class="cds--form">` around its contents.
- [FormGroup](components/form-group.md): `FormGroup` renders a `<fieldset>` with a `<legend>`, used to group related form controls together under a shared heading.
- [FormItem](components/form-item.md): `FormItem` is a simple layout wrapper that provides consistent spacing between a form control and its label/helper text.
- [FormLabel](components/form-label.md): `FormLabel` renders a standalone `<label>` element styled to match the rest of the Carbon form controls.
- [FullPageError](components/full-page-error.md): A whole page telling people the page they asked for isn't available, as Carbon React's `FullPageError`, which it exports from v12: usually a wrong URL (`@kind="404"`) or missing permissions (`@kind="403"`); `custom`, the default, fits any other error.
- [IconButton](components/icon-button.md): An icon button shows only its icon, in a tooltip that names it with `@label`.
- [InlineCheckbox](components/inline-checkbox.md): `InlineCheckbox` is the checkbox in a table's selection cells, as Carbon React's.
- [InlineLoading](components/inline-loading.md): Shows that something is in progress, finished or failed, in place of the control that started it.
- [Layer](components/layer.md): The `Layer` component renders content on a specific Carbon layer.
- [Layer/CurrentLayer](components/current-layer.md): Yields the `level` of the layer it's on, as Carbon React's `useLayer` hook returns it: what a `Layer` in its place would have.
- [LayoutDirection](components/layout-direction.md): The `LayoutDirection` component sets the reading direction (`ltr` or `rtl`) for a part of the page.
- [Link](components/link.md): Links are used as navigational elements.
- [ListItem](components/list-item.md): A `ListItem` renders a single `<li>` element with the styles needed for it to work as a child of `OrderedList` or `UnorderedList`.
- [Loading](components/loading.md): A spinner for content that is loading.
- [Menu](components/menu.md): Menu is a low-level building block for rendering a floating list of actions, such as a context menu.
- [MenuButton](components/menu-button.md): A button that opens a menu of actions.
- [MenuButton/Feature Flag](components/menu-button-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, the MenuButton's menu stays on its `@menuAlignment` side rather than flipping when there's no room.
- [Modal](components/modal.md): Modals focus the user's attention exclusively on one task or piece of information.
- [Modal/Feature Flags](components/modal-feature-flags.md): Carbon React's Modal reads three flags.
- [MultiSelect](components/multi-select.md): `MultiSelect` is a field that opens a listbox of checkable items, for choosing any number of them.
- [MultiSelect/Feature Flag](components/multi-select-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions the MultiSelect's menu on its `@direction` side, as wide as the field and no taller than the room there, so an ancestor doesn't clip it.
- [Notifications/Actionable](components/actionable-notification-actionable.md): Use an actionable notification when the user needs to act.
- [Notifications/Actionable/Feature Flag](components/actionable-notification-feature-flag.md): With the `enable-focus-wrap-without-sentinels` flag, Carbon React's `ActionableNotification` keeps focus inside it without the hidden elements it otherwise puts around its content to catch it: Tab on its last control moves to its first, and Shift+Tab on its first to its last.
- [Notifications/Callout](components/callout.md): A callout is the most passive notification: a styled block of information that loads with the page's content, next to what it relates to.
- [Notifications/Inline](components/inline-notification.md): Inline notifications show up in task flows, usually at the top of the primary content area or next to the item they relate to, to tell users the status of an action.
- [Notifications/Toast](components/toast-notification.md): Toast notifications are non-modal, time-based messages that slide in at the top right of the screen.
- [Notifications/ToastNotificationList](components/toast-notification-list.md): Shows toasts from anywhere in an app.
- [NumberInput](components/number-input.md): NumberInput allows the user to enter a number, and to increment/decrement the value using stepper buttons.
- [NumberInput/NumberInputSkeleton](components/number-input-skeleton.md): A loading placeholder for a `NumberInput`.
- [OrderedList](components/ordered-list.md): Ordered lists are groupings of related content where the order of the items within the group is meaningful.
- [OverflowMenu](components/overflow-menu.md): A button that opens a menu of actions for the thing it sits next to.
- [PageHeader](components/page-header.md): A page's heading, as Carbon React's PageHeader: breadcrumbs, title, actions and tabs that collapse and stick to the top of the page as it scrolls.
- [Pagination](components/pagination.md): Pages through a list.
- [Pagination/PaginationSkeleton](components/pagination-skeleton.md): A loading placeholder for a `Pagination` bar.
- [PaginationNav](components/pagination-nav.md): Page links with previous and next buttons, and a select for the pages between them.
- [PasswordInput](components/password-input.md): PasswordInput allows the user to enter a single line of text that is masked by default, with a toggle button to reveal or hide the value.
- [Popover](components/popover.md): `Popover` is used for triggering a pop-up next to a trigger element, typically a button, in a given direction.
- [Popover/Feature Flag](components/popover-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a popover, so an ancestor doesn't clip it.
- [Portal](components/portal.md): Helper component for rendering content within a portal.
- [ProgressBar](components/progress-bar.md): A progress bar shows how far a process, such as an upload, has got.
- [ProgressIndicator](components/progress-indicator.md): A progress indicator guides users through a task of several steps, showing the ones they've completed, the one they're on and those still to come.
- [ProgressIndicator/ProgressIndicatorSkeleton](components/progress-indicator-skeleton.md): A loading placeholder for a `ProgressIndicator` of four steps.
- [RadioButton](components/radio-button.md): Radio buttons are used when there is a list of two or more options that are mutually exclusive and the user must select exactly one choice.
- [RadioButton/RadioButtonGroup](components/radio-button-group.md): A `<fieldset>` that groups mutually exclusive `RadioButton`s, with `@helperText`, `@invalidText` or `@warnText` below it.
- [RadioButton/RadioButtonSkeleton](components/radio-button-skeleton.md): A loading placeholder for a `RadioButton` and its label.
- [Search](components/search.md): Search allows users to enter a term to be used to find specific content, filtering out results that don't match.
- [Search/SearchSkeleton](components/search-skeleton.md): A loading placeholder for a `Search` field.
- [Select](components/select.md): `Select` is a native `<select>` styled as a Carbon field.
- [Select/SelectSkeleton](components/select-skeleton.md): A loading placeholder for a `Select`.
- [SelectItem](components/select-item.md): `SelectItem` renders a native `<option>` element.
- [SelectItemGroup](components/select-item-group.md): `SelectItemGroup` renders a native `<optgroup>` element, which groups related `SelectItem`s inside a `Select`.
- [SidePanel](components/side-panel.md): Side panels keep users in context of a page while performing tasks like navigating, editing, viewing details, or configuring something new.
- [Skeleton/AISkeleton](components/ai-skeleton-text.md): Skeletons for content that AI is generating: `AISkeletonText`, `AISkeletonPlaceholder` and `AISkeletonIcon` are `SkeletonText`, `SkeletonPlaceholder` and `SkeletonIcon` with the AI gradient.
- [Skeleton/SkeletonIcon](components/skeleton-icon.md): A placeholder for an icon while content is loading.
- [Skeleton/SkeletonPlaceholder](components/skeleton-placeholder.md): A generic placeholder block shown while content is loading.
- [Skeleton/SkeletonText](components/skeleton-text.md): A placeholder for text while content is loading.
- [Slider](components/slider.md): Sliders provide a visual indication of adjustable content, where the user can increase or decrease the value by moving the handle along a horizontal track.
- [Slider/SliderSkeleton](components/slider-skeleton.md): A loading placeholder for a `Slider`.
- [StructuredList](components/structured-list-wrapper-structured-list.md): Structured lists group related content, such as terms and their definitions, in rows and columns.
- [StructuredList/Feature Flag](components/structured-list-wrapper-feature-flag.md): A selectable list with its radio icons column, which Carbon's `enable-v12-structured-list-visible-icons` Sass flag keeps visible.
- [StructuredList/StructuredListSkeleton](components/structured-list-skeleton.md): A loading placeholder for a `StructuredListWrapper`, with a header row and `@rowCount` rows.
- [Table/Table](components/table.md): `Table` and its parts build a data table by hand, as Carbon React's `Table`, `TableHead`, `TableBody`, `TableRow`, `TableHeader` and `TableCell`, imported from `carbon-components-ember/components`.
- [Table/TableBatchActions](components/table-batch-actions.md): `TableBatchActions` replaces a table's toolbar while rows are selected, as Carbon React's.
- [Table/TableContainer](components/table-container.md): `TableContainer` gives a hand-built table its title and description, as Carbon React's.
- [Table/TableExpandRow](components/table-expand-row.md): `TableExpandRow` is a row with a button that expands the `TableExpandedRow` after it, as Carbon React's `TableExpandRow` and `TableExpandedRow`.
- [Table/TableHeader](components/table-header.md): `TableHeader` is a column header.
- [Table/TableSelectAll](components/table-select-all.md): `TableSelectAll` is the header cell that selects every row, as Carbon React's.
- [Table/TableSelectRow](components/table-select-row.md): `TableSelectRow` is the cell that selects a row, as Carbon React's.
- [Table/TableToolbar](components/table-toolbar.md): `TableToolbar` sits above a table, as Carbon React's.
- [Tabs](components/tabs.md): `Tabs` holds the selection and yields `TabList` and `TabPanels`, as Carbon React's composed API.
- [Tabs/TabsSkeleton](components/tabs-skeleton.md): A loading placeholder for `Tabs`: render it in place of `Tabs` while the tabs load.
- [Tag](components/tag.md): Tags label, categorize or organize items with a keyword or two.
- [Tag/TagSkeleton](components/tag-skeleton.md): A loading placeholder for a `Tag`.
- [Tearsheet](components/tearsheet.md): A tearsheet: a modal that covers most of the page for a task of its own.
- [TextArea](components/text-area.md): TextArea allows the user to enter multiple lines of text.
- [TextArea/TextAreaSkeleton](components/text-area-skeleton.md): A loading placeholder for a `TextArea`.
- [TextInput](components/text-input.md): TextInput allows the user to enter a single line of text.
- [TextInput/TextInputSkeleton](components/text-input-skeleton.md): A loading placeholder for a `TextInput`.
- [Theme](components/theme.md): The Theme component applies one of the Carbon themes (`white`, `g10`, `g90`, `g100`) to a section of your page.
- [Theme/CurrentTheme](components/current-theme.md): Yields the `theme` it's in and whether that's a dark one, as Carbon React's `useTheme` hook returns them: the nearest `Theme`'s, or else the app's, from the `carbon.theme` service.
- [Tile](components/tile.md): A tile is a highly flexible component for displaying a wide variety of content.
- [Tile/Feature Flag](components/tile-feature-flag.md): With `enable-v12-tile-default-icons`, a `ClickableTile` without `@renderIcon` shows an arrow, and an error icon while disabled.
- [TimePicker](components/time-picker.md): `TimePicker` renders a text `<input>` for entering a time, optionally paired with one or more `TimePickerSelect` components (e.g. for AM/PM and time zone) rendered next to it: the block yields one that takes `@disabled` and `@readOnly` from the picker.
- [TimePicker/TimePickerSelect](components/time-picker-select.md): A compact native `<select>` rendered next to the `TimePicker` field, e.g. for AM/PM or a time zone.
- [Toggle](components/toggle.md): A toggle is used to quickly switch between two possible states.
- [Toggle/Feature Flag](components/toggle-feature-flag.md): With Carbon's `enable-v12-toggle-reduced-label-spacing` Sass flag, the toggle sits closer to its label.
- [Toggle/ToggleSkeleton](components/toggle-skeleton.md): A loading placeholder for a `Toggle`.
- [Toggletip](components/toggletip.md): A `Toggletip` is used to provide extra information about an element on the page.
- [Toggletip/Feature Flag](components/toggletip-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a toggletip, so an ancestor doesn't clip it.
- [Tooltip](components/tooltip.md): Tooltips display additional information upon hover or focus.
- [Tooltip/Feature Flag](components/tooltip-feature-flag.md): With the `enable-v12-dynamic-floating-styles` flag, Floating UI positions a tooltip, so an ancestor doesn't clip it.
- [TreeView](components/tree-view.md): TreeView is used to render a hierarchical list of nested items that can be expanded or collapsed.
- [UI Shell/Header](components/header.md): The UI Shell's `Header` is the application's top bar, built from Carbon React's parts, each imported from `carbon-components-ember/components`: `SkipToContent`, a `HeaderMenuButton` that opens the `SideNav` below `lg`, the `HeaderName`, `HeaderNavigation` with `HeaderMenuItem`s and `HeaderMenu`s, a `HeaderGlobalBar` of `HeaderGlobalAction`s, and a `HeaderPanel` they open.
- [UI Shell/SideNav](components/side-nav.md): The UI Shell's `SideNav` is the application's side navigation, in the `Header` or beside it, built from Carbon React's parts, each imported from `carbon-components-ember/components`.
- [UnorderedList](components/unordered-list.md): Unordered lists are groupings of related content that have no priority.

## Elements

- [FlexGrid](components/flex-grid.md): The Flexbox flavour of the 2x Grid: a grid renders one or more `Row`s, and each `Row` renders one or more `Column`s.
- [Grid](components/grid.md): The 2x Grid is a flexible, 16-column grid system that can be used to build custom layouts.
- [Grid/Column](components/column.md): A column of the 2x Grid.
- [Grid/ColumnHang](components/column-hang.md): Renders content that hangs into the gutter of the `Column` it’s in, so text stays aligned across grids that use different gutter modes.
- [Grid/GridSettings](components/grid-settings.md): `GridSettings` renders no markup of its own.
- [Grid/Row](components/row.md): A row of the flexbox grid: render it (the `Row` yielded by `FlexGrid`) inside a `FlexGrid`, and the columns inside it.
- [IBM Plex](components/ibm-plex.md): IBM Plex, Carbon's typeface, in each family Carbon's stylesheet loads.
- [Icons](components/icon.md): Every icon in `@carbon/icons` is a component exported from `carbon-components-ember/icons` (`<Bee />`), as `@carbon/icons-react` exports them.

## Getting Started

- [Feature Flags](components/feature-flags.md): Carbon's feature flags turn on behaviour that's off by default, such as what becomes the default in Carbon v12.

## Helpers

- [HideAtBreakpoint](components/hide-at-breakpoint.md): Carbon's `hide-at-*` Sass mixins hide an element at one breakpoint: `hide-at-md` hides it from the md breakpoint until lg, and `hide-at-max` from max up.

## Hooks

- [useContextMenu](components/context-menu.md): `ContextMenu` opens a `Menu` where the user right-clicks, instead of the browser's, as Carbon React's `useContextMenu` hook does.

## IBM Products

- [Patterns/Prebuilt patterns/Empty states/EmptyState](components/empty-state.md): Tells people why a page or panel has nothing to show and what they can do about it, as Carbon for IBM Products' `EmptyState`.
- [Patterns/Prebuilt patterns/Empty states/ErrorEmptyState](components/error-empty-state.md): An `EmptyState` with Carbon for IBM Products' illustration for when something went wrong.
- [Patterns/Prebuilt patterns/Empty states/NoDataEmptyState](components/no-data-empty-state.md): An `EmptyState` with Carbon for IBM Products' illustration for when there's nothing to show yet.
- [Patterns/Prebuilt patterns/Empty states/NoTagsEmptyState](components/no-tags-empty-state.md): An `EmptyState` with Carbon for IBM Products' illustration for when nothing has tags yet.
- [Patterns/Prebuilt patterns/Empty states/NotFoundEmptyState](components/not-found-empty-state.md): An `EmptyState` with Carbon for IBM Products' illustration for when a search or filter found nothing.
- [Patterns/Prebuilt patterns/Empty states/NotificationsEmptyState](components/notifications-empty-state.md): An `EmptyState` with Carbon for IBM Products' illustration for when there are no notifications.
- [Patterns/Prebuilt patterns/Empty states/UnauthorizedEmptyState](components/unauthorized-empty-state.md): An `EmptyState` with Carbon for IBM Products' illustration for when someone isn't allowed to see the content.

## Layout

- [Stack](components/stack.md): The Stack component is a useful layout utility in a component-based model.

## Preview

- [preview__Card](components/card.md): A card holds content and actions about one subject.
- [preview__ChatButton](components/chat-button.md): Chat buttons start or steer a conversation with an AI assistant.
- [preview__DatePicker](components/preview-date-picker.md): PreviewDatePicker is Carbon React's `preview__DatePicker`: a text input paired with a calendar, for picking a date or a range of dates.
- [preview__Dialog](components/dialog.md): The `Dialog` is a primitive that wraps the native `<dialog>` and yields a composable API of related parts that match the spec for modals and non-modal dialogs: `Dialog` yields `Header`, `Controls`, `CloseButton`, `Title`, `Subtitle`, `Body` and `Footer` (`as |D|`, then `<D.Title>`), each already connected to it.
- [preview__Layout](components/layout.md): The `Layout` component provides a way to set layout contexts for specific parts of an application.
- [preview__Layout/LayoutConstraint](components/layout-constraint.md): Applies layout constraints to its children that might differ from their own preference or from the surrounding `Layout` context.
- [preview_Text](components/text.md): `Text` renders content wrapped in an element with the appropriate `dir` attribute set (`auto` by default), so that bidirectional text (mixing left-to-right and right-to-left scripts) is displayed and aligned correctly.
- [preview_Text/TextDirection](components/text-direction.md): Tells the `Text`s inside the direction around them, so one with the same `@dir` has no `dir` of its own, or decides the direction of each with `@getTextDirection`.
- [StatusIndicators/preview__IconIndicator](components/icon-indicator.md): Icon indicators pair a status icon with a label to communicate the state of an item.
- [StatusIndicators/preview__ShapeIndicator](components/shape-indicator.md): Shape indicators can take the form of failed, critical, high, medium, low, cautious, undefined, stable, informative, incomplete, and draft.

## Utilities

- [Resizer](components/resizer.md): A draggable (and keyboard-operable) handle placed between two sibling elements.
- [TruncatedText](components/truncated-text.md): Text cut off after a number of lines, as Carbon React's `TruncatedText`, which it exports from v12.
