import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled, waitUntil, click, blur } from '@ember/test-helpers';
import { concat } from '@ember/helper';
import { waitForAnimationFrame } from '../helpers';
import Button from '#src/components/button.gts';
import IconButton from '#src/components/icon-button.gts';
import ChatButton from '#src/components/chat-button.gts';
import ChatButtonSkeleton from '#src/components/chat-button-skeleton.gts';
import PaginationNav from '#src/components/pagination-nav.gts';
import Add from '#src/components/icons/add.ts';
import Tag from '#src/components/tag.gts';
import DismissibleTag from '#src/components/dismissible-tag.gts';
import OperationalTag from '#src/components/operational-tag.gts';
import SelectableTag from '#src/components/selectable-tag.gts';
import DefinitionTooltip from '#src/components/definition-tooltip.gts';
import InlineLoading from '#src/components/inline-loading.gts';
import CodeSnippet from '#src/components/code-snippet.gts';
import Copy from '#src/components/copy.gts';
import CopyButton from '#src/components/copy-button.gts';
import Loading from '#src/components/loading.gts';
import Link from '#src/components/link.gts';
import UnorderedList from '#src/components/unordered-list.gts';
import OrderedList from '#src/components/ordered-list.gts';
import ListItem from '#src/components/list-item.gts';
import Grid from '#src/components/grid.gts';
import FlexGrid from '#src/components/grid/flex-grid.gts';
import Row from '#src/components/grid/row.gts';
import Column from '#src/components/grid/column.gts';
import ColumnHang from '#src/components/grid/column-hang.gts';
import ToastNotification from '#src/components/notification/toast-notification.gts';
import InlineNotification from '#src/components/notification/inline-notification.gts';
import ActionableNotification from '#src/components/notification/actionable-notification.gts';
import Callout from '#src/components/notification/callout.gts';
import NotificationButton from '#src/components/notification/notification-button.gts';
import NotificationActionButton from '#src/components/notification/notification-action-button.gts';
import Tile from '#src/components/tile.gts';
import ClickableTile from '#src/components/tile/clickable-tile.gts';
import ExpandableTile from '#src/components/tile/expandable-tile.gts';
import SelectableTile from '#src/components/tile/selectable-tile.gts';
import TileAboveTheFoldContent from '#src/components/tile/tile-above-the-fold-content.gts';
import TileBelowTheFoldContent from '#src/components/tile/tile-below-the-fold-content.gts';
import RadioTile from '#src/components/radio-tile.gts';
import TileGroup from '#src/components/tile/tile-group.gts';
import SkeletonIcon from '#src/components/skeleton-icon.gts';
import SkeletonPlaceholder from '#src/components/skeleton-placeholder.gts';
import SkeletonText from '#src/components/skeleton-text.gts';
import TextAreaSkeleton from '#src/components/text-area-skeleton.gts';
import SliderSkeleton from '#src/components/slider-skeleton.gts';
import FileUploaderSkeleton from '#src/components/file-uploader/file-uploader-skeleton.gts';
import CheckboxGroup from '#src/components/checkbox-group.gts';
import Checkbox from '#src/components/checkbox.gts';
import InlineCheckbox from '#src/components/inline-checkbox.gts';
import RadioButton from '#src/components/radio-button.gts';
import RadioButtonGroup from '#src/components/radio-button/radio-button-group.gts';
import Toggle from '#src/components/toggle.gts';
import TextInput from '#src/components/text-input.gts';
import Breadcrumb from '#src/components/breadcrumb.gts';
import Select from '#src/components/select.gts';
import Pagination from '#src/components/pagination.gts';
import Modal from '#src/components/modal.gts';
import ComposedModal from '#src/components/composed-modal.gts';
import Dialog from '#src/components/dialog.gts';
import Tearsheet from '#src/components/tearsheet.gts';
import Popover from '#src/components/popover.gts';
import Tooltip from '#src/components/tooltip.gts';
import Toggletip from '#src/components/toggletip.gts';
import ToggletipActions from '#src/components/toggletip/toggletip-actions.gts';
import ToggletipLabel from '#src/components/toggletip/toggletip-label.gts';
import AILabel from '#src/components/ai-label.gts';
import Menu from '#src/components/menu.gts';
import MenuItemDivider from '#src/components/menu/menu-item-divider.gts';
import MenuItemGroup from '#src/components/menu/menu-item-group.gts';
import SelectItem from '#src/components/select-item.gts';
import TimePicker from '#src/components/time-picker.gts';
import Dropdown from '#src/components/dropdown.gts';
import ComboBox from '#src/components/combo-box.gts';
import MultiSelect from '#src/components/multi-select.gts';
import FilterableMultiSelect from '#src/components/filterable-multi-select.gts';
import DatePicker from '#src/components/date-picker.gts';
import DatePickerInput from '#src/components/date-picker-input.gts';
import FileUploaderItem from '#src/components/file-uploader/file-uploader-item.gts';
import OverflowMenu from '#src/components/overflow-menu.gts';
import TextArea from '#src/components/text-area.gts';
import PasswordInput from '#src/components/password-input.gts';
import NumberInput from '#src/components/number-input.gts';
import FluidTextInput from '#src/components/fluid-text-input.gts';
import Search from '#src/components/search.gts';
import FluidDatePicker from '#src/components/fluid-date-picker.gts';
import FluidDatePickerInput from '#src/components/fluid-date-picker-input.gts';
import FluidDatePickerSkeleton from '#src/components/fluid-date-picker-skeleton.gts';
import PreviewDatePicker from '#src/components/preview-date-picker.gts';
import PreviewDatePickerSkeleton from '#src/components/preview-date-picker-skeleton.gts';
import FluidSearch from '#src/components/fluid-search.gts';
import FluidSearchSkeleton from '#src/components/fluid-search-skeleton.gts';
import FluidSelect from '#src/components/fluid-select.gts';
import FluidSelectSkeleton from '#src/components/fluid-select-skeleton.gts';
import FluidTextArea from '#src/components/fluid-text-area.gts';
import FluidTextAreaSkeleton from '#src/components/fluid-text-area-skeleton.gts';
import FluidNumberInput from '#src/components/fluid-number-input.gts';
import FluidNumberInputSkeleton from '#src/components/fluid-number-input-skeleton.gts';
import FluidPasswordInput from '#src/components/fluid-password-input.gts';
import FluidTimePicker from '#src/components/fluid-time-picker.gts';
import FluidTimePickerSkeleton from '#src/components/fluid-time-picker-skeleton.gts';
import FluidForm from '#src/components/fluid-form.gts';
import FluidDropdown from '#src/components/fluid-dropdown.gts';
import FluidDropdownSkeleton from '#src/components/fluid-dropdown-skeleton.gts';
import FluidComboBox from '#src/components/fluid-combo-box.gts';
import FluidComboBoxSkeleton from '#src/components/fluid-combo-box-skeleton.gts';
import FluidMultiSelect from '#src/components/fluid-multi-select.gts';
import FluidMultiSelectSkeleton from '#src/components/fluid-multi-select-skeleton.gts';
import FileUploaderButton from '#src/components/file-uploader/file-uploader-button.gts';
import FileUploaderDropContainer from '#src/components/file-uploader/file-uploader-drop-container.gts';
import FileUploader from '#src/components/file-uploader.gts';
import FormGroup from '#src/components/form-group.gts';
import Form from '#src/components/form.gts';
import FormItem from '#src/components/form-item.gts';
import FormLabel from '#src/components/form-label.gts';
import Stack from '#src/components/stack.gts';
import ButtonSet from '#src/components/button-set.gts';
import MenuButton from '#src/components/menu-button.gts';
import ComboButton from '#src/components/combo-button.gts';
import Layer from '#src/components/layer.gts';
import Theme from '#src/components/theme.gts';
import Text from '#src/components/text.gts';
import Layout, { LayoutConstraint } from '#src/components/layout.gts';
import LayoutDirection from '#src/components/layout-direction.gts';
import ProgressBar from '#src/components/progress-bar.gts';
import ProgressIndicator from '#src/components/progress-indicator.gts';
import IconIndicator from '#src/components/icon-indicator.gts';
import ShapeIndicator from '#src/components/shape-indicator.gts';
import Slider from '#src/components/slider.gts';
import Accordion from '#src/components/accordion.gts';
import StructuredListBody from '#src/components/structured-list/structured-list-body.gts';
import StructuredListCell from '#src/components/structured-list/structured-list-cell.gts';
import StructuredListHead from '#src/components/structured-list/structured-list-head.gts';
import StructuredListWrapper from '#src/components/structured-list/structured-list-wrapper.gts';
import Table from '#src/components/table/table.gts';
import DataTable from '#src/components/data-table.gts';
import TableBody from '#src/components/table/table-body.gts';
import TableActionList from '#src/components/table/table-action-list.gts';
import TableBatchAction from '#src/components/table/table-batch-action.gts';
import TableBatchActions from '#src/components/table/table-batch-actions.gts';
import TableCell from '#src/components/table/table-cell.gts';
import TableContainer from '#src/components/table/table-container.gts';
import TableExpandHeader from '#src/components/table/table-expand-header.gts';
import TableExpandRow from '#src/components/table/table-expand-row.gts';
import TableExpandedRow from '#src/components/table/table-expanded-row.gts';
import TableHead from '#src/components/table/table-head.gts';
import TableHeader from '#src/components/table/table-header.gts';
import TableRow from '#src/components/table/table-row.gts';
import TableToolbar from '#src/components/table/table-toolbar.gts';
import TableToolbarMenu from '#src/components/table/table-toolbar-menu.gts';
import TableSelectAll from '#src/components/table/table-select-all.gts';
import TableSelectRow from '#src/components/table/table-select-row.gts';
import Tabs from '#src/components/tabs.gts';
import TabsVertical from '#src/components/tabs-vertical.gts';
import Activity from '#src/components/icons/activity.ts';
import Chat from '#src/components/icons/chat.ts';
import Notification from '#src/components/icons/notification.ts';
import TabContent from '#src/components/tab-content.gts';
import {
  liftTooltipAttributes,
  normalizeElement,
} from '../../../dom-parity/lib/normalize-dom.mjs';
import {
  diffNormalized,
  applyKnownDifferences,
  differencesFor,
  lookExceptions,
  withDocumentedStyles,
} from '../../../dom-parity/lib/diff-normalized.mjs';
import { failOnStaleDifferences } from '../helpers';
import { lookDifferences } from '../helpers/look-parity.ts';
import knownDifferences from '../../../dom-parity/known-differences.json';
import acceptedDifferences from '../../../dom-parity/accepted-differences.json';
import buttonFixture from '../../../dom-parity/fixtures/Button.json';
import iconButtonFixture from '../../../dom-parity/fixtures/IconButton.json';
import chatButtonFixture from '../../../dom-parity/fixtures/ChatButton.json';
import chatButtonSkeletonFixture from '../../../dom-parity/fixtures/ChatButtonSkeleton.json';
import paginationNavFixture from '../../../dom-parity/fixtures/PaginationNav.json';
import tagFixture from '../../../dom-parity/fixtures/Tag.json';
import dismissibleTagFixture from '../../../dom-parity/fixtures/DismissibleTag.json';
import operationalTagFixture from '../../../dom-parity/fixtures/OperationalTag.json';
import selectableTagFixture from '../../../dom-parity/fixtures/SelectableTag.json';
import definitionTooltipFixture from '../../../dom-parity/fixtures/DefinitionTooltip.json';
import loadingFixture from '../../../dom-parity/fixtures/Loading.json';
import inlineLoadingFixture from '../../../dom-parity/fixtures/InlineLoading.json';
import codeSnippetFixture from '../../../dom-parity/fixtures/CodeSnippet.json';
import copyFixture from '../../../dom-parity/fixtures/Copy.json';
import copyButtonFixture from '../../../dom-parity/fixtures/CopyButton.json';
import linkFixture from '../../../dom-parity/fixtures/Link.json';
import unorderedListFixture from '../../../dom-parity/fixtures/UnorderedList.json';
import orderedListFixture from '../../../dom-parity/fixtures/OrderedList.json';
import listItemFixture from '../../../dom-parity/fixtures/ListItem.json';
import gridFixture from '../../../dom-parity/fixtures/Grid.json';
import flexGridFixture from '../../../dom-parity/fixtures/FlexGrid.json';
import gridRowFixture from '../../../dom-parity/fixtures/Row.json';
import gridColumnFixture from '../../../dom-parity/fixtures/Column.json';
import gridColumnHangFixture from '../../../dom-parity/fixtures/ColumnHang.json';
import toastNotificationFixture from '../../../dom-parity/fixtures/ToastNotification.json';
import inlineNotificationFixture from '../../../dom-parity/fixtures/InlineNotification.json';
import actionableNotificationFixture from '../../../dom-parity/fixtures/ActionableNotification.json';
import calloutFixture from '../../../dom-parity/fixtures/Callout.json';
import notificationButtonFixture from '../../../dom-parity/fixtures/NotificationButton.json';
import notificationActionButtonFixture from '../../../dom-parity/fixtures/NotificationActionButton.json';
import tileFixture from '../../../dom-parity/fixtures/Tile.json';
import tileAboveTheFoldContentFixture from '../../../dom-parity/fixtures/TileAboveTheFoldContent.json';
import tileBelowTheFoldContentFixture from '../../../dom-parity/fixtures/TileBelowTheFoldContent.json';
import clickableTileFixture from '../../../dom-parity/fixtures/ClickableTile.json';
import radioTileFixture from '../../../dom-parity/fixtures/RadioTile.json';
import tileGroupFixture from '../../../dom-parity/fixtures/TileGroup.json';
import selectableTileFixture from '../../../dom-parity/fixtures/SelectableTile.json';
import expandableTileFixture from '../../../dom-parity/fixtures/ExpandableTile.json';
import skeletonIconFixture from '../../../dom-parity/fixtures/SkeletonIcon.json';
import skeletonPlaceholderFixture from '../../../dom-parity/fixtures/SkeletonPlaceholder.json';
import skeletonTextFixture from '../../../dom-parity/fixtures/SkeletonText.json';
import textAreaSkeletonFixture from '../../../dom-parity/fixtures/TextAreaSkeleton.json';
import sliderSkeletonFixture from '../../../dom-parity/fixtures/SliderSkeleton.json';
import fileUploaderSkeletonFixture from '../../../dom-parity/fixtures/FileUploaderSkeleton.json';
import checkboxFixture from '../../../dom-parity/fixtures/Checkbox.json';
import checkboxGroupFixture from '../../../dom-parity/fixtures/CheckboxGroup.json';
import inlineCheckboxFixture from '../../../dom-parity/fixtures/InlineCheckbox.json';
import radioButtonFixture from '../../../dom-parity/fixtures/RadioButton.json';
import radioButtonGroupFixture from '../../../dom-parity/fixtures/RadioButtonGroup.json';
import toggleFixture from '../../../dom-parity/fixtures/Toggle.json';
import textInputFixture from '../../../dom-parity/fixtures/TextInput.json';
import breadcrumbFixture from '../../../dom-parity/fixtures/Breadcrumb.json';
import selectFixture from '../../../dom-parity/fixtures/Select.json';
import paginationFixture from '../../../dom-parity/fixtures/Pagination.json';
import modalFixture from '../../../dom-parity/fixtures/Modal.json';
import composedModalFixture from '../../../dom-parity/fixtures/ComposedModal.json';
import dialogFixture from '../../../dom-parity/fixtures/Dialog.json';
import tearsheetFixture from '../../../dom-parity/fixtures/Tearsheet.json';
import popoverFixture from '../../../dom-parity/fixtures/Popover.json';
import tooltipFixture from '../../../dom-parity/fixtures/Tooltip.json';
import toggletipFixture from '../../../dom-parity/fixtures/Toggletip.json';
import toggletipLabelFixture from '../../../dom-parity/fixtures/ToggletipLabel.json';
import aiLabelFixture from '../../../dom-parity/fixtures/AILabel.json';
import menuFixture from '../../../dom-parity/fixtures/Menu.json';
import timePickerFixture from '../../../dom-parity/fixtures/TimePicker.json';
import dropdownFixture from '../../../dom-parity/fixtures/Dropdown.json';
import comboBoxFixture from '../../../dom-parity/fixtures/ComboBox.json';
import multiSelectFixture from '../../../dom-parity/fixtures/MultiSelect.json';
import filterableMultiSelectFixture from '../../../dom-parity/fixtures/FilterableMultiSelect.json';
import datePickerFixture from '../../../dom-parity/fixtures/DatePicker.json';
import datePickerInputFixture from '../../../dom-parity/fixtures/DatePickerInput.json';
import fileUploaderItemFixture from '../../../dom-parity/fixtures/FileUploaderItem.json';
import overflowMenuFixture from '../../../dom-parity/fixtures/OverflowMenu.json';
import textAreaFixture from '../../../dom-parity/fixtures/TextArea.json';
import passwordInputFixture from '../../../dom-parity/fixtures/PasswordInput.json';
import numberInputFixture from '../../../dom-parity/fixtures/NumberInput.json';
import fluidTextInputFixture from '../../../dom-parity/fixtures/FluidTextInput.json';
import searchFixture from '../../../dom-parity/fixtures/Search.json';
import fluidDatePickerFixture from '../../../dom-parity/fixtures/FluidDatePicker.json';
import fluidDatePickerInputFixture from '../../../dom-parity/fixtures/FluidDatePickerInput.json';
import fluidDatePickerSkeletonFixture from '../../../dom-parity/fixtures/FluidDatePickerSkeleton.json';
import previewDatePickerFixture from '../../../dom-parity/fixtures/PreviewDatePicker.json';
import previewDatePickerSkeletonFixture from '../../../dom-parity/fixtures/PreviewDatePickerSkeleton.json';
import fluidSearchFixture from '../../../dom-parity/fixtures/FluidSearch.json';
import fluidSearchSkeletonFixture from '../../../dom-parity/fixtures/FluidSearchSkeleton.json';
import fluidSelectFixture from '../../../dom-parity/fixtures/FluidSelect.json';
import fluidSelectSkeletonFixture from '../../../dom-parity/fixtures/FluidSelectSkeleton.json';
import fluidTextAreaFixture from '../../../dom-parity/fixtures/FluidTextArea.json';
import fluidTextAreaSkeletonFixture from '../../../dom-parity/fixtures/FluidTextAreaSkeleton.json';
import fluidNumberInputFixture from '../../../dom-parity/fixtures/FluidNumberInput.json';
import fluidNumberInputSkeletonFixture from '../../../dom-parity/fixtures/FluidNumberInputSkeleton.json';
import fluidPasswordInputFixture from '../../../dom-parity/fixtures/FluidPasswordInput.json';
import fluidTimePickerFixture from '../../../dom-parity/fixtures/FluidTimePicker.json';
import fluidTimePickerSkeletonFixture from '../../../dom-parity/fixtures/FluidTimePickerSkeleton.json';
import fluidFormFixture from '../../../dom-parity/fixtures/FluidForm.json';
import fluidDropdownFixture from '../../../dom-parity/fixtures/FluidDropdown.json';
import fluidDropdownSkeletonFixture from '../../../dom-parity/fixtures/FluidDropdownSkeleton.json';
import fluidComboBoxFixture from '../../../dom-parity/fixtures/FluidComboBox.json';
import fluidComboBoxSkeletonFixture from '../../../dom-parity/fixtures/FluidComboBoxSkeleton.json';
import fluidMultiSelectFixture from '../../../dom-parity/fixtures/FluidMultiSelect.json';
import fluidMultiSelectSkeletonFixture from '../../../dom-parity/fixtures/FluidMultiSelectSkeleton.json';
import fileUploaderButtonFixture from '../../../dom-parity/fixtures/FileUploaderButton.json';
import fileUploaderDropContainerFixture from '../../../dom-parity/fixtures/FileUploaderDropContainer.json';
import fileUploaderFixture from '../../../dom-parity/fixtures/FileUploader.json';
import formGroupFixture from '../../../dom-parity/fixtures/FormGroup.json';
import formFixture from '../../../dom-parity/fixtures/Form.json';
import formItemFixture from '../../../dom-parity/fixtures/FormItem.json';
import formLabelFixture from '../../../dom-parity/fixtures/FormLabel.json';
import stackFixture from '../../../dom-parity/fixtures/Stack.json';
import buttonSetFixture from '../../../dom-parity/fixtures/ButtonSet.json';
import menuButtonFixture from '../../../dom-parity/fixtures/MenuButton.json';
import comboButtonFixture from '../../../dom-parity/fixtures/ComboButton.json';
import layerFixture from '../../../dom-parity/fixtures/Layer.json';
import themeFixture from '../../../dom-parity/fixtures/Theme.json';
import textFixture from '../../../dom-parity/fixtures/Text.json';
import layoutFixture from '../../../dom-parity/fixtures/Layout.json';
import layoutConstraintFixture from '../../../dom-parity/fixtures/LayoutConstraint.json';
import layoutDirectionFixture from '../../../dom-parity/fixtures/LayoutDirection.json';
import progressBarFixture from '../../../dom-parity/fixtures/ProgressBar.json';
import progressIndicatorFixture from '../../../dom-parity/fixtures/ProgressIndicator.json';
import iconIndicatorFixture from '../../../dom-parity/fixtures/IconIndicator.json';
import shapeIndicatorFixture from '../../../dom-parity/fixtures/ShapeIndicator.json';
import sliderFixture from '../../../dom-parity/fixtures/Slider.json';
import accordionFixture from '../../../dom-parity/fixtures/Accordion.json';
import structuredListFixture from '../../../dom-parity/fixtures/StructuredList.json';
import tableActionListFixture from '../../../dom-parity/fixtures/TableActionList.json';
import dataTableFixture from '../../../dom-parity/fixtures/DataTable.json';
import tableBatchActionFixture from '../../../dom-parity/fixtures/TableBatchAction.json';
import tableBatchActionsFixture from '../../../dom-parity/fixtures/TableBatchActions.json';
import tableFixture from '../../../dom-parity/fixtures/Table.json';
import tableCellFixture from '../../../dom-parity/fixtures/TableCell.json';
import tableContainerFixture from '../../../dom-parity/fixtures/TableContainer.json';
import tableDecoratorRowFixture from '../../../dom-parity/fixtures/TableDecoratorRow.json';
import tableExpandHeaderFixture from '../../../dom-parity/fixtures/TableExpandHeader.json';
import tableExpandRowFixture from '../../../dom-parity/fixtures/TableExpandRow.json';
import tableExpandedRowFixture from '../../../dom-parity/fixtures/TableExpandedRow.json';
import tableHeaderFixture from '../../../dom-parity/fixtures/TableHeader.json';
import tableRowFixture from '../../../dom-parity/fixtures/TableRow.json';
import tableToolbarActionFixture from '../../../dom-parity/fixtures/TableToolbarAction.json';
import tableToolbarContentFixture from '../../../dom-parity/fixtures/TableToolbarContent.json';
import tableToolbarFixture from '../../../dom-parity/fixtures/TableToolbar.json';
import tableToolbarMenuFixture from '../../../dom-parity/fixtures/TableToolbarMenu.json';
import tableToolbarSearchFixture from '../../../dom-parity/fixtures/TableToolbarSearch.json';
import tableSelectAllFixture from '../../../dom-parity/fixtures/TableSelectAll.json';
import tableSelectRowFixture from '../../../dom-parity/fixtures/TableSelectRow.json';
import tabsFixture from '../../../dom-parity/fixtures/Tabs.json';
import iconTabFixture from '../../../dom-parity/fixtures/IconTab.json';
import tabsVerticalFixture from '../../../dom-parity/fixtures/TabsVertical.json';
import tabContentFixture from '../../../dom-parity/fixtures/TabContent.json';
import EmptyState from '#src/components/ibm-products/empty-state.gts';
import FullPageError from '#src/components/full-page-error.gts';
import PageHeader from '#src/components/page-header.gts';
import TruncatedText from '#src/components/truncated-text.gts';
import truncatedTextFixture from '../../../dom-parity/fixtures/TruncatedText.json';
import BreadcrumbItem from '#src/components/breadcrumb/breadcrumb-item.gts';
import pageHeaderFixture from '../../../dom-parity/fixtures/PageHeader.json';
import ErrorEmptyState from '#src/components/ibm-products/error-empty-state.gts';
import NoDataEmptyState from '#src/components/ibm-products/no-data-empty-state.gts';
import NoTagsEmptyState from '#src/components/ibm-products/no-tags-empty-state.gts';
import NotFoundEmptyState from '#src/components/ibm-products/not-found-empty-state.gts';
import NotificationsEmptyState from '#src/components/ibm-products/notifications-empty-state.gts';
import UnauthorizedEmptyState from '#src/components/ibm-products/unauthorized-empty-state.gts';
import emptyStateFixture from '../../../dom-parity/fixtures/EmptyState.json';
import fullPageErrorFixture from '../../../dom-parity/fixtures/FullPageError.json';
import errorEmptyStateFixture from '../../../dom-parity/fixtures/ErrorEmptyState.json';
import noDataEmptyStateFixture from '../../../dom-parity/fixtures/NoDataEmptyState.json';
import noTagsEmptyStateFixture from '../../../dom-parity/fixtures/NoTagsEmptyState.json';
import notFoundEmptyStateFixture from '../../../dom-parity/fixtures/NotFoundEmptyState.json';
import notificationsEmptyStateFixture from '../../../dom-parity/fixtures/NotificationsEmptyState.json';
import unauthorizedEmptyStateFixture from '../../../dom-parity/fixtures/UnauthorizedEmptyState.json';

import Header from '#src/components/ui-shell/header.gts';
import headerFixture from '../../../dom-parity/fixtures/Header.json';
import HeaderGlobalAction from '#src/components/ui-shell/header-global-action.gts';
import headerGlobalActionFixture from '../../../dom-parity/fixtures/HeaderGlobalAction.json';
import HeaderGlobalBar from '#src/components/ui-shell/header-global-bar.gts';
import headerGlobalBarFixture from '../../../dom-parity/fixtures/HeaderGlobalBar.json';
import HeaderMenu from '#src/components/ui-shell/header-menu.gts';
import headerMenuFixture from '../../../dom-parity/fixtures/HeaderMenu.json';
import HeaderMenuButton from '#src/components/ui-shell/header-menu-button.gts';
import headerMenuButtonFixture from '../../../dom-parity/fixtures/HeaderMenuButton.json';
import HeaderMenuItem from '#src/components/ui-shell/header-menu-item.gts';
import headerMenuItemFixture from '../../../dom-parity/fixtures/HeaderMenuItem.json';
import HeaderName from '#src/components/ui-shell/header-name.gts';
import headerNameFixture from '../../../dom-parity/fixtures/HeaderName.json';
import HeaderNavigation from '#src/components/ui-shell/header-navigation.gts';
import headerNavigationFixture from '../../../dom-parity/fixtures/HeaderNavigation.json';
import HeaderPanel from '#src/components/ui-shell/header-panel.gts';
import headerPanelFixture from '../../../dom-parity/fixtures/HeaderPanel.json';
import HeaderSideNavItems from '#src/components/ui-shell/header-side-nav-items.gts';
import headerSideNavItemsFixture from '../../../dom-parity/fixtures/HeaderSideNavItems.json';
import SkipToContent from '#src/components/ui-shell/skip-to-content.gts';
import skipToContentFixture from '../../../dom-parity/fixtures/SkipToContent.json';
import Content from '#src/components/ui-shell/content.gts';
import contentFixture from '../../../dom-parity/fixtures/Content.json';
import Switcher from '#src/components/ui-shell/switcher.gts';
import switcherFixture from '../../../dom-parity/fixtures/Switcher.json';
import SwitcherItem from '#src/components/ui-shell/switcher-item.gts';
import switcherItemFixture from '../../../dom-parity/fixtures/SwitcherItem.json';
import SwitcherDivider from '#src/components/ui-shell/switcher-divider.gts';
import switcherDividerFixture from '../../../dom-parity/fixtures/SwitcherDivider.json';
import SideNav from '#src/components/ui-shell/side-nav.gts';
import sideNavFixture from '../../../dom-parity/fixtures/SideNav.json';
import SideNavItems from '#src/components/ui-shell/side-nav-items.gts';
import sideNavItemsFixture from '../../../dom-parity/fixtures/SideNavItems.json';
import SideNavLink from '#src/components/ui-shell/side-nav-link.gts';
import sideNavLinkFixture from '../../../dom-parity/fixtures/SideNavLink.json';
import SideNavMenu from '#src/components/ui-shell/side-nav-menu.gts';
import sideNavMenuFixture from '../../../dom-parity/fixtures/SideNavMenu.json';
import SideNavMenuItem from '#src/components/ui-shell/side-nav-menu-item.gts';
import sideNavMenuItemFixture from '../../../dom-parity/fixtures/SideNavMenuItem.json';
import SideNavDetails from '#src/components/ui-shell/side-nav-details.gts';
import sideNavDetailsFixture from '../../../dom-parity/fixtures/SideNavDetails.json';
import SideNavDivider from '#src/components/ui-shell/side-nav-divider.gts';
import sideNavDividerFixture from '../../../dom-parity/fixtures/SideNavDivider.json';
import SideNavFooter from '#src/components/ui-shell/side-nav-footer.gts';
import sideNavFooterFixture from '../../../dom-parity/fixtures/SideNavFooter.json';
import SideNavHeader from '#src/components/ui-shell/side-nav-header.gts';
import sideNavHeaderFixture from '../../../dom-parity/fixtures/SideNavHeader.json';
import SideNavIcon from '#src/components/ui-shell/side-nav-icon.gts';
import sideNavIconFixture from '../../../dom-parity/fixtures/SideNavIcon.json';
import SideNavItem from '#src/components/ui-shell/side-nav-item.gts';
import sideNavItemFixture from '../../../dom-parity/fixtures/SideNavItem.json';
import SideNavLinkText from '#src/components/ui-shell/side-nav-link-text.gts';
import sideNavLinkTextFixture from '../../../dom-parity/fixtures/SideNavLinkText.json';
import SideNavSwitcher from '#src/components/ui-shell/side-nav-switcher.gts';
import sideNavSwitcherFixture from '../../../dom-parity/fixtures/SideNavSwitcher.json';
import AccordionSkeleton from '#src/components/accordion-skeleton.gts';
import accordionSkeletonFixture from '../../../dom-parity/fixtures/AccordionSkeleton.json';
import AISkeletonIcon from '#src/components/ai-skeleton-icon.gts';
import aiSkeletonIconFixture from '../../../dom-parity/fixtures/AISkeletonIcon.json';
import AISkeletonPlaceholder from '#src/components/ai-skeleton-placeholder.gts';
import aiSkeletonPlaceholderFixture from '../../../dom-parity/fixtures/AISkeletonPlaceholder.json';
import AISkeletonText from '#src/components/ai-skeleton-text.gts';
import aiSkeletonTextFixture from '../../../dom-parity/fixtures/AISkeletonText.json';
import BreadcrumbSkeleton from '#src/components/breadcrumb-skeleton.gts';
import breadcrumbSkeletonFixture from '../../../dom-parity/fixtures/BreadcrumbSkeleton.json';
import ButtonSkeleton from '#src/components/button-skeleton.gts';
import buttonSkeletonFixture from '../../../dom-parity/fixtures/ButtonSkeleton.json';
import CheckboxSkeleton from '#src/components/checkbox-skeleton.gts';
import checkboxSkeletonFixture from '../../../dom-parity/fixtures/CheckboxSkeleton.json';
import CodeSnippetSkeleton from '#src/components/code-snippet-skeleton.gts';
import codeSnippetSkeletonFixture from '../../../dom-parity/fixtures/CodeSnippetSkeleton.json';
import DataTableSkeleton from '#src/components/data-table-skeleton.gts';
import dataTableSkeletonFixture from '../../../dom-parity/fixtures/DataTableSkeleton.json';
import DatePickerSkeleton from '#src/components/date-picker-skeleton.gts';
import datePickerSkeletonFixture from '../../../dom-parity/fixtures/DatePickerSkeleton.json';
import DropdownSkeleton from '#src/components/dropdown-skeleton.gts';
import dropdownSkeletonFixture from '../../../dom-parity/fixtures/DropdownSkeleton.json';
import FluidTextInputSkeleton from '#src/components/fluid-text-input-skeleton.gts';
import fluidTextInputSkeletonFixture from '../../../dom-parity/fixtures/FluidTextInputSkeleton.json';
import NumberInputSkeleton from '#src/components/number-input-skeleton.gts';
import numberInputSkeletonFixture from '../../../dom-parity/fixtures/NumberInputSkeleton.json';
import PaginationSkeleton from '#src/components/pagination-skeleton.gts';
import paginationSkeletonFixture from '../../../dom-parity/fixtures/PaginationSkeleton.json';
import ProgressIndicatorSkeleton from '#src/components/progress-indicator-skeleton.gts';
import progressIndicatorSkeletonFixture from '../../../dom-parity/fixtures/ProgressIndicatorSkeleton.json';
import RadioButtonSkeleton from '#src/components/radio-button-skeleton.gts';
import radioButtonSkeletonFixture from '../../../dom-parity/fixtures/RadioButtonSkeleton.json';
import SearchSkeleton from '#src/components/search-skeleton.gts';
import searchSkeletonFixture from '../../../dom-parity/fixtures/SearchSkeleton.json';
import SelectSkeleton from '#src/components/select-skeleton.gts';
import selectSkeletonFixture from '../../../dom-parity/fixtures/SelectSkeleton.json';
import StructuredListSkeleton from '#src/components/structured-list-skeleton.gts';
import structuredListSkeletonFixture from '../../../dom-parity/fixtures/StructuredListSkeleton.json';
import TabsSkeleton from '#src/components/tabs-skeleton.gts';
import tabsSkeletonFixture from '../../../dom-parity/fixtures/TabsSkeleton.json';
import TagSkeleton from '#src/components/tag-skeleton.gts';
import tagSkeletonFixture from '../../../dom-parity/fixtures/TagSkeleton.json';
import TextInputSkeleton from '#src/components/text-input-skeleton.gts';
import textInputSkeletonFixture from '../../../dom-parity/fixtures/TextInputSkeleton.json';
import ToggleSkeleton from '#src/components/toggle-skeleton.gts';
import toggleSkeletonFixture from '../../../dom-parity/fixtures/ToggleSkeleton.json';
import AspectRatio from '#src/components/aspect-ratio.gts';
import aspectRatioFixture from '../../../dom-parity/fixtures/AspectRatio.json';

import type { TOC } from '@ember/component/template-only';
import type { RenderingTestContext } from '@ember/test-helpers/setup-rendering-context';
import type { CheckboxSignature } from '#src/components/checkbox.gts';
import type { ToggleSignature } from '#src/components/toggle.gts';
import type { PaginationSignature } from '#src/components/pagination.gts';
import type { SelectSignature } from '#src/components/select.gts';
import type { FluidSelectSignature } from '#src/components/fluid-select.gts';
import type { FluidTextAreaSignature } from '#src/components/fluid-text-area.gts';
import type { FluidNumberInputSignature } from '#src/components/fluid-number-input.gts';
import type { FluidPasswordInputSignature } from '#src/components/fluid-password-input.gts';
import type { FluidTimePickerSignature } from '#src/components/fluid-time-picker.gts';
import type { ModalSecondaryButton } from '#src/components/modal.gts';
import type { ModalSignature } from '#src/components/modal.gts';
import type { FeatureFlagName } from '#src/services/feature-flags.ts';
import type { PopoverSignature } from '#src/components/popover.gts';
import type { TooltipSignature } from '#src/components/tooltip.gts';
import type { ToggletipSignature } from '#src/components/toggletip.gts';
import type { ToggletipLabelSignature } from '#src/components/toggletip/toggletip-label.gts';
import type { AILabelSignature } from '#src/components/ai-label.gts';
import type { MenuSignature } from '#src/components/menu.gts';
import type { TimePickerSignature } from '#src/components/time-picker.gts';
import type { DropdownSignature } from '#src/components/dropdown.gts';
import type { DatePickerSignature } from '#src/components/date-picker.gts';
import type { DatePickerInputSignature } from '#src/components/date-picker-input.gts';
import type { FileUploaderItemSignature } from '#src/components/file-uploader/file-uploader-item.gts';
import type { OverflowMenuSignature } from '#src/components/overflow-menu.gts';
import type { TableBatchActionSignature } from '#src/components/table/table-batch-action.gts';
import type { TableBatchActionsSignature } from '#src/components/table/table-batch-actions.gts';
import type { TableToolbarMenuSignature } from '#src/components/table/table-toolbar-menu.gts';
import type { TableToolbarSearchSignature } from '#src/components/table/table-toolbar-search.gts';
import type { NormalizedNode } from '../../../dom-parity/lib/normalize-dom.mjs';
import type { CheckboxGroupSignature } from '#src/components/checkbox-group.gts';

// JSON imports widen string literals (`"type": "element"` reads as `string`),
// so the fixture's DOM is narrowed once, where it's compared.
type VariantFixture = { props: object; dom: object | null };
type ComponentFixture = {
  component: string;
  carbonReactVersion: string;
  variants: Record<string, VariantFixture>;
};

/**
 * Compares an Ember-rendered root element against one variant's fixture,
 * captured from a pinned @carbon/react release (see dom-parity/generate.mjs):
 * their DOM, and what each paints (path "look"). Differences documented in
 * dom-parity/known-differences.json (gaps still to close) and
 * accepted-differences.json (deliberate ones), optionally scoped to this exact
 * `variant`, are filtered out before asserting - a change here should either
 * fix the component or add a new, reasoned entry to one of those files, not
 * both.
 */
function assertDomParity(
  assert: Assert,
  fixture: ComponentFixture,
  variant: string,
  rootElement: Element | null,
  scope?: Element | null,
) {
  const variantFixture = fixture.variants[variant];

  if (!variantFixture) {
    assert.ok(
      false,
      `${fixture.component}: no fixture recorded for variant "${variant}"`,
    );

    return;
  }

  if (!rootElement) {
    assert.ok(false, `${fixture.component}/${variant}: nothing rendered`);

    return;
  }

  const emberTree = liftTooltipAttributes(
    normalizeElement(rootElement, scope ?? rootElement),
  );

  // The test page has whitespace of its own around what's portaled to it.
  if (
    emberTree?.type === 'element' &&
    rootElement.parentElement === document.body
  ) {
    delete emberTree.whitespaceAround;
  }

  const differences = diffNormalized(
    variantFixture.dom as NormalizedNode | null,
    emberTree,
  );
  const documented = differencesFor(
    fixture.component,
    knownDifferences,
    acceptedDifferences,
  );
  const react = withDocumentedStyles(
    variantFixture.dom as NormalizedNode | null,
    emberTree,
    documented,
    variant,
  );

  if (react?.type === 'element') {
    const looks = lookDifferences(rootElement, react);

    if (looks.length > 0) {
      const without = lookExceptions(documented, variant);
      const rest = without && lookDifferences(rootElement, react, without);

      differences.push({ path: 'look', kind: 'look', detail: looks });

      if (rest && rest.length > 0) {
        differences.push({
          path: `look without ${without}`,
          kind: 'look',
          detail: rest,
        });
      }
    }
  }

  const unexpected = applyKnownDifferences(differences, documented, variant);

  // As JSON: CI's TAP output prints objects as [object Object].
  assert.strictEqual(
    JSON.stringify(unexpected, null, 2),
    '[]',
    `${fixture.component}/${variant} should render the same tag/classes/attributes/style as ` +
      `@carbon/react@${fixture.carbonReactVersion}, and look the same, modulo the differences ` +
      `documented in dom-parity/known-differences.json and accepted-differences.json`,
  );
}

/**
 * A variant added to dom-parity/lib/components.mjs (and regenerated into a
 * fixture) with no matching entry here would otherwise go silently
 * untested - this is a static list, not populated at test-run time, so it
 * stays correct even when the suite is filtered down to a single test.
 */
function assertFullCoverage(
  assert: Assert,
  fixture: ComponentFixture,
  coveredVariants: string[],
) {
  assert.deepEqual(
    Object.keys(fixture.variants).sort(),
    [...coveredVariants].sort(),
    `every variant in dom-parity/fixtures/${fixture.component}.json should have a matching render case in this file`,
  );
}

/**
 * A browser focuses an open Dialog's close button, which opens its tooltip,
 * where jsdom's `show()` and `showModal()`, stubbed in dom-parity/generate.mjs,
 * focus nothing. Not for Modal: React's focuses its target itself, in jsdom too.
 */
async function blurFocusedElement() {
  const focused = document.activeElement;

  // A dialog with nothing focusable has focus itself, which `blur()` rejects.
  if (
    focused instanceof HTMLElement &&
    focused !== document.body &&
    focused.localName !== 'dialog'
  ) {
    await blur(focused);
  }
}

// Bound once and passed by identifier - an inline arrow function isn't valid
// inside a `{{ }}` mustache in a real .gts template (see AGENTS.md).
const noop = () => {};

const listBoxItems = ['Option 1', 'Option 2', 'Option 3'];
const listBoxSelection = ['Option 2'];

type ListBoxItem =
  | string
  | { id: string; label: string; disabled?: boolean; isSelectAll?: boolean };
// The items of the variants that open a menu with more than labels in it.
const listBoxObjects: Record<string, ListBoxItem[]> = {
  objects: [
    { id: 'a', label: 'Option 1' },
    { id: 'b', label: 'Option 2', disabled: true },
  ],
  'select-all': [
    { id: 'all', label: 'All', isSelectAll: true },
    { id: 'a', label: 'Option 1' },
    { id: 'b', label: 'Option 2' },
  ],
};

// Dropdown's, ComboBox's, MultiSelect's and FilterableMultiSelect's variants,
// as `listBoxVariants` in dom-parity/lib/components.mjs. `flag` is turned on
// first, and `open` opens the menu.
type ListBoxCase = {
  className?: string;
  flag?: FeatureFlagName;
  items?: 'objects' | 'select-all';
  open?: boolean;
  selected?: boolean;
  typeahead?: boolean;
  useTitleInItem?: boolean;
} & Pick<
  DropdownSignature<ListBoxItem>['Args'],
  | 'autoAlign'
  | 'direction'
  | 'disabled'
  | 'helperText'
  | 'hideLabel'
  | 'invalid'
  | 'invalidText'
  | 'readOnly'
  | 'size'
  | 'type'
  | 'warn'
  | 'warnText'
>;
const listBoxVariants: Record<string, ListBoxCase> = {
  default: {},
  'size-sm': { size: 'sm' },
  'size-lg': { size: 'lg' },
  'helper-text': { helperText: 'Helper text' },
  invalid: { invalid: true, invalidText: 'Invalid value' },
  warn: { warn: true, warnText: 'Warning message' },
  disabled: { disabled: true },
  'read-only': { readOnly: true },
  selected: { selected: true },
  'direction-top': { direction: 'top' },
  'auto-align': { autoAlign: true },
  'floating-styles': { flag: 'enable-v12-dynamic-floating-styles' },
  'v12-autoalign': { flag: 'enable-v12-autoalign' },
  open: { open: true },
  'open-selected': { open: true, selected: true },
  'open-disabled-item': { open: true, items: 'objects' },
};
const inlineListBoxVariants: Record<string, ListBoxCase> = {
  inline: { type: 'inline' },
  'inline-invalid': {
    type: 'inline',
    invalid: true,
    invalidText: 'Invalid value',
  },
  'hide-label': { hideLabel: true },
};
const multiSelectVariants: Record<string, ListBoxCase> = {
  ...listBoxVariants,
  ...inlineListBoxVariants,
  'open-item-titles': { open: true, useTitleInItem: true },
  'open-select-all': { open: true, items: 'select-all' },
};

function enableFlag(context: RenderingTestContext, flag?: FeatureFlagName) {
  if (flag) {
    context.owner.lookup('service:carbon.feature-flags').enable(flag);
  }
}

const switcherOptions = ['One', 'Two'];
const skeletonHeaders = [{ header: 'Name' }, { header: 'Status' }];

const fluidInputProps = { maxlength: '10', 'data-test': 'filter' };

module('DOM parity | Carbon React', function (hooks) {
  setupRenderingTest(hooks);
  failOnStaleDifferences(hooks);

  module('Button', function () {
    test('primary-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="primary" @size="lg">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'primary-lg',
        this.element.firstElementChild,
      );
    });

    test('secondary', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="secondary" @size="md">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'secondary',
        this.element.firstElementChild,
      );
    });

    test('danger', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="danger" @size="md">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'danger',
        this.element.firstElementChild,
      );
    });

    test('tertiary', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="tertiary" @size="md">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'tertiary',
        this.element.firstElementChild,
      );
    });

    test('ghost', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="ghost" @size="md">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'ghost',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="primary" @size="sm">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="primary" @size="md">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('size-xl', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="primary" @size="xl">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'size-xl',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="primary" @size="md" @disabled={{true}}>Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button>Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-xs', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @size="xs">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'size-xs',
        this.element.firstElementChild,
      );
    });

    test('size-2xl', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @size="2xl">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'size-2xl',
        this.element.firstElementChild,
      );
    });

    test('danger-primary', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="danger--primary">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'danger-primary',
        this.element.firstElementChild,
      );
    });

    test('danger-tertiary', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="danger--tertiary">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'danger-tertiary',
        this.element.firstElementChild,
      );
    });

    test('danger-ghost', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @kind="danger--ghost">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'danger-ghost',
        this.element.firstElementChild,
      );
    });

    test('danger-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button
            @kind="danger"
            @dangerDescription="Deletes the project"
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'danger-description',
        this.element.firstElementChild,
      );
    });

    test('danger-primary-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button
            @kind="danger--primary"
            @dangerDescription="Deletes the project"
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'danger-primary-description',
        this.element.firstElementChild,
      );
    });

    test('expressive', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @isExpressive={{true}} @size="lg">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'expressive',
        this.element.firstElementChild,
      );
    });

    test('href', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @href="#docs">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'href',
        this.element.firstElementChild,
      );
    });

    test('href-disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @href="#docs" @disabled={{true}}>Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'href-disabled',
        this.element.firstElementChild,
      );
    });

    test('href-danger-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button
            @href="#docs"
            @kind="danger"
            @dangerDescription="Deletes the project"
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'href-danger-description',
        this.element.firstElementChild,
      );
    });

    test('with-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button @renderIcon={{Add}} @iconDescription="Add">Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'with-icon',
        this.element.firstElementChild,
      );
    });

    test('icon-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button
            @hasIconOnly={{true}}
            @renderIcon={{Add}}
            @iconDescription="Add"
            @kind="ghost"
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'icon-only',
        this.element.firstElementChild,
      );
    });

    test('icon-only-v12-release', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      await render(
        <template>
          <Button
            @hasIconOnly={{true}}
            @renderIcon={{Add}}
            @iconDescription="Add"
            @kind="ghost"
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'icon-only-v12-release',
        this.element.firstElementChild,
      );
    });

    test('icon-only-floating-styles', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <Button
            @hasIconOnly={{true}}
            @renderIcon={{Add}}
            @iconDescription="Add"
            @kind="ghost"
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'icon-only-floating-styles',
        this.element.firstElementChild,
      );
    });

    test('icon-only-selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button
            @hasIconOnly={{true}}
            @renderIcon={{Add}}
            @iconDescription="Add"
            @kind="ghost"
            @isSelected={{true}}
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'icon-only-selected',
        this.element.firstElementChild,
      );
    });

    test('icon-only-badge', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Button
            @hasIconOnly={{true}}
            @renderIcon={{Add}}
            @iconDescription="Add"
            @kind="ghost"
            @size="lg"
            @badgeCount={{4}}
          >Button</Button>
        </template>,
      );
      assertDomParity(
        assert,
        buttonFixture,
        'icon-only-badge',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, buttonFixture, [
        'primary-lg',
        'secondary',
        'danger',
        'tertiary',
        'ghost',
        'size-sm',
        'size-md',
        'size-xl',
        'disabled',
        'default',
        'size-xs',
        'size-2xl',
        'danger-primary',
        'danger-tertiary',
        'danger-ghost',
        'danger-description',
        'danger-primary-description',
        'expressive',
        'href',
        'href-disabled',
        'href-danger-description',
        'with-icon',
        'icon-only',
        'icon-only-selected',
        'icon-only-badge',
        'icon-only-v12-release',
        'icon-only-floating-styles',
      ]);
    });
  });

  module('PaginationNav', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><PaginationNav @totalItems={{25}} /></template>);
      assertDomParity(
        assert,
        paginationNavFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('page-12', async function (this: RenderingTestContext, assert) {
      await render(
        <template><PaginationNav @totalItems={{25}} @page={{12}} /></template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'page-12',
        this.element.firstElementChild,
      );
    });

    test('last-page', async function (this: RenderingTestContext, assert) {
      await render(
        <template><PaginationNav @totalItems={{25}} @page={{24}} /></template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'last-page',
        this.element.firstElementChild,
      );
    });

    test('few-items', async function (this: RenderingTestContext, assert) {
      await render(<template><PaginationNav @totalItems={{4}} /></template>);
      assertDomParity(
        assert,
        paginationNavFixture,
        'few-items',
        this.element.firstElementChild,
      );
    });

    test('items-shown-4', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PaginationNav @totalItems={{10}} @itemsShown={{4}} />
        </template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'items-shown-4',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PaginationNav @totalItems={{25}} @size="sm" @itemsShown={{6}} />
        </template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(
        <template><PaginationNav @totalItems={{25}} @size="md" /></template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('disable-overflow', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PaginationNav
            @totalItems={{25}}
            @page={{12}}
            @disableOverflow={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'disable-overflow',
        this.element.firstElementChild,
      );
    });

    test('loop', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PaginationNav @totalItems={{10}} @loop={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'loop',
        this.element.firstElementChild,
      );
    });

    test('tooltip-alignment', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PaginationNav
            @totalItems={{10}}
            @tooltipAlignment="end"
            @tooltipPosition="right"
          />
        </template>,
      );
      assertDomParity(
        assert,
        paginationNavFixture,
        'tooltip-alignment',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, paginationNavFixture, [
        'default',
        'page-12',
        'last-page',
        'few-items',
        'items-shown-4',
        'size-sm',
        'size-md',
        'disable-overflow',
        'loop',
        'tooltip-alignment',
      ]);
    });
  });

  module('IconButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add"><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('ghost-selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add" @kind="ghost" @isSelected={{true}}><Add
            /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'ghost-selected',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add" @size="sm"><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add" @disabled={{true}}><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('align-bottom', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add" @align="bottom"><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'align-bottom',
        this.element.firstElementChild,
      );
    });

    test('wrapper-classes', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add" @wrapperClasses="custom-wrapper"><Add
            /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'wrapper-classes',
        this.element.firstElementChild,
      );
    });

    test('default-open', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add" @defaultOpen={{true}}><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'default-open',
        this.element.firstElementChild,
      );
    });

    test('danger-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton
            @label="Add"
            @kind="danger--primary"
            @dangerDescription="Deletes the item"
          ><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'danger-description',
        this.element.firstElementChild,
      );
    });

    test('href', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton @label="Add" @href="#docs"><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'href',
        this.element.firstElementChild,
      );
    });

    test('badge', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton
            @label="Add"
            @kind="ghost"
            @size="lg"
            @badgeCount={{4}}
          ><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'badge',
        this.element.firstElementChild,
      );
    });

    test('badge-truncated', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton
            @label="Add"
            @kind="ghost"
            @size="lg"
            @badgeCount={{1000}}
          ><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'badge-truncated',
        this.element.firstElementChild,
      );
    });

    test('badge-dot', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton
            @label="Add"
            @kind="ghost"
            @size="lg"
            @badgeCount={{0}}
          ><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'badge-dot',
        this.element.firstElementChild,
      );
    });

    test('href-badge', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconButton
            @label="Add"
            @href="#docs"
            @kind="ghost"
            @size="lg"
            @badgeCount={{4}}
          ><Add /></IconButton>
        </template>,
      );
      assertDomParity(
        assert,
        iconButtonFixture,
        'href-badge',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, iconButtonFixture, [
        'default',
        'ghost-selected',
        'size-sm',
        'disabled',
        'align-bottom',
        'wrapper-classes',
        'default-open',
        'danger-description',
        'href',
        'badge',
        'badge-truncated',
        'badge-dot',
        'href-badge',
      ]);
    });
  });

  module('ChatButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton>Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('secondary-md', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @kind="secondary" @size="md">Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'secondary-md',
        this.element.firstElementChild,
      );
    });

    test('ghost-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @kind="ghost" @size="sm">Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'ghost-sm',
        this.element.firstElementChild,
      );
    });

    test('danger', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @kind="danger">Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'danger',
        this.element.firstElementChild,
      );
    });

    test('tertiary', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @kind="tertiary">Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'tertiary',
        this.element.firstElementChild,
      );
    });

    test('with-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @renderIcon={{Add}}>Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'with-icon',
        this.element.firstElementChild,
      );
    });

    test('quick-action', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @isQuickAction={{true}} @kind="primary" @size="lg">Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'quick-action',
        this.element.firstElementChild,
      );
    });

    test('quick-action-selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @isQuickAction={{true}} @isSelected={{true}}>Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'quick-action-selected',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ChatButton @disabled={{true}}>Ask AI</ChatButton>
        </template>,
      );
      assertDomParity(
        assert,
        chatButtonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });
  });

  module('ChatButtonSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><ChatButtonSkeleton /></template>);
      assertDomParity(
        assert,
        chatButtonSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><ChatButtonSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        chatButtonSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });
  });

  module('Tag', function () {
    const types = [
      'red',
      'magenta',
      'purple',
      'blue',
      'cyan',
      'teal',
      'green',
      'gray',
      'cool-gray',
      'warm-gray',
      'high-contrast',
      'outline',
    ] as const;

    for (const type of types) {
      test(type, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Tag @type={{type}}>Tag content</Tag>
          </template>,
        );
        assertDomParity(
          assert,
          tagFixture,
          type,
          this.element.firstElementChild,
        );
      });
    }

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tag @type="gray" @disabled={{true}}>Tag content</Tag>
        </template>,
      );
      assertDomParity(
        assert,
        tagFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tag @type="gray" @size="sm">Tag content</Tag>
        </template>,
      );
      assertDomParity(
        assert,
        tagFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tag @type="gray" @size="lg">Tag content</Tag>
        </template>,
      );
      assertDomParity(
        assert,
        tagFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('as-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tag @type="gray" @as="button">Tag content</Tag>
        </template>,
      );
      assertDomParity(
        assert,
        tagFixture,
        'as-button',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tagFixture, [
        ...types,
        'disabled',
        'size-sm',
        'size-lg',
        'as-button',
      ]);
    });
  });

  module('DismissibleTag', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template><DismissibleTag @text="Tag content" @type="red" /></template>,
      );
      assertDomParity(
        assert,
        dismissibleTagFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DismissibleTag @disabled={{true}} @text="Tag content" @type="gray" />
        </template>,
      );
      assertDomParity(
        assert,
        dismissibleTagFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DismissibleTag @size="sm" @text="Tag content" @type="gray" />
        </template>,
      );
      assertDomParity(
        assert,
        dismissibleTagFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('with-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DismissibleTag
            @renderIcon={{Add}}
            @text="Tag content"
            @type="blue"
          />
        </template>,
      );
      assertDomParity(
        assert,
        dismissibleTagFixture,
        'with-icon',
        this.element.firstElementChild,
      );
    });

    test('custom-title', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DismissibleTag
            @tagTitle="Full tag title"
            @text="Tag content"
            @title="Remove filter"
            @type="gray"
          />
        </template>,
      );
      assertDomParity(
        assert,
        dismissibleTagFixture,
        'custom-title',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, dismissibleTagFixture, [
        'default',
        'disabled',
        'size-sm',
        'with-icon',
        'custom-title',
      ]);
    });
  });

  module('OperationalTag', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><OperationalTag @text="Tag content" /></template>);
      assertDomParity(
        assert,
        operationalTagFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('red', async function (this: RenderingTestContext, assert) {
      await render(
        <template><OperationalTag @text="Tag content" @type="red" /></template>,
      );
      assertDomParity(
        assert,
        operationalTagFixture,
        'red',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <OperationalTag @disabled={{true}} @text="Tag content" />
        </template>,
      );
      assertDomParity(
        assert,
        operationalTagFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template><OperationalTag @size="sm" @text="Tag content" /></template>,
      );
      assertDomParity(
        assert,
        operationalTagFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('with-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <OperationalTag @renderIcon={{Add}} @text="Tag content" />
        </template>,
      );
      assertDomParity(
        assert,
        operationalTagFixture,
        'with-icon',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, operationalTagFixture, [
        'default',
        'red',
        'disabled',
        'size-sm',
        'with-icon',
      ]);
    });
  });

  module('SelectableTag', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SelectableTag @text="Tag content" /></template>);
      assertDomParity(
        assert,
        selectableTagFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTag @selected={{true}} @text="Tag content" />
        </template>,
      );
      assertDomParity(
        assert,
        selectableTagFixture,
        'selected',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTag @disabled={{true}} @text="Tag content" />
        </template>,
      );
      assertDomParity(
        assert,
        selectableTagFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template><SelectableTag @size="sm" @text="Tag content" /></template>,
      );
      assertDomParity(
        assert,
        selectableTagFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('with-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTag @renderIcon={{Add}} @text="Tag content" />
        </template>,
      );
      assertDomParity(
        assert,
        selectableTagFixture,
        'with-icon',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, selectableTagFixture, [
        'default',
        'selected',
        'disabled',
        'size-sm',
        'with-icon',
      ]);
    });
  });

  module('DefinitionTooltip', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DefinitionTooltip
            @definition="Uniform Resource Locator"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('default-open', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DefinitionTooltip
            @defaultOpen={{true}}
            @definition="Uniform Resource Locator"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'default-open',
        this.element.firstElementChild,
      );
    });

    test('align-top', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DefinitionTooltip
            @align="top"
            @definition="Uniform Resource Locator"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'align-top',
        this.element.firstElementChild,
      );
    });

    test('auto-align', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DefinitionTooltip
            @autoAlign={{true}}
            @definition="Uniform Resource Locator"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'auto-align',
        this.element.firstElementChild,
      );
    });

    test('v12-autoalign', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-autoalign');
      await render(
        <template>
          <DefinitionTooltip
            @definition="Uniform Resource Locator"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'v12-autoalign',
        this.element.firstElementChild,
      );
    });

    test('v12-release', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      await render(
        <template>
          <DefinitionTooltip
            @definition="Uniform Resource Locator"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'v12-release',
        this.element.firstElementChild,
      );
    });

    test('floating-styles', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <DefinitionTooltip
            @definition="Uniform Resource Locator"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'floating-styles',
        this.element.firstElementChild,
      );
    });

    test('class-names', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DefinitionTooltip
            @className="custom-popover"
            @definition="Uniform Resource Locator"
            @triggerClassName="custom-trigger"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'class-names',
        this.element.firstElementChild,
      );
    });

    test('id', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DefinitionTooltip
            @definition="Uniform Resource Locator"
            @id="url-definition"
          >URL</DefinitionTooltip>
        </template>,
      );
      assertDomParity(
        assert,
        definitionTooltipFixture,
        'id',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, definitionTooltipFixture, [
        'default',
        'default-open',
        'align-top',
        'auto-align',
        'v12-autoalign',
        'v12-release',
        'floating-styles',
        'class-names',
        'id',
      ]);
    });
  });

  module('Popover', function () {
    const variants: Record<
      string,
      Partial<PopoverSignature['Args']> & { flag?: FeatureFlagName }
    > = {
      closed: { open: false },
      open: {},
      'align-top-start': { align: 'top-start' },
      'align-right-end': { align: 'right-end' },
      'no-caret': { caret: false },
      'no-drop-shadow': { dropShadow: false },
      'high-contrast': { highContrast: true },
      border: { border: true },
      'background-token': { backgroundToken: 'background' },
      'as-div': { as: 'div' },
      'tab-tip': { isTabTip: true },
      'tab-tip-closed': { isTabTip: true, open: false },
      'auto-align': { autoAlign: true },
      'v12-release': { flag: 'enable-v12-release' },
      'floating-styles': { flag: 'enable-v12-dynamic-floating-styles' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const open = props.open ?? true;

        enableFlag(this, props.flag);
        await render(
          <template>
            <Popover
              @align={{props.align}}
              @as={{props.as}}
              @autoAlign={{props.autoAlign}}
              @backgroundToken={{props.backgroundToken}}
              @border={{props.border}}
              @caret={{props.caret}}
              @dropShadow={{props.dropShadow}}
              @highContrast={{props.highContrast}}
              @isTabTip={{props.isTabTip}}
              @open={{open}}
              as |PopoverContent trigger|
            >
              <button type="button" {{trigger}}>Open</button>
              <PopoverContent class="custom-content">Popover content</PopoverContent>
            </Popover>
          </template>,
        );
        assertDomParity(
          assert,
          popoverFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, popoverFixture, Object.keys(variants));
    });
  });

  module('Tooltip', function () {
    const variants: Record<string, TooltipSignature['Args']> = {
      label: { label: 'Tooltip label' },
      description: { description: 'Tooltip description' },
      open: { label: 'Tooltip label', defaultOpen: true },
      'align-bottom': { label: 'Tooltip label', align: 'bottom' },
      'align-left-start': { label: 'Tooltip label', align: 'left-start' },
      'no-high-contrast': { label: 'Tooltip label', highContrast: false },
      'drop-shadow': { label: 'Tooltip label', dropShadow: true },
      'auto-align': { label: 'Tooltip label', autoAlign: true },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Tooltip
              @align={{props.align}}
              @autoAlign={{props.autoAlign}}
              @defaultOpen={{props.defaultOpen}}
              @description={{props.description}}
              @dropShadow={{props.dropShadow}}
              @highContrast={{props.highContrast}}
              @label={{props.label}}
              as |trigger|
            >
              <button type="button" {{trigger}}>Trigger</button>
            </Tooltip>
          </template>,
        );
        assertDomParity(
          assert,
          tooltipFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tooltipFixture, Object.keys(variants));
    });
  });

  module('Toggletip', function () {
    const variants: Record<
      string,
      ToggletipSignature['Args'] & { buttonLabel?: string }
    > = {
      default: {},
      open: { defaultOpen: true },
      'align-right': { align: 'right' },
      'button-label': { buttonLabel: 'Additional information' },
      'as-div': { as: 'div' },
      'auto-align': { autoAlign: true },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Toggletip
              @align={{props.align}}
              @as={{props.as}}
              @autoAlign={{props.autoAlign}}
              @defaultOpen={{props.defaultOpen}}
              as |toggletip|
            >
              <toggletip.Button
                @label={{props.buttonLabel}}
              >Trigger</toggletip.Button>
              <toggletip.Content>
                <p>Toggletip content</p>
                <ToggletipActions>
                  <Button @size="sm">Button</Button>
                </ToggletipActions>
              </toggletip.Content>
            </Toggletip>
          </template>,
        );
        assertDomParity(
          assert,
          toggletipFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, toggletipFixture, Object.keys(variants));
    });
  });

  module('ToggletipLabel', function () {
    const variants: Record<string, ToggletipLabelSignature['Args']> = {
      default: {},
      'as-div': { as: 'div' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <ToggletipLabel @as={{props.as}}>Toggletip label</ToggletipLabel>
          </template>,
        );
        assertDomParity(
          assert,
          toggletipLabelFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, toggletipLabelFixture, Object.keys(variants));
    });
  });

  module('AILabel', function () {
    const variants: Record<string, AILabelSignature['Args']> = {
      default: {},
      open: { defaultOpen: true },
      'size-mini': { size: 'mini' },
      'size-2xs': { size: '2xs' },
      'size-sm': { size: 'sm' },
      'size-md': { size: 'md' },
      'size-lg': { size: 'lg' },
      'size-xl': { size: 'xl' },
      inline: { kind: 'inline' },
      'inline-text': { kind: 'inline', textLabel: 'Text goes here' },
      'text-label': { textLabel: 'Text goes here' },
      'ai-text': { aiText: 'IA' },
      'align-bottom': { align: 'bottom' },
      'no-auto-align': { autoAlign: false },
      'class-name': { className: 'custom-class' },
      revert: { revertActive: true },
      'revert-label': { revertActive: true, revertLabel: 'Undo' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <AILabel
              @aiText={{props.aiText}}
              @align={{props.align}}
              @autoAlign={{props.autoAlign}}
              @className={{props.className}}
              @defaultOpen={{props.defaultOpen}}
              @kind={{props.kind}}
              @revertActive={{props.revertActive}}
              @revertLabel={{props.revertLabel}}
              @size={{props.size}}
              @textLabel={{props.textLabel}}
              as |label|
            >
              <label.Content>
                <p>AI Explained</p>
                <label.Actions><Button>View details</Button></label.Actions>
              </label.Content>
            </AILabel>
          </template>,
        );
        assertDomParity(
          assert,
          aiLabelFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, aiLabelFixture, Object.keys(variants));
    });
  });

  module('Loading', function () {
    test('overlay-active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Active loading indicator"
            @withOverlay={{true}}
            @active={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'overlay-active',
        this.element.firstElementChild,
      );
    });

    test('overlay-active-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Active loading indicator"
            @withOverlay={{true}}
            @active={{true}}
            @small={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'overlay-active-small',
        this.element.firstElementChild,
      );
    });

    test('overlay-inactive', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Stopped loading indicator"
            @withOverlay={{true}}
            @active={{false}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'overlay-inactive',
        this.element.firstElementChild,
      );
    });

    test('overlay-inactive-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Stopped loading indicator"
            @withOverlay={{true}}
            @active={{false}}
            @small={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'overlay-inactive-small',
        this.element.firstElementChild,
      );
    });

    test('plain-active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Active loading indicator"
            @withOverlay={{false}}
            @active={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'plain-active',
        this.element.firstElementChild,
      );
    });

    test('plain-active-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Active loading indicator"
            @withOverlay={{false}}
            @active={{true}}
            @small={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'plain-active-small',
        this.element.firstElementChild,
      );
    });

    test('plain-inactive', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Stopped loading indicator"
            @withOverlay={{false}}
            @active={{false}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'plain-inactive',
        this.element.firstElementChild,
      );
    });

    test('plain-inactive-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Loading
            @description="Stopped loading indicator"
            @withOverlay={{false}}
            @active={{false}}
            @small={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        loadingFixture,
        'plain-inactive-small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, loadingFixture, [
        'overlay-active',
        'overlay-active-small',
        'overlay-inactive',
        'overlay-inactive-small',
        'plain-active',
        'plain-active-small',
        'plain-inactive',
        'plain-inactive-small',
      ]);
    });
  });

  module('InlineLoading', function () {
    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineLoading
            @status="active"
            @description="Active loading indicator"
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineLoadingFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('icon-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineLoading @status="active" @iconDescription="Loading data..." />
        </template>,
      );
      assertDomParity(
        assert,
        inlineLoadingFixture,
        'icon-description',
        this.element.firstElementChild,
      );
    });

    test('inactive', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineLoading @status="inactive" @description="Idle" />
        </template>,
      );
      assertDomParity(
        assert,
        inlineLoadingFixture,
        'inactive',
        this.element.firstElementChild,
      );
    });

    test('finished', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineLoading
            @status="finished"
            @description="Submitted!"
            @successDelay={{0}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineLoadingFixture,
        'finished',
        this.element.firstElementChild,
      );
    });

    test('error', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineLoading @status="error" @description="Failed" />
        </template>,
      );
      assertDomParity(
        assert,
        inlineLoadingFixture,
        'error',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, inlineLoadingFixture, [
        'active',
        'icon-description',
        'inactive',
        'finished',
        'error',
      ]);
    });
  });

  module('Copy', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Copy @ariaLabel="Copy">npm install</Copy>
        </template>,
      );
      assertDomParity(
        assert,
        copyFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('align-top', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Copy @ariaLabel="Copy" @align="top">npm install</Copy>
        </template>,
      );
      assertDomParity(
        assert,
        copyFixture,
        'align-top',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Copy @ariaLabel="Copy" @disabled={{true}}>npm install</Copy>
        </template>,
      );
      assertDomParity(
        assert,
        copyFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, copyFixture, [
        'default',
        'align-top',
        'disabled',
      ]);
    });
  });

  module('CopyButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><CopyButton /></template>);
      assertDomParity(
        assert,
        copyButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('icon-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template><CopyButton @iconDescription="Duplicate" /></template>,
      );
      assertDomParity(
        assert,
        copyButtonFixture,
        'icon-description',
        this.element.firstElementChild,
      );
    });

    test('align-top', async function (this: RenderingTestContext, assert) {
      await render(<template><CopyButton @align="top" /></template>);
      assertDomParity(
        assert,
        copyButtonFixture,
        'align-top',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(<template><CopyButton @disabled={{true}} /></template>);
      assertDomParity(
        assert,
        copyButtonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('kind-ghost', async function (this: RenderingTestContext, assert) {
      await render(<template><CopyButton @kind="ghost" /></template>);
      assertDomParity(
        assert,
        copyButtonFixture,
        'kind-ghost',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><CopyButton @size="sm" /></template>);
      assertDomParity(
        assert,
        copyButtonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('href', async function (this: RenderingTestContext, assert) {
      await render(<template><CopyButton @href="#" @kind="ghost" /></template>);
      assertDomParity(
        assert,
        copyButtonFixture,
        'href',
        this.element.firstElementChild,
      );
    });

    test('is-selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template><CopyButton @kind="ghost" @isSelected={{true}} /></template>,
      );
      assertDomParity(
        assert,
        copyButtonFixture,
        'is-selected',
        this.element.firstElementChild,
      );
    });

    test('danger', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CopyButton @kind="danger" @dangerDescription="Deletes the copy" />
        </template>,
      );
      assertDomParity(
        assert,
        copyButtonFixture,
        'danger',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, copyButtonFixture, [
        'default',
        'icon-description',
        'align-top',
        'disabled',
        'kind-ghost',
        'size-sm',
        'href',
        'is-selected',
        'danger',
      ]);
    });
  });

  module('CodeSnippet', function () {
    test('single', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet>npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'single',
        this.element.firstElementChild,
      );
    });

    test('multi', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @type="multi">line 1 line 2</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'multi',
        this.element.firstElementChild,
      );
    });

    test('inline', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @type="inline">npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'inline',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @disabled={{true}}>npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('multi-disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @type="multi" @disabled={{true}}>npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'multi-disabled',
        this.element.firstElementChild,
      );
    });

    test('inline-disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @type="inline" @disabled={{true}}>npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'inline-disabled',
        this.element.firstElementChild,
      );
    });

    test('hide-copy-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @hideCopyButton={{true}}>npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'hide-copy-button',
        this.element.firstElementChild,
      );
    });

    test('inline-hide-copy-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @type="inline" @hideCopyButton={{true}}>npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'inline-hide-copy-button',
        this.element.firstElementChild,
      );
    });

    test('wrap-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @type="multi" @wrapText={{true}}>npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'wrap-text',
        this.element.firstElementChild,
      );
    });

    test('aria-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @ariaLabel="Install command">npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'aria-label',
        this.element.firstElementChild,
      );
    });

    test('copy-button-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @copyButtonDescription="Copy the command">npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'copy-button-description',
        this.element.firstElementChild,
      );
    });

    test('align', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CodeSnippet @type="multi" @align="top">npm install</CodeSnippet>
        </template>,
      );
      assertDomParity(
        assert,
        codeSnippetFixture,
        'align',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, codeSnippetFixture, [
        'single',
        'multi',
        'inline',
        'disabled',
        'multi-disabled',
        'inline-disabled',
        'hide-copy-button',
        'inline-hide-copy-button',
        'wrap-text',
        'aria-label',
        'copy-button-description',
        'align',
      ]);
    });
  });

  module('Link', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about">Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about" @disabled={{true}}>Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('inline', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about" @inline={{true}}>Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'inline',
        this.element.firstElementChild,
      );
    });

    test('visited', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about" @visited={{true}}>Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'visited',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about" @size="sm">Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about" @size="lg">Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('target-blank', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about" @target="_blank">Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'target-blank',
        this.element.firstElementChild,
      );
    });

    test('as-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @as="button" @href="/about">Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'as-button',
        this.element.firstElementChild,
      );
    });

    test('with-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Link @href="/about" @renderIcon={{Add}}>Link text</Link>
        </template>,
      );
      assertDomParity(
        assert,
        linkFixture,
        'with-icon',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, linkFixture, [
        'default',
        'disabled',
        'inline',
        'visited',
        'size-sm',
        'size-lg',
        'target-blank',
        'as-button',
        'with-icon',
      ]);
    });
  });

  module('UnorderedList', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <UnorderedList>
            <ListItem>Item 1</ListItem>
            <ListItem>Item 2</ListItem>
          </UnorderedList>
        </template>,
      );
      assertDomParity(
        assert,
        unorderedListFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('nested', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <UnorderedList @nested={{true}}>
            <ListItem>Item 1</ListItem>
            <ListItem>Item 2</ListItem>
          </UnorderedList>
        </template>,
      );
      assertDomParity(
        assert,
        unorderedListFixture,
        'nested',
        this.element.firstElementChild,
      );
    });

    test('expressive', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <UnorderedList @isExpressive={{true}}>
            <ListItem>Item 1</ListItem>
            <ListItem>Item 2</ListItem>
          </UnorderedList>
        </template>,
      );
      assertDomParity(
        assert,
        unorderedListFixture,
        'expressive',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, unorderedListFixture, [
        'default',
        'nested',
        'expressive',
      ]);
    });
  });

  module('OrderedList', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <OrderedList>
            <ListItem>Item 1</ListItem>
            <ListItem>Item 2</ListItem>
          </OrderedList>
        </template>,
      );
      assertDomParity(
        assert,
        orderedListFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('nested', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <OrderedList @nested={{true}}>
            <ListItem>Item 1</ListItem>
            <ListItem>Item 2</ListItem>
          </OrderedList>
        </template>,
      );
      assertDomParity(
        assert,
        orderedListFixture,
        'nested',
        this.element.firstElementChild,
      );
    });

    test('expressive', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <OrderedList @isExpressive={{true}}>
            <ListItem>Item 1</ListItem>
            <ListItem>Item 2</ListItem>
          </OrderedList>
        </template>,
      );
      assertDomParity(
        assert,
        orderedListFixture,
        'expressive',
        this.element.firstElementChild,
      );
    });

    test('native', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <OrderedList @native={{true}}>
            <ListItem>Item 1</ListItem>
            <ListItem>Item 2</ListItem>
          </OrderedList>
        </template>,
      );
      assertDomParity(
        assert,
        orderedListFixture,
        'native',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, orderedListFixture, [
        'default',
        'nested',
        'expressive',
        'native',
      ]);
    });
  });

  module('ListItem', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ListItem>Item content</ListItem>
        </template>,
      );
      assertDomParity(
        assert,
        listItemFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, listItemFixture, ['default']);
    });
  });

  module('Grid', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid>Grid content</Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid @condensed={{true}}>Grid content</Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'condensed',
        this.element.firstElementChild,
      );
    });

    test('narrow', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid @narrow={{true}}>Grid content</Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'narrow',
        this.element.firstElementChild,
      );
    });

    test('full-width', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid @fullWidth={{true}}>Grid content</Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'full-width',
        this.element.firstElementChild,
      );
    });

    test('with-row-gap', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid @withRowGap={{true}}>Grid content</Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'with-row-gap',
        this.element.firstElementChild,
      );
    });

    test('align-start', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid @align="start">Grid content</Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'align-start',
        this.element.firstElementChild,
      );
    });

    test('align-end', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid @align="end">Grid content</Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'align-end',
        this.element.firstElementChild,
      );
    });

    test('columns', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid as |g|><g.Column
              @sm={{4}}
              @md={{hash span=4 offset=2}}
              @lg="75%"
            >Spans</g.Column><g.Column
              @lg={{hash start=3 end=9}}
              @span={{8}}
            >Lines</g.Column></Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'columns',
        this.element.firstElementChild,
      );
    });

    test('subgrid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Grid as |g|><g.Grid @narrow={{true}} @withRowGap={{true}}>Subgrid
              content</g.Grid></Grid>
        </template>,
      );
      assertDomParity(
        assert,
        gridFixture,
        'subgrid',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, gridFixture, [
        'default',
        'condensed',
        'narrow',
        'full-width',
        'with-row-gap',
        'align-start',
        'align-end',
        'columns',
        'subgrid',
      ]);
    });
  });

  module('FlexGrid', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FlexGrid>Grid content</FlexGrid>
        </template>,
      );
      assertDomParity(
        assert,
        flexGridFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FlexGrid @condensed={{true}}>Grid content</FlexGrid>
        </template>,
      );
      assertDomParity(
        assert,
        flexGridFixture,
        'condensed',
        this.element.firstElementChild,
      );
    });

    test('narrow', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FlexGrid @narrow={{true}}>Grid content</FlexGrid>
        </template>,
      );
      assertDomParity(
        assert,
        flexGridFixture,
        'narrow',
        this.element.firstElementChild,
      );
    });

    test('full-width', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FlexGrid @fullWidth={{true}}>Grid content</FlexGrid>
        </template>,
      );
      assertDomParity(
        assert,
        flexGridFixture,
        'full-width',
        this.element.firstElementChild,
      );
    });

    test('with-row-gap', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FlexGrid @withRowGap={{true}}>Grid content</FlexGrid>
        </template>,
      );
      assertDomParity(
        assert,
        flexGridFixture,
        'with-row-gap',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, flexGridFixture, [
        'default',
        'condensed',
        'narrow',
        'full-width',
        'with-row-gap',
      ]);
    });
  });

  module('Row', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Row>Row content</Row>
        </template>,
      );
      assertDomParity(
        assert,
        gridRowFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Row @condensed={{true}}>Row content</Row>
        </template>,
      );
      assertDomParity(
        assert,
        gridRowFixture,
        'condensed',
        this.element.firstElementChild,
      );
    });

    test('narrow', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Row @narrow={{true}}>Row content</Row>
        </template>,
      );
      assertDomParity(
        assert,
        gridRowFixture,
        'narrow',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, gridRowFixture, [
        'default',
        'condensed',
        'narrow',
      ]);
    });
  });

  module('Column', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Column>Column content</Column>
        </template>,
      );
      assertDomParity(
        assert,
        gridColumnFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Column @sm={{2}}>Column content</Column>
        </template>,
      );
      assertDomParity(
        assert,
        gridColumnFixture,
        'sm',
        this.element.firstElementChild,
      );
    });

    test('multi-breakpoint', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Column @sm={{4}} @md={{4}} @lg={{8}}>Column content</Column>
        </template>,
      );
      assertDomParity(
        assert,
        gridColumnFixture,
        'multi-breakpoint',
        this.element.firstElementChild,
      );
    });

    test('auto', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Column @lg={{true}}>Column content</Column>
        </template>,
      );
      assertDomParity(
        assert,
        gridColumnFixture,
        'auto',
        this.element.firstElementChild,
      );
    });

    test('offset', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Column @lg={{hash span=4 offset=2}}>Column content</Column>
        </template>,
      );
      assertDomParity(
        assert,
        gridColumnFixture,
        'offset',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, gridColumnFixture, [
        'default',
        'sm',
        'multi-breakpoint',
        'auto',
        'offset',
      ]);
    });
  });

  module('ColumnHang', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ColumnHang>Hang content</ColumnHang>
        </template>,
      );
      assertDomParity(
        assert,
        gridColumnHangFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, gridColumnHangFixture, ['default']);
    });
  });

  const notificationKinds = [
    'error',
    'info',
    'info-square',
    'success',
    'warning',
    'warning-alt',
  ] as const;

  module('ToastNotification', function () {
    for (const kind of notificationKinds) {
      test(kind, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <ToastNotification
              @kind={{kind}}
              @title="Notification title"
              @subtitle="Notification subtitle"
              @caption="Notification caption"
            />
          </template>,
        );
        assertDomParity(
          assert,
          toastNotificationFixture,
          kind,
          this.element.firstElementChild,
        );
      });
    }

    test('low-contrast', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ToastNotification
            @lowContrast={{true}}
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        toastNotificationFixture,
        'low-contrast',
        this.element.firstElementChild,
      );
    });

    test('hide-close-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ToastNotification
            @hideCloseButton={{true}}
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        toastNotificationFixture,
        'hide-close-button',
        this.element.firstElementChild,
      );
    });

    test('title-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ToastNotification @title="Notification title" /></template>,
      );
      assertDomParity(
        assert,
        toastNotificationFixture,
        'title-only',
        this.element.firstElementChild,
      );
    });

    test('labels', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ToastNotification
            @ariaLabel="Dismiss"
            @statusIconDescription="Problem"
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        toastNotificationFixture,
        'labels',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, toastNotificationFixture, [
        ...notificationKinds,
        'low-contrast',
        'hide-close-button',
        'title-only',
        'labels',
      ]);
    });
  });

  module('InlineNotification', function () {
    for (const kind of notificationKinds) {
      test(kind, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <InlineNotification
              @kind={{kind}}
              @title="Notification title"
              @subtitle="Notification subtitle"
            />
          </template>,
        );
        assertDomParity(
          assert,
          inlineNotificationFixture,
          kind,
          this.element.firstElementChild,
        );
      });
    }

    test('low-contrast', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineNotification
            @lowContrast={{true}}
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineNotificationFixture,
        'low-contrast',
        this.element.firstElementChild,
      );
    });

    test('hide-close-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineNotification
            @hideCloseButton={{true}}
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineNotificationFixture,
        'hide-close-button',
        this.element.firstElementChild,
      );
    });

    test('title-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template><InlineNotification @title="Notification title" /></template>,
      );
      assertDomParity(
        assert,
        inlineNotificationFixture,
        'title-only',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, inlineNotificationFixture, [
        ...notificationKinds,
        'low-contrast',
        'hide-close-button',
        'title-only',
      ]);
    });
  });

  module('ActionableNotification', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ActionableNotification
            @actionButtonLabel="Action"
            @caption="Notification caption"
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        actionableNotificationFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('inline', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ActionableNotification
            @actionButtonLabel="Action"
            @inline={{true}}
            @kind="success"
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        actionableNotificationFixture,
        'inline',
        this.element.firstElementChild,
      );
    });

    test('low-contrast', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ActionableNotification
            @actionButtonLabel="Action"
            @lowContrast={{true}}
            @kind="info"
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        actionableNotificationFixture,
        'low-contrast',
        this.element.firstElementChild,
      );
    });

    test('hide-close-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ActionableNotification
            @actionButtonLabel="Action"
            @hideCloseButton={{true}}
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        actionableNotificationFixture,
        'hide-close-button',
        this.element.firstElementChild,
      );
    });

    test('no-action', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ActionableNotification
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        actionableNotificationFixture,
        'no-action',
        this.element.firstElementChild,
      );
    });

    test('subtitle-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ActionableNotification
            @role="status"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        actionableNotificationFixture,
        'subtitle-only',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, actionableNotificationFixture, [
        'default',
        'inline',
        'low-contrast',
        'hide-close-button',
        'no-action',
        'subtitle-only',
      ]);
    });
  });

  module('Callout', function () {
    test('info', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Callout
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        calloutFixture,
        'info',
        this.element.firstElementChild,
      );
    });

    test('warning', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Callout
            @kind="warning"
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        calloutFixture,
        'warning',
        this.element.firstElementChild,
      );
    });

    test('low-contrast', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Callout
            @lowContrast={{true}}
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        calloutFixture,
        'low-contrast',
        this.element.firstElementChild,
      );
    });

    test('with-action', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Callout
            @actionButtonLabel="Action"
            @titleId="callout-title"
            @title="Notification title"
            @subtitle="Notification subtitle"
          />
        </template>,
      );
      assertDomParity(
        assert,
        calloutFixture,
        'with-action',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, calloutFixture, [
        'info',
        'warning',
        'low-contrast',
        'with-action',
      ]);
    });
  });

  module('NotificationButton', function () {
    const types = ['toast', 'inline', 'actionable'] as const;

    for (const type of types) {
      test(type, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <NotificationButton @notificationType={{type}} />
          </template>,
        );
        assertDomParity(
          assert,
          notificationButtonFixture,
          type,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, notificationButtonFixture, [...types]);
    });
  });

  module('NotificationActionButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NotificationActionButton>Action</NotificationActionButton>
        </template>,
      );
      assertDomParity(
        assert,
        notificationActionButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('inline', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NotificationActionButton
            @inline={{true}}
          >Action</NotificationActionButton>
        </template>,
      );
      assertDomParity(
        assert,
        notificationActionButtonFixture,
        'inline',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, notificationActionButtonFixture, [
        'default',
        'inline',
      ]);
    });
  });

  module('Tile', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tile>Tile content</Tile>
        </template>,
      );
      assertDomParity(
        assert,
        tileFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tile>
            <:default>Tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </Tile>
        </template>,
      );
      assertDomParity(
        assert,
        tileFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('decorator-rounded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tile @hasRoundedCorners={{true}}>
            <:default>Tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </Tile>
        </template>,
      );
      assertDomParity(
        assert,
        tileFixture,
        'decorator-rounded',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tileFixture, [
        'default',
        'decorator',
        'decorator-rounded',
      ]);
    });
  });

  module('ClickableTile', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ClickableTile @href="#">Clickable tile content</ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('clicked', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ClickableTile @href="#" @clicked={{true}}>Clickable tile content</ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'clicked',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ClickableTile @href="#" @disabled={{true}}>Clickable tile content</ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ClickableTile @href="#">
            <:default>Clickable tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('decorator-rounded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ClickableTile @href="#" @hasRoundedCorners={{true}}>
            <:default>Clickable tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'decorator-rounded',
        this.element.firstElementChild,
      );
    });

    test('ai-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ClickableTile @href="#" @decorator={{true}}>Clickable tile content</ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'ai-icon',
        this.element.firstElementChild,
      );
    });

    test('ai-icon-rounded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ClickableTile
            @href="#"
            @decorator={{true}}
            @hasRoundedCorners={{true}}
          >Clickable tile content</ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'ai-icon-rounded',
        this.element.firstElementChild,
      );
    });

    test('default-icons', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-tile-default-icons');
      await render(
        <template>
          <ClickableTile @href="#">Clickable tile content</ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'default-icons',
        this.element.firstElementChild,
      );
    });

    test('default-icons-disabled', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-tile-default-icons');
      await render(
        <template>
          <ClickableTile @href="#" @disabled={{true}}>Clickable tile content</ClickableTile>
        </template>,
      );
      assertDomParity(
        assert,
        clickableTileFixture,
        'default-icons-disabled',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, clickableTileFixture, [
        'default',
        'clicked',
        'disabled',
        'ai-icon',
        'ai-icon-rounded',
        'decorator',
        'decorator-rounded',
        'default-icons',
        'default-icons-disabled',
      ]);
    });
  });

  module('RadioTile', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioTile @value="a">Radio tile content</RadioTile>
        </template>,
      );
      assertDomParity(
        assert,
        radioTileFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('checked', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioTile @value="a" @checked={{true}}>Radio tile content</RadioTile>
        </template>,
      );
      assertDomParity(
        assert,
        radioTileFixture,
        'checked',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioTile @value="a" @disabled={{true}}>Radio tile content</RadioTile>
        </template>,
      );
      assertDomParity(
        assert,
        radioTileFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioTile @value="a">
            <:default>Radio tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </RadioTile>
        </template>,
      );
      assertDomParity(
        assert,
        radioTileFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('decorator-rounded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioTile @value="a" @hasRoundedCorners={{true}}>
            <:default>Radio tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </RadioTile>
        </template>,
      );
      assertDomParity(
        assert,
        radioTileFixture,
        'decorator-rounded',
        this.element.firstElementChild,
      );
    });

    test('radio-icons', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-tile-radio-icons');
      await render(
        <template>
          <RadioTile @value="a">Radio tile content</RadioTile>
        </template>,
      );
      assertDomParity(
        assert,
        radioTileFixture,
        'radio-icons',
        this.element.firstElementChild,
      );
    });

    test('radio-icons-checked', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-tile-radio-icons');
      await render(
        <template>
          <RadioTile @value="a" @checked={{true}}>Radio tile content</RadioTile>
        </template>,
      );
      assertDomParity(
        assert,
        radioTileFixture,
        'radio-icons-checked',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, radioTileFixture, [
        'default',
        'checked',
        'disabled',
        'decorator',
        'decorator-rounded',
        'radio-icons',
        'radio-icons-checked',
      ]);
    });
  });

  module('TileGroup', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TileGroup
            @name="tiles"
            @legend="Choose one"
            @defaultSelected="a"
            as |RadioTileItem|
          >
            <RadioTileItem @value="a">Option A</RadioTileItem>
            <RadioTileItem @value="b">Option B</RadioTileItem>
          </TileGroup>
        </template>,
      );
      assertDomParity(
        assert,
        tileGroupFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tileGroupFixture, ['default']);
    });
  });

  module('SelectableTile', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTile>Selectable tile content</SelectableTile>
        </template>,
      );
      assertDomParity(
        assert,
        selectableTileFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTile @selected={{true}}>Selectable tile content</SelectableTile>
        </template>,
      );
      assertDomParity(
        assert,
        selectableTileFixture,
        'selected',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTile @disabled={{true}}>Selectable tile content</SelectableTile>
        </template>,
      );
      assertDomParity(
        assert,
        selectableTileFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTile>
            <:default>Selectable tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </SelectableTile>
        </template>,
      );
      assertDomParity(
        assert,
        selectableTileFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('decorator-rounded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SelectableTile @hasRoundedCorners={{true}}>
            <:default>Selectable tile content</:default>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </SelectableTile>
        </template>,
      );
      assertDomParity(
        assert,
        selectableTileFixture,
        'decorator-rounded',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, selectableTileFixture, [
        'default',
        'selected',
        'disabled',
        'decorator',
        'decorator-rounded',
      ]);
    });
  });

  module('ExpandableTile', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ExpandableTile>
            <:above><button type="button">Above content</button></:above>
            <:below>Below content</:below>
          </ExpandableTile>
        </template>,
      );
      assertDomParity(
        assert,
        expandableTileFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ExpandableTile>
            <:above><button type="button">Above content</button></:above>
            <:below>Below content</:below>
          </ExpandableTile>
        </template>,
      );
      await click('.cds--tile__chevron');
      assertDomParity(
        assert,
        expandableTileFixture,
        'expanded',
        this.element.firstElementChild,
      );
    });

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ExpandableTile>
            <:above><button type="button">Above content</button></:above>
            <:below>Below content</:below>
            <:decorator as |AILabel|><AILabel /></:decorator>
          </ExpandableTile>
        </template>,
      );
      assertDomParity(
        assert,
        expandableTileFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, expandableTileFixture, [
        'default',
        'expanded',
        'decorator',
      ]);
    });
  });

  module('TileAboveTheFoldContent', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TileAboveTheFoldContent>Above content</TileAboveTheFoldContent>
        </template>,
      );
      assertDomParity(
        assert,
        tileAboveTheFoldContentFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tileAboveTheFoldContentFixture, ['default']);
    });
  });

  module('TileBelowTheFoldContent', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TileBelowTheFoldContent>Below content</TileBelowTheFoldContent>
        </template>,
      );
      assertDomParity(
        assert,
        tileBelowTheFoldContentFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tileBelowTheFoldContentFixture, ['default']);
    });
  });

  module('SkeletonIcon', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SkeletonIcon /></template>);
      assertDomParity(
        assert,
        skeletonIconFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, skeletonIconFixture, ['default']);
    });
  });

  module('SkeletonPlaceholder', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SkeletonPlaceholder /></template>);
      assertDomParity(
        assert,
        skeletonPlaceholderFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, skeletonPlaceholderFixture, ['default']);
    });
  });

  module('SkeletonText', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SkeletonText /></template>);
      assertDomParity(
        assert,
        skeletonTextFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('heading', async function (this: RenderingTestContext, assert) {
      await render(<template><SkeletonText @heading={{true}} /></template>);
      assertDomParity(
        assert,
        skeletonTextFixture,
        'heading',
        this.element.firstElementChild,
      );
    });

    test('paragraph', async function (this: RenderingTestContext, assert) {
      await render(<template><SkeletonText @paragraph={{true}} /></template>);
      assertDomParity(
        assert,
        skeletonTextFixture,
        'paragraph',
        this.element.firstElementChild,
      );
    });

    test('paragraph-line-count', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SkeletonText @paragraph={{true}} @lineCount={{5}} />
        </template>,
      );
      assertDomParity(
        assert,
        skeletonTextFixture,
        'paragraph-line-count',
        this.element.firstElementChild,
      );
    });

    test('paragraph-width-px', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SkeletonText @paragraph={{true}} @width="300px" />
        </template>,
      );
      assertDomParity(
        assert,
        skeletonTextFixture,
        'paragraph-width-px',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, skeletonTextFixture, [
        'default',
        'heading',
        'paragraph',
        'paragraph-line-count',
        'paragraph-width-px',
      ]);
    });
  });

  module('TextAreaSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><TextAreaSkeleton /></template>);
      assertDomParity(
        assert,
        textAreaSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template><TextAreaSkeleton @hideLabel={{true}} /></template>,
      );
      assertDomParity(
        assert,
        textAreaSkeletonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, textAreaSkeletonFixture, [
        'default',
        'hide-label',
      ]);
    });
  });

  module('SliderSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SliderSkeleton /></template>);
      assertDomParity(
        assert,
        sliderSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(<template><SliderSkeleton @hideLabel={{true}} /></template>);
      assertDomParity(
        assert,
        sliderSkeletonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('two-handles', async function (this: RenderingTestContext, assert) {
      await render(
        <template><SliderSkeleton @twoHandles={{true}} /></template>,
      );
      assertDomParity(
        assert,
        sliderSkeletonFixture,
        'two-handles',
        this.element.firstElementChild,
      );
    });

    test('two-handles-labelled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SliderSkeleton
            @twoHandles={{true}}
            @ariaLabel="Lower bound"
            @unstable_ariaLabelHandleUpper="Upper bound"
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderSkeletonFixture,
        'two-handles-labelled',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sliderSkeletonFixture, [
        'default',
        'hide-label',
        'two-handles',
        'two-handles-labelled',
      ]);
    });
  });

  module('FileUploaderSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FileUploaderSkeleton /></template>);
      assertDomParity(
        assert,
        fileUploaderSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fileUploaderSkeletonFixture, ['default']);
    });
  });

  module('Checkbox', function () {
    // The props dom-parity/lib/components.mjs renders each variant with,
    // besides its `id` and `labelText`.
    const variants: Record<string, CheckboxSignature['Args']> = {
      default: {},
      checked: { checked: true },
      indeterminate: { indeterminate: true },
      disabled: { disabled: true },
      'read-only': { readOnly: true },
      'hide-label': { hideLabel: true },
      'helper-text': { helperText: 'Helper text' },
      invalid: { invalid: true, invalidText: 'Invalid selection' },
      warn: { warn: true, warnText: 'Warning message' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Checkbox
              @id="checkbox-1"
              @labelText="Checkbox label"
              @checked={{props.checked}}
              @indeterminate={{props.indeterminate}}
              @disabled={{props.disabled}}
              @readOnly={{props.readOnly}}
              @hideLabel={{props.hideLabel}}
              @helperText={{props.helperText}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          checkboxFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, checkboxFixture, Object.keys(variants));
    });
  });

  module('CheckboxGroup', function () {
    // The props dom-parity/lib/components.mjs renders each variant with,
    // besides its `legendText`.
    const variants: Record<
      string,
      Omit<CheckboxGroupSignature['Args'], 'legendText'>
    > = {
      default: {},
      horizontal: { orientation: 'horizontal' },
      'legend-id': { legendId: 'group-legend' },
      disabled: { disabled: true },
      'read-only': { readOnly: true },
      'helper-text': { helperText: 'Helper text' },
      invalid: { invalid: true, invalidText: 'Invalid selection' },
      warn: { warn: true, warnText: 'Warning message' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <CheckboxGroup
              @legendText="Group label"
              @legendId={{props.legendId}}
              @orientation={{props.orientation}}
              @disabled={{props.disabled}}
              @readOnly={{props.readOnly}}
              @helperText={{props.helperText}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              as |Checkbox|
            >
              <Checkbox @id="checkbox-1" @labelText="Checkbox label 1" />
              <Checkbox @id="checkbox-2" @labelText="Checkbox label 2" />
            </CheckboxGroup>
          </template>,
        );
        assertDomParity(
          assert,
          checkboxGroupFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <CheckboxGroup @legendText="Group label">
            <:decorator as |AILabel|><AILabel /></:decorator>
            <:default as |Checkbox|>
              <Checkbox @id="checkbox-1" @labelText="Checkbox label 1" />
              <Checkbox @id="checkbox-2" @labelText="Checkbox label 2" />
            </:default>
          </CheckboxGroup>
        </template>,
      );
      assertDomParity(
        assert,
        checkboxGroupFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, checkboxGroupFixture, [
        ...Object.keys(variants),
        'decorator',
      ]);
    });
  });

  module('InlineCheckbox', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineCheckbox
            @id="inline-checkbox-1"
            @name="inline-checkbox"
            @ariaLabel="Select row"
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineCheckboxFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('checked', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineCheckbox
            @id="inline-checkbox-1"
            @name="inline-checkbox"
            @ariaLabel="Select row"
            @checked={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineCheckboxFixture,
        'checked',
        this.element.firstElementChild,
      );
    });

    test('indeterminate', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineCheckbox
            @id="inline-checkbox-1"
            @name="inline-checkbox"
            @ariaLabel="Select row"
            @indeterminate={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineCheckboxFixture,
        'indeterminate',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineCheckbox
            @id="inline-checkbox-1"
            @name="inline-checkbox"
            @ariaLabel="Select row"
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineCheckboxFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('title', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <InlineCheckbox
            @id="inline-checkbox-1"
            @name="inline-checkbox"
            @ariaLabel="Select row"
            @title="Select this row"
          />
        </template>,
      );
      assertDomParity(
        assert,
        inlineCheckboxFixture,
        'title',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, inlineCheckboxFixture, [
        'default',
        'checked',
        'indeterminate',
        'disabled',
        'title',
      ]);
    });
  });

  module('RadioButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton
            @name="radio-group"
            @value="a"
            @labelText="Radio label"
          />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('checked', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton
            @name="radio-group"
            @value="a"
            @labelText="Radio label"
            @checked={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'checked',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton
            @name="radio-group"
            @value="a"
            @labelText="Radio label"
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('label-position-left', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton
            @name="radio-group"
            @value="a"
            @labelText="Radio label"
            @labelPosition="left"
          />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'label-position-left',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton
            @name="radio-group"
            @value="a"
            @labelText="Radio label"
            @hideLabel={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('no-value', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton @name="radio-group" @labelText="Radio label" />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'no-value',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton
            @name="radio-group"
            @value="a"
            @labelText="Radio label"
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButton
            @name="radio-group"
            @value="a"
            @labelText="Radio label"
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, radioButtonFixture, [
        'default',
        'checked',
        'disabled',
        'label-position-left',
        'hide-label',
        'no-value',
        'invalid',
        'warn',
      ]);
    });
  });

  module('RadioButtonGroup', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('vertical', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @orientation="vertical"
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'vertical',
        this.element.firstElementChild,
      );
    });

    test('label-position-left', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @labelPosition="left"
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'label-position-left',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @disabled={{true}}
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('default-selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @defaultSelected="a"
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'default-selected',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @readOnly={{true}}
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @invalid={{true}}
            @invalidText="Invalid selection"
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @warn={{true}}
            @warnText="Warning message"
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('helper-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <RadioButtonGroup
            @name="radio-group"
            @legendText="Choose one"
            @helperText="Helper text"
            as |Radio|
          >
            <Radio @value="a" @labelText="Option A" />
            <Radio @value="b" @labelText="Option B" />
          </RadioButtonGroup>
        </template>,
      );
      assertDomParity(
        assert,
        radioButtonGroupFixture,
        'helper-text',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, radioButtonGroupFixture, [
        'default',
        'vertical',
        'label-position-left',
        'disabled',
        'default-selected',
        'read-only',
        'invalid',
        'warn',
        'helper-text',
      ]);
    });
  });

  module('Toggle', function () {
    // The props dom-parity/lib/components.mjs renders each variant with,
    // besides its `id` and `labelText`.
    const variants: Record<string, ToggleSignature['Args']> = {
      default: {},
      toggled: { toggled: true },
      disabled: { disabled: true },
      'size-sm': { size: 'sm' },
      'read-only': { readOnly: true },
      'size-sm-read-only': { size: 'sm', readOnly: true },
      'hide-label': { hideLabel: true },
      'state-labels': { labelA: 'No', labelB: 'Yes' },
      'no-label-text': { labelText: undefined },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const labelText =
          'labelText' in props ? props.labelText : 'Toggle label';

        await render(
          <template>
            <Toggle
              @id="toggle-1"
              @labelText={{labelText}}
              @toggled={{props.toggled}}
              @disabled={{props.disabled}}
              @size={{props.size}}
              @readOnly={{props.readOnly}}
              @hideLabel={{props.hideLabel}}
              @labelA={{props.labelA}}
              @labelB={{props.labelB}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          toggleFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('aria-labelledby', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Toggle
            @id="toggle-1"
            @hideLabel={{true}}
            @aria-labelledby="external-label"
          />
        </template>,
      );
      assertDomParity(
        assert,
        toggleFixture,
        'aria-labelledby',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, toggleFixture, [
        ...Object.keys(variants),
        'aria-labelledby',
      ]);
    });
  });

  module('TextInput', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template><TextInput @labelText="Text input label" /></template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('with-value', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @value="Hello" />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'with-value',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @disabled={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput
            @labelText="Text input label"
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput
            @labelText="Text input label"
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @readOnly={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          {{! eslint-disable-next-line ember/template-no-deprecated -- as Carbon React's light variant }}
          <TextInput @labelText="Text input label" @light={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @size="sm" />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @size="lg" />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('helper-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @helperText="Helper text" />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'helper-text',
        this.element.firstElementChild,
      );
    });

    test('counter', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput
            @labelText="Text input label"
            @enableCounter={{true}}
            @maxCount={{100}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'counter',
        this.element.firstElementChild,
      );
    });

    test('size-xs', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @size="xs" />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'size-xs',
        this.element.firstElementChild,
      );
    });

    test('inline', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput @labelText="Text input label" @inline={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'inline',
        this.element.firstElementChild,
      );
    });

    test('inline-size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput
            @labelText="Text input label"
            @inline={{true}}
            @size="sm"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'inline-size-sm',
        this.element.firstElementChild,
      );
    });

    test('inline-helper-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput
            @labelText="Text input label"
            @inline={{true}}
            @helperText="Helper text"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'inline-helper-text',
        this.element.firstElementChild,
      );
    });

    test('inline-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextInput
            @labelText="Text input label"
            @inline={{true}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textInputFixture,
        'inline-invalid',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, textInputFixture, [
        'default',
        'with-value',
        'disabled',
        'invalid',
        'warn',
        'read-only',
        'light',
        'size-sm',
        'size-lg',
        'helper-text',
        'counter',
        'size-xs',
        'inline',
        'inline-size-sm',
        'inline-helper-text',
        'inline-invalid',
      ]);
    });
  });

  module('Breadcrumb', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Breadcrumb as |BreadcrumbItem|>
            <BreadcrumbItem @href="#a">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="#b">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
          </Breadcrumb>
        </template>,
      );
      assertDomParity(
        assert,
        breadcrumbFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('no-trailing-slash', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Breadcrumb @noTrailingSlash={{true}} as |BreadcrumbItem|>
            <BreadcrumbItem @href="#a">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="#b">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
          </Breadcrumb>
        </template>,
      );
      assertDomParity(
        assert,
        breadcrumbFixture,
        'no-trailing-slash',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Breadcrumb @size="sm" as |BreadcrumbItem|>
            <BreadcrumbItem @href="#a">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="#b">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
          </Breadcrumb>
        </template>,
      );
      assertDomParity(
        assert,
        breadcrumbFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('aria-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Breadcrumb aria-label="Breadcrumb container" as |BreadcrumbItem|>
            <BreadcrumbItem @href="#a">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="#b">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
          </Breadcrumb>
        </template>,
      );
      assertDomParity(
        assert,
        breadcrumbFixture,
        'aria-label',
        this.element.firstElementChild,
      );
    });

    test('aria-current-page', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Breadcrumb as |BreadcrumbItem|>
            <BreadcrumbItem @href="#a">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem @href="#b" @ariaCurrent="page">Breadcrumb 2</BreadcrumbItem>
            <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
          </Breadcrumb>
        </template>,
      );
      assertDomParity(
        assert,
        breadcrumbFixture,
        'aria-current-page',
        this.element.firstElementChild,
      );
    });

    test('custom-link', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Breadcrumb as |BreadcrumbItem|>
            <BreadcrumbItem @href="#a">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem as |item|>
              <a
                href="#b"
                class={{item.class}}
                aria-current={{item.ariaCurrent}}
              >Breadcrumb 2</a>
            </BreadcrumbItem>
            <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
          </Breadcrumb>
        </template>,
      );
      assertDomParity(
        assert,
        breadcrumbFixture,
        'custom-link',
        this.element.firstElementChild,
      );
    });

    test('overflow-menu', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Breadcrumb as |BreadcrumbItem|>
            <BreadcrumbItem @href="#a">Breadcrumb 1</BreadcrumbItem>
            <BreadcrumbItem as |item|>
              <item.OverflowMenu
                @align="bottom"
                @ariaLabel="Overflow menu in a breadcrumb"
                as |OverflowMenuItem|
              >
                <OverflowMenuItem @itemText="Breadcrumb 2" />
                <OverflowMenuItem @itemText="Breadcrumb 2b" />
              </item.OverflowMenu>
            </BreadcrumbItem>
            <BreadcrumbItem @isCurrentPage={{true}}>Breadcrumb 3</BreadcrumbItem>
          </Breadcrumb>
        </template>,
      );
      assertDomParity(
        assert,
        breadcrumbFixture,
        'overflow-menu',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, breadcrumbFixture, [
        'default',
        'no-trailing-slash',
        'size-sm',
        'aria-label',
        'aria-current-page',
        'custom-link',
        'overflow-menu',
      ]);
    });
  });

  module('Select', function () {
    // The props dom-parity/lib/components.mjs renders each variant with.
    const variants: Record<string, SelectSignature['Args']> = {
      default: {},
      'default-value': { defaultValue: 'option-2' },
      disabled: { disabled: true },
      invalid: { invalid: true, invalidText: 'Invalid selection' },
      warn: { warn: true, warnText: 'Warning message' },
      'read-only': { readOnly: true },
      'size-sm': { size: 'sm' },
      'size-lg': { size: 'lg' },
      'helper-text': { helperText: 'Helper text' },
      'hide-label': { hideLabel: true },
      'no-label': { noLabel: true },
      inline: { inline: true, helperText: 'Helper text' },
      'inline-invalid': {
        inline: true,
        invalid: true,
        invalidText: 'Invalid selection',
      },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Select
              @labelText="Select label"
              @defaultValue={{props.defaultValue}}
              @disabled={{props.disabled}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @readOnly={{props.readOnly}}
              @size={{props.size}}
              @helperText={{props.helperText}}
              @hideLabel={{props.hideLabel}}
              @noLabel={{props.noLabel}}
              @inline={{props.inline}}
              as |SelectItem|
            >
              <SelectItem @value="option-1" @text="Option 1" />
              <SelectItem @value="option-2" @text="Option 2" />
            </Select>
          </template>,
        );
        assertDomParity(
          assert,
          selectFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, selectFixture, Object.keys(variants));
    });
  });

  module('Pagination', function () {
    // The props dom-parity/lib/components.mjs renders each variant with.
    const sizes = [10, 20, 30];
    const variants: Record<string, PaginationSignature['Args']> = {
      default: { totalItems: 103, pageSizes: sizes },
      'no-page-sizes': { totalItems: 103 },
      'page-2': { totalItems: 103, pageSizes: sizes, page: 2 },
      'last-page': { totalItems: 103, pageSizes: sizes, page: 11 },
      'page-size-20': { totalItems: 103, pageSizes: sizes, pageSize: 20 },
      'custom-page-sizes': {
        totalItems: 103,
        pageSizes: [
          { text: 'Ten', value: 10 },
          { text: 'Twenty', value: 20 },
        ],
      },
      'pages-unknown': { pageSizes: sizes, pagesUnknown: true, page: 2 },
      'is-last-page': {
        pageSizes: sizes,
        pagesUnknown: true,
        isLastPage: true,
      },
      'no-items': { totalItems: 0 },
      disabled: { totalItems: 103, pageSizes: sizes, disabled: true },
      'page-input-disabled': {
        totalItems: 103,
        pageSizes: sizes,
        pageInputDisabled: true,
      },
      'page-size-input-disabled': {
        totalItems: 103,
        pageSizes: sizes,
        pageSizeInputDisabled: true,
      },
      'size-sm': { totalItems: 103, pageSizes: sizes, size: 'sm' },
      'size-lg': { totalItems: 103, pageSizes: sizes, size: 'lg' },
      'custom-texts': {
        totalItems: 103,
        pageSizes: sizes,
        backwardText: 'Back',
        forwardText: 'Forward',
        itemsPerPageText: 'Rows:',
      },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Pagination
              @id="pagination-1"
              @totalItems={{props.totalItems}}
              @pageSizes={{props.pageSizes}}
              @page={{props.page}}
              @pageSize={{props.pageSize}}
              @pagesUnknown={{props.pagesUnknown}}
              @isLastPage={{props.isLastPage}}
              @disabled={{props.disabled}}
              @pageInputDisabled={{props.pageInputDisabled}}
              @pageSizeInputDisabled={{props.pageSizeInputDisabled}}
              @size={{props.size}}
              @backwardText={{props.backwardText}}
              @forwardText={{props.forwardText}}
              @itemsPerPageText={{props.itemsPerPageText}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          paginationFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, paginationFixture, Object.keys(variants));
    });
  });

  module('Modal', function () {
    // The props dom-parity/lib/components.mjs renders each variant with.
    const variants: Record<string, ModalSignature['Args']> = {
      default: { primaryButtonText: 'Add', secondaryButtonText: 'Cancel' },
      label: { modalLabel: 'Account resources', primaryButtonText: 'Add' },
      passive: { passiveModal: true },
      danger: {
        danger: true,
        primaryButtonText: 'Delete',
        secondaryButtonText: 'Cancel',
      },
      'size-sm': { size: 'sm', primaryButtonText: 'Add' },
      'full-width': { isFullWidth: true, primaryButtonText: 'Add' },
      scrolling: { hasScrollingContent: true, primaryButtonText: 'Add' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Modal
              @open={{true}}
              @modalHeading="Add a custom domain"
              @modalLabel={{props.modalLabel}}
              @primaryButtonText={{props.primaryButtonText}}
              @secondaryButtonText={{props.secondaryButtonText}}
              @passiveModal={{props.passiveModal}}
              @danger={{props.danger}}
              @size={{props.size}}
              @isFullWidth={{props.isFullWidth}}
              @hasScrollingContent={{props.hasScrollingContent}}
            >
              <p>Content</p>
            </Modal>
          </template>,
        );
        assertDomParity(
          assert,
          modalFixture,
          variant,
          document.querySelector('.cds--modal-container'),
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, modalFixture, Object.keys(variants));
    });
  });

  module('ComposedModal', function () {
    // The props dom-parity/lib/components.mjs renders each variant with: the
    // modal's, and its parts'. A `footer` of `null` leaves it out.
    type Variant = {
      danger?: boolean;
      size?: 'sm';
      isFullWidth?: boolean;
      title?: { only: true };
      body?: { hasForm?: boolean; hasScrollingContent?: boolean };
      footer?: {
        primaryButtonText?: string;
        secondaryButtons?: ModalSecondaryButton[];
      } | null;
    };
    const variants: Record<string, Variant> = {
      default: {},
      'title-only': { title: { only: true } },
      passive: { footer: null },
      danger: { danger: true, footer: { primaryButtonText: 'Delete' } },
      'three-buttons': {
        footer: {
          secondaryButtons: [
            { buttonText: 'Keep both' },
            { buttonText: 'Cancel' },
          ],
        },
      },
      'size-sm': { size: 'sm' },
      'full-width': { isFullWidth: true },
      form: { body: { hasForm: true } },
      scrolling: { body: { hasScrollingContent: true } },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const label = props.title ? undefined : 'Account resources';

        await render(
          <template>
            <ComposedModal
              @open={{true}}
              @danger={{props.danger}}
              @size={{props.size}}
              @isFullWidth={{props.isFullWidth}}
              as |ModalHeader ModalBody ModalFooter|
            ><ModalHeader
                @label={{label}}
                @title="Add a custom domain"
              /><ModalBody
                @hasForm={{props.body.hasForm}}
                @hasScrollingContent={{props.body.hasScrollingContent}}
              ><p>Content</p></ModalBody>{{#unless
                (eq props.footer null)
              }}<ModalFooter
                  @primaryButtonText={{if
                    props.footer.primaryButtonText
                    props.footer.primaryButtonText
                    "Add"
                  }}
                  @secondaryButtonText="Cancel"
                  @secondaryButtons={{props.footer.secondaryButtons}}
                />{{/unless}}</ComposedModal>
          </template>,
        );
        assertDomParity(
          assert,
          composedModalFixture,
          variant,
          document.querySelector('.cds--modal-container'),
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, composedModalFixture, Object.keys(variants));
    });
  });

  module('Tearsheet', function () {
    // The props dom-parity/lib/components.mjs renders each variant with: the
    // tearsheet's, and its parts'.
    type Variant = {
      variant?: 'wide' | 'narrow';
      class?: string;
      containerClassName?: string;
      ariaLabel?: string;
      keepMounted?: boolean;
      header?: { hideCloseButton?: boolean; closeIconDescription?: string };
      content?: {
        description?: null;
        label?: null;
        titleEnd?: boolean;
      };
      influencer?: { isFlush?: boolean };
      flush?: boolean;
      headerActions?: number;
      navigationBar?: boolean;
      decorator?: boolean;
      footer?: 'custom' | 'none' | { buttonSize: 'lg' };
      v12?: boolean;
    };
    const variants: Record<string, Variant> = {
      default: {},
      narrow: { variant: 'narrow' },
      'class-name': {
        class: 'custom-class',
        containerClassName: 'custom-container',
      },
      'aria-label': { ariaLabel: 'Customer data' },
      'hide-close-button': { header: { hideCloseButton: true } },
      'close-icon-description': { header: { closeIconDescription: 'Dismiss' } },
      'no-description': { content: { description: null } },
      'no-label': { content: { label: null } },
      'title-end': { content: { titleEnd: true } },
      'header-actions': { headerActions: 2 },
      'navigation-bar': { navigationBar: true },
      'ai-label': { decorator: true },
      influencer: { influencer: {} },
      flush: { influencer: { isFlush: true }, flush: true },
      'custom-footer': { footer: 'custom' },
      'footer-button-size': { footer: { buttonSize: 'lg' } },
      passive: { footer: 'none' },
      'keep-mounted': { keepMounted: true },
      'v12-release': { v12: true, decorator: true },
    };
    const actionCount = (count = 0) =>
      Array.from({ length: count }, (_, i) => i + 1);
    const footerActions = [
      { kind: 'ghost' as const, label: 'Cancel' },
      { kind: 'secondary' as const, label: 'Back' },
      { kind: 'primary' as const, label: 'Submit' },
    ];

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        if (props.v12) {
          this.owner
            .lookup('service:carbon.feature-flags')
            .enable('enable-v12-release');
        }

        const description =
          props.content?.description === null
            ? undefined
            : 'A description of the flow.';
        const label =
          props.content?.label === null ? undefined : 'Customer data';
        const footer = props.footer;

        await render(
          <template>
            <Tearsheet
              class={{props.class}}
              @open={{true}}
              @variant={{props.variant}}
              @containerClassName={{props.containerClassName}}
              @ariaLabel={{props.ariaLabel}}
              @keepMounted={{props.keepMounted}}
            >
              <:header as |Header|>
                <Header
                  @hideCloseButton={{props.header.hideCloseButton}}
                  @closeIconDescription={{props.header.closeIconDescription}}
                  as |HeaderContent NavigationBar|
                >
                  {{#if (and props.headerActions props.decorator)}}
                    <HeaderContent
                      @label={{label}}
                      @title="Title of the tearsheet"
                      @description={{description}}
                    >
                      <:headerActions as |HeaderActions|>
                        <HeaderActions as |HeaderActionItem|>
                          {{#each
                            (actionCount props.headerActions)
                            as |number|
                          }}
                            <HeaderActionItem
                              @overflowItemLabel="Action {{number}}"
                            ><Button @kind="tertiary" @size="sm">Action
                                {{number}}</Button></HeaderActionItem>
                          {{/each}}
                        </HeaderActions>
                      </:headerActions>
                      <:decorator as |AILabel|><AILabel as |AI|><AI.Content>AI
                            explained</AI.Content></AILabel></:decorator>
                    </HeaderContent>
                  {{else if props.headerActions}}
                    <HeaderContent
                      @label={{label}}
                      @title="Title of the tearsheet"
                      @description={{description}}
                    >
                      <:headerActions as |HeaderActions|>
                        <HeaderActions as |HeaderActionItem|>
                          {{#each
                            (actionCount props.headerActions)
                            as |number|
                          }}
                            <HeaderActionItem
                              @overflowItemLabel="Action {{number}}"
                            ><Button @kind="tertiary" @size="sm">Action
                                {{number}}</Button></HeaderActionItem>
                          {{/each}}
                        </HeaderActions>
                      </:headerActions>
                    </HeaderContent>
                  {{else if props.decorator}}
                    <HeaderContent
                      @label={{label}}
                      @title="Title of the tearsheet"
                      @description={{description}}
                    >
                      <:decorator as |AILabel|><AILabel as |AI|><AI.Content>AI
                            explained</AI.Content></AILabel></:decorator>
                    </HeaderContent>
                  {{else if props.content.titleEnd}}
                    <HeaderContent
                      @label={{label}}
                      @title="Title of the tearsheet"
                      @description={{description}}
                    >
                      <:titleStart>Start</:titleStart>
                      <:titleEnd>End</:titleEnd>
                    </HeaderContent>
                  {{else}}
                    <HeaderContent
                      @label={{label}}
                      @title="Title of the tearsheet"
                      @description={{description}}
                    />
                  {{/if}}
                  {{#if props.navigationBar}}
                    <NavigationBar>
                      <:default><p>Navigation</p></:default>
                      <:scroller as |ScrollButton|><ScrollButton /></:scroller>
                    </NavigationBar>
                  {{/if}}
                </Header>
              </:header>
              <:influencer as |Influencer|>
                {{#if props.influencer}}
                  <Influencer @isFlush={{props.influencer.isFlush}}><p
                    >Influencer</p></Influencer>
                {{/if}}
              </:influencer>
              <:body as |Body|>
                <Body as |MainContent SummaryContent|>
                  <MainContent @isFlush={{props.flush}}><p>Main content</p></MainContent>
                  <SummaryContent @isFlush={{props.flush}}><p
                    >Summary</p></SummaryContent>
                </Body>
              </:body>
              <:footer as |Footer|>
                {{#unless (eq footer "none")}}
                  {{#if (eq footer "custom")}}
                    <Footer><Button @size="2xl">Save</Button></Footer>
                  {{else}}
                    <Footer
                      @actions={{footerActions}}
                      @buttonSize={{footer.buttonSize}}
                    />
                  {{/if}}
                {{/unless}}
              </:footer>
            </Tearsheet>
          </template>,
        );

        // What it measures once the dialog is shown, such as the header
        // actions that overflow, settles in the next frames.
        await waitForAnimationFrame();

        assertDomParity(
          assert,
          tearsheetFixture,
          variant,
          document.querySelector('.cds--tearsheet'),
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tearsheetFixture, Object.keys(variants));
    });
  });

  module('Dialog', function () {
    // The props dom-parity/lib/components.mjs renders each variant with: the
    // dialog's, and its parts'. A `header` or `footer` of `null` leaves it out.
    type Variant = {
      open?: boolean;
      modal?: boolean;
      role?: 'alertdialog';
      ariaLabel?: string;
      ariaLabelledby?: string;
      ariaDescribedby?: string;
      className?: string;
      header?: {
        subtitle?: null;
        subtitleId?: string;
        titleId?: string;
      } | null;
      body?: { hasScrollingContent?: boolean; className?: string };
      footer?: {
        custom?: boolean;
        danger?: boolean;
        dangerDescription?: string;
        loadingStatus?: 'active' | 'finished' | 'error';
        loadingDescription?: string;
        loadingIconDescription?: string;
        primaryButtonDisabled?: boolean;
        primaryButtonText?: string;
        secondaryButtonText?: string;
        secondaryButtons?: { buttonText: string; onClick: () => void }[];
      } | null;
    };
    const variants: Record<string, Variant> = {
      closed: { open: false },
      'non-modal': {},
      modal: { modal: true },
      alertdialog: { role: 'alertdialog' },
      'aria-label': { ariaLabel: 'Settings' },
      'aria-labelledby': { ariaLabelledby: 'external-heading' },
      'aria-describedby': { ariaDescribedby: 'external-text' },
      'class-name': { className: 'custom-class' },
      'title-only': { header: { subtitle: null } },
      'custom-ids': {
        header: { subtitleId: 'custom-subtitle', titleId: 'custom-title' },
      },
      'no-header': { header: null },
      scrolling: { body: { hasScrollingContent: true } },
      'scrolling-with-aria-label': {
        ariaLabel: 'Settings',
        body: { hasScrollingContent: true, className: 'custom-body' },
      },
      passive: { footer: null },
      'footer-text': {
        footer: { primaryButtonText: 'Add', secondaryButtonText: 'Back' },
      },
      'footer-no-secondary': { footer: { secondaryButtonText: '' } },
      'footer-secondary-buttons': {
        footer: {
          secondaryButtons: [
            { buttonText: 'Keep both', onClick: noop },
            { buttonText: 'Cancel', onClick: noop },
          ],
        },
      },
      'footer-primary-disabled': { footer: { primaryButtonDisabled: true } },
      'footer-danger': {
        footer: { danger: true, primaryButtonText: 'Delete' },
      },
      'footer-danger-description': {
        footer: {
          danger: true,
          primaryButtonText: 'Delete',
          dangerDescription: 'Deletes the domain',
        },
      },
      'footer-loading-active': {
        footer: {
          loadingStatus: 'active',
          loadingDescription: 'Saving',
          loadingIconDescription: 'Saving icon',
        },
      },
      'footer-loading-finished': {
        footer: { loadingStatus: 'finished', loadingDescription: 'Saved' },
      },
      'footer-loading-error': {
        footer: { loadingStatus: 'error', loadingDescription: 'Failed' },
      },
      'footer-custom': { footer: { custom: true } },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const open = props.open ?? true;

        await render(
          <template>
            <Dialog
              @open={{open}}
              @modal={{props.modal}}
              role={{props.role}}
              aria-label={{props.ariaLabel}}
              aria-labelledby={{props.ariaLabelledby}}
              aria-describedby={{props.ariaDescribedby}}
              class={{props.className}}
              as |D|
            >
              {{#unless (eq props.header null)}}
                <D.Header>
                  {{#unless (eq props.header.subtitle null)}}
                    <D.Subtitle @id={{props.header.subtitleId}}>Configure dialog
                      settings</D.Subtitle>
                  {{/unless}}
                  <D.Title @id={{props.header.titleId}}>Add a custom domain</D.Title>
                  <D.Controls><D.CloseButton /></D.Controls>
                </D.Header>
              {{/unless}}
              <D.Body
                @hasScrollingContent={{props.body.hasScrollingContent}}
                class={{props.body.className}}
              ><p>Content</p></D.Body>
              {{#unless (eq props.footer null)}}
                {{#if props.footer.custom}}
                  <D.Footer><button type="button">Custom action</button></D.Footer>
                {{else}}
                  <D.Footer
                    @danger={{props.footer.danger}}
                    @dangerDescription={{props.footer.dangerDescription}}
                    @loadingStatus={{props.footer.loadingStatus}}
                    @loadingDescription={{props.footer.loadingDescription}}
                    @loadingIconDescription={{props.footer.loadingIconDescription}}
                    @primaryButtonDisabled={{props.footer.primaryButtonDisabled}}
                    @primaryButtonText={{props.footer.primaryButtonText}}
                    @secondaryButtonText={{props.footer.secondaryButtonText}}
                    @secondaryButtons={{props.footer.secondaryButtons}}
                  />
                {{/if}}
              {{/unless}}
            </Dialog>
          </template>,
        );
        await blurFocusedElement();
        assertDomParity(
          assert,
          dialogFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, dialogFixture, Object.keys(variants));
    });
  });

  module('OverflowMenu', function () {
    // The props dom-parity/lib/components.mjs renders each variant with;
    // `trigger` variants compare the button and `menu` ones the open menu,
    // with ids canonicalized over the whole render, as the fixture does.
    const variants: Record<
      string,
      OverflowMenuSignature['Args'] & { root?: 'trigger' | 'menu' }
    > = {
      default: {},
      trigger: { root: 'trigger' },
      'trigger-size-sm': { size: 'sm', root: 'trigger' },
      'trigger-size-lg': { size: 'lg', root: 'trigger' },
      'trigger-icon-description': {
        iconDescription: 'Settings',
        root: 'trigger',
      },
      'trigger-icon-class': { iconClass: 'custom-icon', root: 'trigger' },
      'trigger-disabled': { disabled: true, root: 'trigger' },
      'trigger-open': { open: true, root: 'trigger' },
      open: { open: true, root: 'menu' },
      'open-flipped': { open: true, flipped: true, root: 'menu' },
      'open-top': { open: true, direction: 'top', root: 'menu' },
      'open-size-sm': { open: true, size: 'sm', root: 'menu' },
      'open-menu-options-class': {
        open: true,
        menuOptionsClass: 'custom-menu',
        root: 'menu',
      },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <OverflowMenu
              @ariaLabel="Overflow menu"
              @direction={{props.direction}}
              @disabled={{props.disabled}}
              @flipped={{props.flipped}}
              @iconClass={{props.iconClass}}
              @iconDescription={{props.iconDescription}}
              @menuOptionsClass={{props.menuOptionsClass}}
              @open={{props.open}}
              @size={{props.size}}
              as |Item|
            >
              <Item @itemText="Stop app" />
              <Item
                @itemText="Delete app"
                @isDelete={{true}}
                @hasDivider={{true}}
              />
            </OverflowMenu>
          </template>,
        );
        const root = {
          trigger: 'button.cds--overflow-menu',
          menu: '.cds--overflow-menu-options',
        };

        assertDomParity(
          assert,
          overflowMenuFixture,
          variant,
          props.root
            ? document.querySelector(root[props.root])
            : this.element.firstElementChild,
          props.root ? (this.element as Element) : undefined,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, overflowMenuFixture, Object.keys(variants));
    });
  });

  module('Menu', function () {
    // `items` is the kind of items in the menu, as in dom-parity/lib/components.mjs.
    const variants: Record<
      string,
      Partial<MenuSignature['Args']> & { items?: string }
    > = {
      default: {},
      'size-xs': { size: 'xs' },
      'size-lg': { size: 'lg' },
      border: { border: true },
      'background-token': { backgroundToken: 'background' },
      icons: { items: 'icons' },
      group: { items: 'group' },
      selectable: { items: 'selectable' },
      'radio-group': { items: 'radio-group' },
      submenu: { items: 'submenu' },
    };
    const alignments = ['Left', 'Right'];

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const items = props.items ?? 'items';

        await render(
          <template>
            <Menu
              @backgroundToken={{props.backgroundToken}}
              @border={{props.border}}
              @label="Menu"
              @open={{true}}
              @size={{props.size}}
              as |MenuItem MenuItemSelectable MenuItemRadioGroup|
            >
              {{#if (eq items "items")}}
                <MenuItem @label="Cut" />
                <MenuItemDivider />
                <MenuItem @label="Paste" @disabled={{true}} />
                <MenuItem @label="Delete" @kind="danger" @shortcut="⌫" />
              {{else if (eq items "icons")}}
                <MenuItem @label="Add" @renderIcon={{Add}} />
                <MenuItem @label="Paste" />
              {{else if (eq items "group")}}
                <MenuItemGroup @label="Clipboard">
                  <MenuItem @label="Cut" />
                </MenuItemGroup>
              {{else if (eq items "selectable")}}
                <MenuItemSelectable @label="Bold" @defaultSelected={{true}} />
                <MenuItemSelectable @label="Italic" />
              {{else if (eq items "radio-group")}}
                <MenuItemRadioGroup
                  @label="Alignment"
                  @items={{alignments}}
                  @defaultSelectedItem="Right"
                />
              {{else}}
                <MenuItem @label="Share with" as |SubmenuItem|>
                  <SubmenuItem @label="Everyone" />
                </MenuItem>
              {{/if}}
            </Menu>
          </template>,
        );
        // It's placed and shown a frame later.
        await waitForAnimationFrame();
        await settled();
        assertDomParity(
          assert,
          menuFixture,
          variant,
          document.querySelector('.cds--menu'),
          document.body,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, menuFixture, Object.keys(variants));
    });
  });

  module('TextArea', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template><TextArea @labelText="Text area label" /></template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('with-value', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea @labelText="Text area label" @value="Hello" />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'with-value',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea @labelText="Text area label" @disabled={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea
            @labelText="Text area label"
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea
            @labelText="Text area label"
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea @labelText="Text area label" @readOnly={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          {{! eslint-disable-next-line ember/template-no-deprecated -- as Carbon React's light variant }}
          <TextArea @labelText="Text area label" @light={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('helper-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea @labelText="Text area label" @helperText="Helper text" />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'helper-text',
        this.element.firstElementChild,
      );
    });

    test('counter', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea
            @labelText="Text area label"
            @enableCounter={{true}}
            @maxCount={{100}}
            @helperText="Helper text"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'counter',
        this.element.firstElementChild,
      );
    });

    test('counter-words', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TextArea
            @labelText="Text area label"
            @enableCounter={{true}}
            @maxCount={{100}}
            @counterMode="word"
          />
        </template>,
      );
      assertDomParity(
        assert,
        textAreaFixture,
        'counter-words',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, textAreaFixture, [
        'default',
        'with-value',
        'disabled',
        'invalid',
        'warn',
        'read-only',
        'light',
        'helper-text',
        'counter',
        'counter-words',
      ]);
    });
  });

  module('PasswordInput', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template><PasswordInput @labelText="Password label" /></template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput @labelText="Password label" @disabled={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput
            @labelText="Password label"
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput
            @labelText="Password label"
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput @labelText="Password label" @readOnly={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput @labelText="Password label" @size="sm" />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('inline', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput @labelText="Password label" @inline={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'inline',
        this.element.firstElementChild,
      );
    });

    test('inline-helper-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput
            @labelText="Password label"
            @inline={{true}}
            @helperText="Helper text"
          />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'inline-helper-text',
        this.element.firstElementChild,
      );
    });

    test('inline-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PasswordInput
            @labelText="Password label"
            @inline={{true}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        passwordInputFixture,
        'inline-invalid',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, passwordInputFixture, [
        'default',
        'disabled',
        'invalid',
        'warn',
        'read-only',
        'size-sm',
        'inline',
        'inline-helper-text',
        'inline-invalid',
      ]);
    });
  });

  module('NumberInput', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><NumberInput @label="Number label" /></template>);
      assertDomParity(
        assert,
        numberInputFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('v12-release', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      await render(<template><NumberInput @label="Number label" /></template>);
      assertDomParity(
        assert,
        numberInputFixture,
        'v12-release',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NumberInput @label="Number label" @disabled={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NumberInput
            @label="Number label"
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NumberInput
            @label="Number label"
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NumberInput @label="Number label" @readOnly={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          {{! eslint-disable-next-line ember/template-no-deprecated -- as Carbon React's light variant }}
          <NumberInput @label="Number label" @light={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('hide-steppers', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NumberInput @label="Number label" @hideSteppers={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'hide-steppers',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template><NumberInput @label="Number label" @size="sm" /></template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NumberInput
            @label="Number label"
            @type="text"
            @locale="de-DE"
            @defaultValue={{1234.5}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'text',
        this.element.firstElementChild,
      );
    });

    test('text-empty', async function (this: RenderingTestContext, assert) {
      await render(
        <template><NumberInput @label="Number label" @type="text" /></template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'text-empty',
        this.element.firstElementChild,
      );
    });

    test('text-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NumberInput
            @label="Number label"
            @type="text"
            @defaultValue={{5}}
            @min={{10}}
            @invalidText="Number is not valid"
          />
        </template>,
      );
      assertDomParity(
        assert,
        numberInputFixture,
        'text-invalid',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, numberInputFixture, [
        'default',
        'v12-release',
        'disabled',
        'invalid',
        'warn',
        'read-only',
        'light',
        'hide-steppers',
        'size-sm',
        'text',
        'text-empty',
        'text-invalid',
      ]);
    });
  });

  module('FluidTextInput', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidTextInput @labelText="Fluid text input label" />
        </template>,
      );
      assertDomParity(
        assert,
        fluidTextInputFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidTextInput
            @labelText="Fluid text input label"
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidTextInputFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidTextInput
            @labelText="Fluid text input label"
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidTextInputFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidTextInput
            @labelText="Fluid text input label"
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidTextInputFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidTextInput
            @labelText="Fluid text input label"
            @readOnly={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidTextInputFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('password', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidTextInput
            @labelText="Fluid password label"
            @isPassword={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidTextInputFixture,
        'password',
        this.element.firstElementChild,
      );
    });

    test('password-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidTextInput
            @labelText="Fluid password label"
            @isPassword={{true}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidTextInputFixture,
        'password-invalid',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidTextInputFixture, [
        'default',
        'disabled',
        'invalid',
        'warn',
        'read-only',
        'password',
        'password-invalid',
      ]);
    });
  });

  module('Search', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><Search @labelText="Search label" /></template>);
      assertDomParity(
        assert,
        searchFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('with-value', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Search @labelText="Search label" @value="Search term" />
        </template>,
      );
      assertDomParity(
        assert,
        searchFixture,
        'with-value',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Search @labelText="Search label" @disabled={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        searchFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          {{! eslint-disable-next-line ember/template-no-deprecated -- as Carbon React's light variant }}
          <Search @labelText="Search label" @light={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        searchFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template><Search @labelText="Search label" @size="sm" /></template>,
      );
      assertDomParity(
        assert,
        searchFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template><Search @labelText="Search label" @size="lg" /></template>,
      );
      assertDomParity(
        assert,
        searchFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, searchFixture, [
        'default',
        'with-value',
        'disabled',
        'light',
        'size-sm',
        'size-lg',
      ]);
    });
  });

  module('FluidSearch', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidSearch @id="fluid-search-1" @labelText="Fluid search label" />
        </template>,
      );
      assertDomParity(
        assert,
        fluidSearchFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('with-value', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidSearch
            @id="fluid-search-1"
            @labelText="Fluid search label"
            @value="Search term"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidSearchFixture,
        'with-value',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidSearch
            @id="fluid-search-1"
            @labelText="Fluid search label"
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidSearchFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidSearchFixture, [
        'default',
        'with-value',
        'disabled',
      ]);
    });
  });

  module('FluidSearchSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidSearchSkeleton /></template>);
      assertDomParity(
        assert,
        fluidSearchSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidSearchSkeletonFixture, ['default']);
    });
  });

  module('FluidSelect', function () {
    const variants: Record<string, FluidSelectSignature['Args']> = {
      default: {},
      disabled: { disabled: true },
      invalid: { invalid: true, invalidText: 'Invalid selection' },
      warn: { warn: true, warnText: 'Warning message' },
      'read-only': { readOnly: true },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <FluidSelect
              @id="fluid-select-1"
              @labelText="Fluid select label"
              @disabled={{props.disabled}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @readOnly={{props.readOnly}}
              as |SelectItem|
            >
              <SelectItem @value="option-1" @text="Option 1" />
              <SelectItem @value="option-2" @text="Option 2" />
            </FluidSelect>
          </template>,
        );
        assertDomParity(
          assert,
          fluidSelectFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidSelectFixture, Object.keys(variants));
    });
  });

  module('FluidTextArea', function () {
    const variants: Record<string, FluidTextAreaSignature['Args']> = {
      default: {},
      disabled: { disabled: true },
      invalid: { invalid: true, invalidText: 'Invalid value' },
      warn: { warn: true, warnText: 'Warning message' },
      'read-only': { readOnly: true },
      'helper-text': { helperText: 'Helper text' },
      'hide-label': { hideLabel: true },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <FluidTextArea
              @id="fluid-text-area-1"
              @labelText="Fluid text area label"
              @disabled={{props.disabled}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @readOnly={{props.readOnly}}
              @helperText={{props.helperText}}
              @hideLabel={{props.hideLabel}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          fluidTextAreaFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidTextAreaFixture, Object.keys(variants));
    });
  });

  module('FluidNumberInput', function () {
    const variants: Record<string, FluidNumberInputSignature['Args']> = {
      default: {},
      disabled: { disabled: true },
      invalid: { invalid: true, invalidText: 'Invalid value' },
      warn: { warn: true, warnText: 'Warning message' },
      'read-only': { readOnly: true },
      text: { type: 'text', locale: 'de-DE', defaultValue: 1234.5 },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <FluidNumberInput
              @id="fluid-number-input-1"
              @label="Fluid number label"
              @disabled={{props.disabled}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @readOnly={{props.readOnly}}
              @type={{props.type}}
              @locale={{props.locale}}
              @defaultValue={{props.defaultValue}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          fluidNumberInputFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(
        assert,
        fluidNumberInputFixture,
        Object.keys(variants),
      );
    });
  });

  module('FluidPasswordInput', function () {
    const variants: Record<string, FluidPasswordInputSignature['Args']> = {
      default: {},
      invalid: { invalid: true, invalidText: 'Invalid value' },
      warn: { warn: true, warnText: 'Warning message' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <FluidPasswordInput
              @id="fluid-password-input-1"
              @labelText="Fluid password label"
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          fluidPasswordInputFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(
        assert,
        fluidPasswordInputFixture,
        Object.keys(variants),
      );
    });
  });

  module('TimePicker', function () {
    const variants: Record<string, Partial<TimePickerSignature['Args']>> = {
      default: {},
      'size-sm': { size: 'sm' },
      'size-lg': { size: 'lg' },
      value: { defaultValue: '10:30' },
      'hide-label': { hideLabel: true },
      disabled: { disabled: true },
      'read-only': { readOnly: true },
      invalid: { invalid: true, invalidText: 'Invalid time' },
      warn: { warning: true, warningText: 'Warning message' },
      light: { light: true },
      'class-names': {
        className: 'custom-class',
        inputClassName: 'custom-input',
        pickerClassName: 'custom-picker',
      },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <TimePicker
              @className={{props.className}}
              @defaultValue={{props.defaultValue}}
              @disabled={{props.disabled}}
              @hideLabel={{props.hideLabel}}
              @id="time-picker-1"
              @inputClassName={{props.inputClassName}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @labelText="Time"
              {{! eslint-disable-next-line ember/template-no-deprecated -- as Carbon React's light variant }}
              @light={{props.light}}
              @pickerClassName={{props.pickerClassName}}
              @readOnly={{props.readOnly}}
              @size={{props.size}}
              @warning={{props.warning}}
              @warningText={{props.warningText}}
              as |TimePickerSelect|
            >
              <TimePickerSelect @id="time-picker-select-1" aria-label="Clock">
                <SelectItem @value="AM" @text="AM" />
                <SelectItem @value="PM" @text="PM" />
              </TimePickerSelect>
              <TimePickerSelect
                @className="custom-select"
                @id="time-picker-select-2"
                aria-label="Timezone"
              >
                <SelectItem @value="EST" @text="EST" />
              </TimePickerSelect>
            </TimePicker>
          </template>,
        );
        assertDomParity(
          assert,
          timePickerFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, timePickerFixture, Object.keys(variants));
    });
  });

  module('FluidTimePicker', function () {
    const variants: Record<
      string,
      FluidTimePickerSignature['Args'] & { selects?: number }
    > = {
      default: {},
      'one-select': { selects: 1 },
      disabled: { disabled: true },
      invalid: { invalid: true, invalidText: 'Invalid time' },
      warn: { warn: true, warnText: 'Warning message' },
      'read-only': { readOnly: true },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const twoSelects = props.selects !== 1;

        await render(
          <template>
            <FluidTimePicker
              @id="fluid-time-picker-1"
              @labelText="Time"
              @disabled={{props.disabled}}
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @readOnly={{props.readOnly}}
              as |FluidTimePickerSelect|
            >
              <FluidTimePickerSelect
                @id="fluid-time-picker-select-1"
                @labelText="Clock"
                as |SelectItem|
              >
                <SelectItem @value="am" @text="AM" />
                <SelectItem @value="pm" @text="PM" />
              </FluidTimePickerSelect>
              {{#if twoSelects}}
                <FluidTimePickerSelect
                  @id="fluid-time-picker-select-2"
                  @labelText="Timezone"
                  as |SelectItem|
                >
                  <SelectItem @value="EST" @text="EST" />
                </FluidTimePickerSelect>
              {{/if}}
            </FluidTimePicker>
          </template>,
        );
        assertDomParity(
          assert,
          fluidTimePickerFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidTimePickerFixture, Object.keys(variants));
    });
  });

  module('Fluid skeletons', function () {
    test('FluidSelectSkeleton', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidSelectSkeleton /></template>);
      assertDomParity(
        assert,
        fluidSelectSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
      assertFullCoverage(assert, fluidSelectSkeletonFixture, ['default']);
    });

    test('FluidTextAreaSkeleton', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidTextAreaSkeleton /></template>);
      assertDomParity(
        assert,
        fluidTextAreaSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
      assertFullCoverage(assert, fluidTextAreaSkeletonFixture, ['default']);
    });

    test('FluidNumberInputSkeleton', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidNumberInputSkeleton /></template>);
      assertDomParity(
        assert,
        fluidNumberInputSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
      assertFullCoverage(assert, fluidNumberInputSkeletonFixture, ['default']);
    });

    test('FluidTimePickerSkeleton', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidTimePickerSkeleton /></template>);
      assertDomParity(
        assert,
        fluidTimePickerSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
      await render(
        <template><FluidTimePickerSkeleton @isOnlyTwo={{true}} /></template>,
      );
      assertDomParity(
        assert,
        fluidTimePickerSkeletonFixture,
        'only-two',
        this.element.firstElementChild,
      );
      assertFullCoverage(assert, fluidTimePickerSkeletonFixture, [
        'default',
        'only-two',
      ]);
    });
  });

  module('FluidForm', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidForm as |form|>
            <form.TextInput @id="fluid-form-text-input" @labelText="Name" />
          </FluidForm>
        </template>,
      );
      assertDomParity(
        assert,
        fluidFormFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidFormFixture, ['default']);
    });
  });

  module('Dropdown', function () {
    const variants: Record<string, ListBoxCase> = {
      ...listBoxVariants,
      ...inlineListBoxVariants,
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const items = props.items ? listBoxObjects[props.items]! : listBoxItems;
        const selected = props.selected ? 'Option 2' : undefined;

        enableFlag(this, props.flag);
        await render(
          <template>
            <Dropdown
              @autoAlign={{props.autoAlign}}
              @direction={{props.direction}}
              @disabled={{props.disabled}}
              @helperText={{props.helperText}}
              @id="list-box-1"
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @items={{items}}
              @readOnly={{props.readOnly}}
              @size={{props.size}}
              @titleText="Label"
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @label="Choose an option"
              @hideLabel={{props.hideLabel}}
              @type={{props.type}}
              @initialSelectedItem={{selected}}
            />
          </template>,
        );

        if (props.open) {
          await click('.cds--list-box__field');
        }

        assertDomParity(
          assert,
          dropdownFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Dropdown
            @id="list-box-1"
            @items={{listBoxItems}}
            @titleText="Label"
            @label="Choose an option"
          >
            <:decorator as |AILabel|><AILabel /></:decorator>
          </Dropdown>
        </template>,
      );
      assertDomParity(
        assert,
        dropdownFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, dropdownFixture, [
        ...Object.keys(variants),
        'decorator',
      ]);
    });
  });

  module('ComboBox', function () {
    const variants: Record<string, ListBoxCase> = {
      ...listBoxVariants,
      typeahead: { typeahead: true },
      'class-name': { className: 'custom-class' },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const items = props.items ? listBoxObjects[props.items]! : listBoxItems;
        const selected = props.selected ? 'Option 2' : undefined;

        enableFlag(this, props.flag);
        await render(
          <template>
            <ComboBox
              @autoAlign={{props.autoAlign}}
              @direction={{props.direction}}
              @disabled={{props.disabled}}
              @helperText={{props.helperText}}
              @id="list-box-1"
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @items={{items}}
              @readOnly={{props.readOnly}}
              @size={{props.size}}
              @titleText="Label"
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              placeholder="Choose an option"
              @className={{props.className}}
              @typeahead={{props.typeahead}}
              @initialSelectedItem={{selected}}
            />
          </template>,
        );

        if (props.open) {
          await click('input');
        }

        assertDomParity(
          assert,
          comboBoxFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ComboBox
            @id="list-box-1"
            @items={{listBoxItems}}
            @titleText="Label"
            placeholder="Choose an option"
          >
            <:decorator as |AILabel|><AILabel /></:decorator>
          </ComboBox>
        </template>,
      );
      assertDomParity(
        assert,
        comboBoxFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, comboBoxFixture, [
        ...Object.keys(variants),
        'decorator',
      ]);
    });
  });

  module('MultiSelect', function () {
    const variants: Record<string, ListBoxCase> = multiSelectVariants;

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const items = props.items ? listBoxObjects[props.items]! : listBoxItems;
        const selected = props.selected ? ['Option 2'] : undefined;

        enableFlag(this, props.flag);
        await render(
          <template>
            <MultiSelect
              @autoAlign={{props.autoAlign}}
              @direction={{props.direction}}
              @disabled={{props.disabled}}
              @helperText={{props.helperText}}
              @id="list-box-1"
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @items={{items}}
              @readOnly={{props.readOnly}}
              @size={{props.size}}
              @titleText="Label"
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @label="Choose an option"
              @hideLabel={{props.hideLabel}}
              @type={{props.type}}
              @open={{props.open}}
              @useTitleInItem={{props.useTitleInItem}}
              @initialSelectedItems={{selected}}
            />
          </template>,
        );

        assertDomParity(
          assert,
          multiSelectFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <MultiSelect
            @id="list-box-1"
            @items={{listBoxItems}}
            @titleText="Label"
            @label="Choose an option"
          >
            <:decorator as |AILabel|><AILabel /></:decorator>
          </MultiSelect>
        </template>,
      );
      assertDomParity(
        assert,
        multiSelectFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, multiSelectFixture, [
        ...Object.keys(variants),
        'decorator',
      ]);
    });
  });

  module('FilterableMultiSelect', function () {
    const variants: Record<string, ListBoxCase> = multiSelectVariants;

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const items = props.items ? listBoxObjects[props.items]! : listBoxItems;
        const selected = props.selected ? ['Option 2'] : undefined;

        enableFlag(this, props.flag);
        await render(
          <template>
            <FilterableMultiSelect
              @autoAlign={{props.autoAlign}}
              @direction={{props.direction}}
              @disabled={{props.disabled}}
              @helperText={{props.helperText}}
              @id="list-box-1"
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @items={{items}}
              @readOnly={{props.readOnly}}
              @size={{props.size}}
              @titleText="Label"
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              @placeholder="Choose an option"
              @hideLabel={{props.hideLabel}}
              @type={{props.type}}
              @open={{props.open}}
              @useTitleInItem={{props.useTitleInItem}}
              @initialSelectedItems={{selected}}
            />
          </template>,
        );

        assertDomParity(
          assert,
          filterableMultiSelectFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FilterableMultiSelect
            @id="list-box-1"
            @items={{listBoxItems}}
            @titleText="Label"
            @placeholder="Choose an option"
          >
            <:decorator as |AILabel|><AILabel /></:decorator>
          </FilterableMultiSelect>
        </template>,
      );
      assertDomParity(
        assert,
        filterableMultiSelectFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, filterableMultiSelectFixture, [
        ...Object.keys(variants),
        'decorator',
      ]);
    });
  });

  module('FluidDropdown', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isCondensed={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'condensed',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @readOnly={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @initialSelectedItem="Option 2"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'selected',
        this.element.firstElementChild,
      );
    });

    test('floating-styles', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'floating-styles',
        this.element.firstElementChild,
      );
    });

    test('v12-autoalign', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-autoalign');
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'v12-autoalign',
        this.element.firstElementChild,
      );
    });

    test('selected-item', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDropdown
            @id="fluid-dropdown-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @initialSelectedItem="Option 2"
          >
            <:selectedItem as |item|><em>{{item}}</em></:selectedItem>
          </FluidDropdown>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDropdownFixture,
        'selected-item',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidDropdownFixture, [
        'default',
        'condensed',
        'invalid',
        'warn',
        'disabled',
        'read-only',
        'selected',
        'floating-styles',
        'v12-autoalign',
        'selected-item',
      ]);
    });
  });

  module('FluidDropdownSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidDropdownSkeleton /></template>);
      assertDomParity(
        assert,
        fluidDropdownSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidDropdownSkeletonFixture, ['default']);
    });
  });

  module('FluidComboBox', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
            @isCondensed={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'condensed',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
            @readOnly={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
            @initialSelectedItem="Option 2"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'selected',
        this.element.firstElementChild,
      );
    });

    test('floating-styles', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'floating-styles',
        this.element.firstElementChild,
      );
    });

    test('v12-autoalign', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-autoalign');
      await render(
        <template>
          <FluidComboBox
            @id="fluid-combo-box-1"
            @titleText="Label"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidComboBoxFixture,
        'v12-autoalign',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidComboBoxFixture, [
        'default',
        'condensed',
        'invalid',
        'warn',
        'disabled',
        'read-only',
        'selected',
        'floating-styles',
        'v12-autoalign',
      ]);
    });
  });

  module('FluidComboBoxSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidComboBoxSkeleton /></template>);
      assertDomParity(
        assert,
        fluidComboBoxSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidComboBoxSkeletonFixture, ['default']);
    });
  });

  module('FluidMultiSelect', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isCondensed={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'condensed',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @readOnly={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @initialSelectedItems={{listBoxSelection}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'selected',
        this.element.firstElementChild,
      );
    });

    test('filterable', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isFilterable={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'filterable',
        this.element.firstElementChild,
      );
    });

    test('filterable-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isFilterable={{true}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'filterable-invalid',
        this.element.firstElementChild,
      );
    });

    test('filterable-input-props', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isFilterable={{true}}
            @inputProps={{fluidInputProps}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'filterable-input-props',
        this.element.firstElementChild,
      );
    });

    test('filterable-selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isFilterable={{true}}
            @initialSelectedItems={{listBoxSelection}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'filterable-selected',
        this.element.firstElementChild,
      );
    });

    test('floating-styles', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'floating-styles',
        this.element.firstElementChild,
      );
    });

    test('v12-autoalign', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-autoalign');
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'v12-autoalign',
        this.element.firstElementChild,
      );
    });

    test('filterable-floating-styles', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-dynamic-floating-styles');
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isFilterable={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'filterable-floating-styles',
        this.element.firstElementChild,
      );
    });

    test('filterable-v12-autoalign', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-autoalign');
      await render(
        <template>
          <FluidMultiSelect
            @id="fluid-multi-select-1"
            @titleText="Label"
            @label="Choose an option"
            @items={{listBoxItems}}
            @isFilterable={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidMultiSelectFixture,
        'filterable-v12-autoalign',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidMultiSelectFixture, [
        'default',
        'condensed',
        'invalid',
        'warn',
        'disabled',
        'read-only',
        'selected',
        'floating-styles',
        'v12-autoalign',
        'filterable',
        'filterable-invalid',
        'filterable-input-props',
        'filterable-selected',
        'filterable-floating-styles',
        'filterable-v12-autoalign',
      ]);
    });
  });

  module('FluidMultiSelectSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidMultiSelectSkeleton /></template>);
      assertDomParity(
        assert,
        fluidMultiSelectSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidMultiSelectSkeletonFixture, ['default']);
    });
  });

  module('DatePicker', function () {
    const variants: Record<
      string,
      Pick<
        DatePickerSignature['Args'],
        'datePickerType' | 'light' | 'readOnly' | 'short' | 'value'
      > &
        Partial<DatePickerInputSignature['Args']>
    > = {
      simple: { datePickerType: 'simple' },
      single: {},
      range: { datePickerType: 'range' },
      'simple-short': { datePickerType: 'simple', short: true },
      'single-light': { light: true },
      'single-size-sm': { size: 'sm' },
      'single-size-lg': { size: 'lg' },
      'single-value': { value: '01/15/2024' },
      'single-helper-text': { helperText: 'Helper text' },
      'single-hide-label': { hideLabel: true },
      'single-invalid': { invalid: true, invalidText: 'Invalid date' },
      'single-warn': { warn: true, warnText: 'Warning message' },
      'single-disabled': { disabled: true },
      'single-read-only': { readOnly: true },
      'range-invalid': {
        datePickerType: 'range',
        invalid: true,
        invalidText: 'Invalid date',
      },
      'range-disabled': { datePickerType: 'range', disabled: true },
      'single-calendar': { value: '01/15/2024' },
      'range-calendar': {
        datePickerType: 'range',
        value: ['01/15/2024', '01/18/2024'],
      },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const type = props.datePickerType ?? 'single';
        const inputs =
          type === 'range'
            ? [
                { id: 'date-picker-start', label: 'Start date' },
                { id: 'date-picker-end', label: 'End date' },
              ]
            : [{ id: 'date-picker-1', label: 'Date Picker label' }];

        await render(
          <template>
            <DatePicker
              @datePickerType={{type}}
              {{! eslint-disable-next-line ember/template-no-deprecated -- as Carbon React's light variant }}
              @light={{props.light}}
              @readOnly={{props.readOnly}}
              @short={{props.short}}
              @value={{props.value}}
              as |Input|
            >
              {{#each inputs as |input|}}
                <Input
                  @disabled={{props.disabled}}
                  @helperText={{props.helperText}}
                  @hideLabel={{props.hideLabel}}
                  @id={{input.id}}
                  @invalid={{props.invalid}}
                  @invalidText={{props.invalidText}}
                  @labelText={{input.label}}
                  @size={{props.size}}
                  @warn={{props.warn}}
                  @warnText={{props.warnText}}
                  placeholder="mm/dd/yyyy"
                />
              {{/each}}
            </DatePicker>
          </template>,
        );

        const isCalendar = variant.endsWith('-calendar');

        if (isCalendar) {
          await click('input');
        }

        assertDomParity(
          assert,
          datePickerFixture,
          variant,
          isCalendar
            ? document.querySelector('.flatpickr-calendar')
            : this.element.firstElementChild,
        );
      });
    }

    test('single-decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DatePicker @datePickerType="single" as |Input|>
            <Input
              @id="date-picker-1"
              @labelText="Date Picker label"
              placeholder="mm/dd/yyyy"
            >
              <:decorator as |AILabel|><AILabel /></:decorator>
            </Input>
          </DatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        datePickerFixture,
        'single-decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, datePickerFixture, [
        ...Object.keys(variants),
        'single-decorator',
      ]);
    });
  });

  module('DatePickerInput', function () {
    const variants: Record<
      string,
      Partial<DatePickerInputSignature['Args']>
    > = {
      default: {},
      simple: { datePickerType: 'simple' },
      'size-sm': { size: 'sm' },
      'size-lg': { size: 'lg' },
      'helper-text': { helperText: 'Helper text' },
      'hide-label': { hideLabel: true },
      invalid: { invalid: true, invalidText: 'Invalid date' },
      warn: { warn: true, warnText: 'Warning message' },
      disabled: { disabled: true },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <DatePickerInput
              @datePickerType={{props.datePickerType}}
              @disabled={{props.disabled}}
              @helperText={{props.helperText}}
              @hideLabel={{props.hideLabel}}
              @id="date-picker-input-1"
              @invalid={{props.invalid}}
              @invalidText={{props.invalidText}}
              @labelText="Date picker input label"
              @size={{props.size}}
              @warn={{props.warn}}
              @warnText={{props.warnText}}
              placeholder="mm/dd/yyyy"
            />
          </template>,
        );
        assertDomParity(
          assert,
          datePickerInputFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DatePickerInput
            @id="date-picker-input-1"
            @labelText="Date picker input label"
            placeholder="mm/dd/yyyy"
          >
            <:decorator as |AILabel|><AILabel /></:decorator>
          </DatePickerInput>
        </template>,
      );
      assertDomParity(
        assert,
        datePickerInputFixture,
        'decorator',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, datePickerInputFixture, [
        ...Object.keys(variants),
        'decorator',
      ]);
    });
  });

  module('FluidDatePicker', function () {
    test('simple', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker @datePickerType="simple" as |Input|>
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'simple',
        this.element.firstElementChild,
      );
    });

    test('single', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker @datePickerType="single" as |Input|>
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'single',
        this.element.firstElementChild,
      );
    });

    test('range', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" placeholder="mm/dd/yyyy" />
            <Input @labelText="End date" placeholder="mm/dd/yyyy" />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'range',
        this.element.firstElementChild,
      );
    });

    test('simple-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker
            @datePickerType="simple"
            @invalid={{true}}
            as |Input|
          >
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
              @invalidText="Invalid date"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'simple-invalid',
        this.element.firstElementChild,
      );
    });

    test('single-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker
            @datePickerType="single"
            @invalid={{true}}
            as |Input|
          >
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
              @invalidText="Invalid date"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'single-invalid',
        this.element.firstElementChild,
      );
    });

    test('single-warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker @datePickerType="single" @warn={{true}} as |Input|>
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
              @warnText="Warning message"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'single-warn',
        this.element.firstElementChild,
      );
    });

    test('single-read-only-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker
            @datePickerType="single"
            @readOnly={{true}}
            @invalid={{true}}
            as |Input|
          >
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
              @invalidText="Invalid date"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'single-read-only-invalid',
        this.element.firstElementChild,
      );
    });

    test('single-disabled-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker
            @datePickerType="single"
            @invalid={{true}}
            as |Input|
          >
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
              @disabled={{true}}
              @invalidText="Invalid date"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'single-disabled-invalid',
        this.element.firstElementChild,
      );
    });

    test('single-disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker @datePickerType="single" as |Input|>
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
              @disabled={{true}}
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'single-disabled',
        this.element.firstElementChild,
      );
    });

    test('single-read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker
            @datePickerType="single"
            @readOnly={{true}}
            as |Input|
          >
            <Input
              @labelText="Fluid date picker label"
              placeholder="mm/dd/yyyy"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'single-read-only',
        this.element.firstElementChild,
      );
    });

    test('range-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker @datePickerType="range" @invalid={{true}} as |Input|>
            <Input
              @labelText="Start date"
              placeholder="mm/dd/yyyy"
              @invalidText="Invalid date"
            />
            <Input
              @labelText="End date"
              placeholder="mm/dd/yyyy"
              @invalidText="Invalid date"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'range-invalid',
        this.element.firstElementChild,
      );
    });

    test('range-warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePicker @datePickerType="range" @warn={{true}} as |Input|>
            <Input
              @labelText="Start date"
              placeholder="mm/dd/yyyy"
              @warnText="Warning message"
            />
            <Input
              @labelText="End date"
              placeholder="mm/dd/yyyy"
              @warnText="Warning message"
            />
          </FluidDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerFixture,
        'range-warn',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidDatePickerFixture, [
        'simple',
        'single',
        'range',
        'simple-invalid',
        'single-invalid',
        'single-warn',
        'single-disabled',
        'single-read-only',
        'single-read-only-invalid',
        'single-disabled-invalid',
        'range-invalid',
        'range-warn',
      ]);
    });
  });

  module('FluidDatePickerInput', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePickerInput
            @labelText="Fluid date picker input label"
            placeholder="mm/dd/yyyy"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerInputFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePickerInput
            @labelText="Fluid date picker input label"
            placeholder="mm/dd/yyyy"
            @invalid={{true}}
            @invalidText="Invalid date"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerInputFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePickerInput
            @labelText="Fluid date picker input label"
            placeholder="mm/dd/yyyy"
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerInputFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePickerInput
            @labelText="Fluid date picker input label"
            placeholder="mm/dd/yyyy"
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerInputFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidDatePickerInputFixture, [
        'default',
        'invalid',
        'warn',
        'disabled',
      ]);
    });
  });

  module('FluidDatePickerSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidDatePickerSkeleton /></template>);
      assertDomParity(
        assert,
        fluidDatePickerSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('simple', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePickerSkeleton @datePickerType="simple" />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerSkeletonFixture,
        'simple',
        this.element.firstElementChild,
      );
    });

    test('range', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FluidDatePickerSkeleton @datePickerType="range" />
        </template>,
      );
      assertDomParity(
        assert,
        fluidDatePickerSkeletonFixture,
        'range',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidDatePickerSkeletonFixture, [
        'default',
        'simple',
        'range',
      ]);
    });
  });

  module('PreviewDatePicker', function () {
    test('simple', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="simple" as |Input|>
            <Input @labelText="Date Picker label" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'simple',
        this.element.firstElementChild,
      );
    });

    test('single', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single',
        this.element.firstElementChild,
      );
    });

    test('range', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'range',
        this.element.firstElementChild,
      );
    });

    test('single-light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="single"
            @light={{true}}
            as |Input|
          >
            <Input @labelText="Date Picker label" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-light',
        this.element.firstElementChild,
      );
    });

    test('single-short', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="single"
            @short={{true}}
            as |Input|
          >
            <Input @labelText="Date Picker label" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-short',
        this.element.firstElementChild,
      );
    });

    test('single-class-name', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="single"
            class="custom-class"
            as |Input|
          >
            <Input @labelText="Date Picker label" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-class-name',
        this.element.firstElementChild,
      );
    });

    test('single-input-class-name', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @className="custom-class" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-input-class-name',
        this.element.firstElementChild,
      );
    });

    test('single-hide-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @hideIcon={{true}} />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-hide-icon',
        this.element.firstElementChild,
      );
    });

    test('single-icon-description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input
              @labelText="Date Picker label"
              @iconDescription="Pick a date"
            />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-icon-description',
        this.element.firstElementChild,
      );
    });

    test('single-size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @size="sm" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-size-sm',
        this.element.firstElementChild,
      );
    });

    test('single-size-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @size="lg" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-size-lg',
        this.element.firstElementChild,
      );
    });

    test('single-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input
              @labelText="Date Picker label"
              @invalid={{true}}
              @invalidText="Invalid date"
            />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-invalid',
        this.element.firstElementChild,
      );
    });

    test('single-warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input
              @labelText="Date Picker label"
              @warn={{true}}
              @warnText="Warning message"
            />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-warn',
        this.element.firstElementChild,
      );
    });

    test('single-helper-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @helperText="Helper text" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-helper-text',
        this.element.firstElementChild,
      );
    });

    test('single-hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @hideLabel={{true}} />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-hide-label',
        this.element.firstElementChild,
      );
    });

    test('single-required', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @required={{true}} />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-required',
        this.element.firstElementChild,
      );
    });

    test('single-disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label" @disabled={{true}} />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-disabled',
        this.element.firstElementChild,
      );
    });

    test('single-read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="single"
            @readOnly={{true}}
            as |Input|
          >
            <Input @labelText="Date Picker label" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-read-only',
        this.element.firstElementChild,
      );
    });

    test('single-decorator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="single" as |Input|>
            <Input @labelText="Date Picker label">
              <:decorator as |AILabel|><AILabel /></:decorator>
            </Input>
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'single-decorator',
        this.element.firstElementChild,
      );
    });

    test('range-invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="range" as |Input|>
            <Input
              @labelText="Start date"
              @invalid={{true}}
              @invalidText="Invalid date"
            />
            <Input
              @labelText="End date"
              @invalid={{true}}
              @invalidText="Invalid date"
            />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'range-invalid',
        this.element.firstElementChild,
      );
    });

    test('range-disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker @datePickerType="range" as |Input|>
            <Input @labelText="Start date" @disabled={{true}} />
            <Input @labelText="End date" @disabled={{true}} />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'range-disabled',
        this.element.firstElementChild,
      );
    });

    test('range-read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePicker
            @datePickerType="range"
            @readOnly={{true}}
            as |Input|
          >
            <Input @labelText="Start date" />
            <Input @labelText="End date" />
          </PreviewDatePicker>
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerFixture,
        'range-read-only',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, previewDatePickerFixture, [
        'simple',
        'single',
        'range',
        'single-light',
        'single-short',
        'single-class-name',
        'single-input-class-name',
        'single-hide-icon',
        'single-icon-description',
        'single-size-sm',
        'single-size-lg',
        'single-invalid',
        'single-warn',
        'single-helper-text',
        'single-hide-label',
        'single-required',
        'single-disabled',
        'single-read-only',
        'single-decorator',
        'range-invalid',
        'range-disabled',
        'range-read-only',
      ]);
    });
  });

  module('PreviewDatePickerSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><PreviewDatePickerSkeleton /></template>);
      assertDomParity(
        assert,
        previewDatePickerSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('range', async function (this: RenderingTestContext, assert) {
      await render(
        <template><PreviewDatePickerSkeleton @range={{true}} /></template>,
      );
      assertDomParity(
        assert,
        previewDatePickerSkeletonFixture,
        'range',
        this.element.firstElementChild,
      );
    });

    test('class-name', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PreviewDatePickerSkeleton @className="custom-class" />
        </template>,
      );
      assertDomParity(
        assert,
        previewDatePickerSkeletonFixture,
        'class-name',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, previewDatePickerSkeletonFixture, [
        'default',
        'range',
        'class-name',
      ]);
    });
  });

  module('FileUploaderButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FileUploaderButton /></template>);
      assertDomParity(
        assert,
        fileUploaderButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template><FileUploaderButton @disabled={{true}} /></template>,
      );
      assertDomParity(
        assert,
        fileUploaderButtonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('button-kind-secondary', async function (this: RenderingTestContext, assert) {
      await render(
        <template><FileUploaderButton @buttonKind="secondary" /></template>,
      );
      assertDomParity(
        assert,
        fileUploaderButtonFixture,
        'button-kind-secondary',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><FileUploaderButton @size="sm" /></template>);
      assertDomParity(
        assert,
        fileUploaderButtonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('multiple', async function (this: RenderingTestContext, assert) {
      await render(
        <template><FileUploaderButton @multiple={{true}} /></template>,
      );
      assertDomParity(
        assert,
        fileUploaderButtonFixture,
        'multiple',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fileUploaderButtonFixture, [
        'default',
        'disabled',
        'button-kind-secondary',
        'size-sm',
        'multiple',
      ]);
    });
  });

  module('FileUploaderDropContainer', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FileUploaderDropContainer /></template>);
      assertDomParity(
        assert,
        fileUploaderDropContainerFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template><FileUploaderDropContainer @disabled={{true}} /></template>,
      );
      assertDomParity(
        assert,
        fileUploaderDropContainerFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('multiple', async function (this: RenderingTestContext, assert) {
      await render(
        <template><FileUploaderDropContainer @multiple={{true}} /></template>,
      );
      assertDomParity(
        assert,
        fileUploaderDropContainerFixture,
        'multiple',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fileUploaderDropContainerFixture, [
        'default',
        'disabled',
        'multiple',
      ]);
    });
  });

  module('FileUploader', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template><FileUploader @filenameStatus="edit" /></template>,
      );
      assertDomParity(
        assert,
        fileUploaderFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('with-labels', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FileUploader
            @filenameStatus="edit"
            @labelTitle="Upload files"
            @labelDescription="Max file size 500kb"
          />
        </template>,
      );
      assertDomParity(
        assert,
        fileUploaderFixture,
        'with-labels',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FileUploader @filenameStatus="edit" @disabled={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        fileUploaderFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('button-kind-secondary', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FileUploader @filenameStatus="edit" @buttonKind="secondary" />
        </template>,
      );
      assertDomParity(
        assert,
        fileUploaderFixture,
        'button-kind-secondary',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fileUploaderFixture, [
        'default',
        'with-labels',
        'disabled',
        'button-kind-secondary',
      ]);
    });
  });

  module('FileUploaderItem', function () {
    const variants: Record<string, FileUploaderItemSignature['Args']> = {
      uploading: {},
      edit: { status: 'edit' },
      complete: { status: 'complete' },
      'icon-description': { status: 'edit', iconDescription: 'Remove file' },
      'size-sm': { status: 'edit', size: 'sm' },
      'size-md': { status: 'edit', size: 'md' },
      'size-lg': { status: 'edit', size: 'lg' },
      disabled: { status: 'edit', disabled: true },
      invalid: { status: 'edit', invalid: true },
      'invalid-text': {
        status: 'edit',
        invalid: true,
        errorSubject: 'File is too large',
      },
      'invalid-texts': {
        status: 'edit',
        invalid: true,
        errorSubject: 'File is too large',
        errorBody: 'It must be 500 kB or less.',
      },
    };

    for (const [variant, props] of Object.entries(variants)) {
      test(variant, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <FileUploaderItem
              @disabled={{props.disabled}}
              @errorBody={{props.errorBody}}
              @errorSubject={{props.errorSubject}}
              @iconDescription={{props.iconDescription}}
              @invalid={{props.invalid}}
              @name="a file.txt"
              @size={{props.size}}
              @status={{props.status}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          fileUploaderItemFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(
        assert,
        fileUploaderItemFixture,
        Object.keys(variants),
      );
    });
  });

  module('FormGroup', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormGroup @legendText="Group label">Form group content</FormGroup>
        </template>,
      );
      assertDomParity(
        assert,
        formGroupFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormGroup @legendText="Group label" @disabled={{true}}>Form group
            content</FormGroup>
        </template>,
      );
      assertDomParity(
        assert,
        formGroupFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormGroup @legendText="Group label" @invalid={{true}}>Form group
            content</FormGroup>
        </template>,
      );
      assertDomParity(
        assert,
        formGroupFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('message', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormGroup
            @legendText="Group label"
            @message={{true}}
            @messageText="Helper message"
          >Form group content</FormGroup>
        </template>,
      );
      assertDomParity(
        assert,
        formGroupFixture,
        'message',
        this.element.firstElementChild,
      );
    });

    test('legend-id', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormGroup
            @legendText="Group label"
            @legendId="form-group-legend-1"
          >Form group content</FormGroup>
        </template>,
      );
      assertDomParity(
        assert,
        formGroupFixture,
        'legend-id',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, formGroupFixture, [
        'default',
        'disabled',
        'invalid',
        'message',
        'legend-id',
      ]);
    });
  });

  module('Form', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Form>Form content</Form>
        </template>,
      );
      assertDomParity(
        assert,
        formFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('custom-class', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Form class="custom-class">Form content</Form>
        </template>,
      );
      assertDomParity(
        assert,
        formFixture,
        'custom-class',
        this.element.firstElementChild,
      );
    });

    test('aria-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Form aria-label="new project setup">Form content</Form>
        </template>,
      );
      assertDomParity(
        assert,
        formFixture,
        'aria-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, formFixture, [
        'default',
        'custom-class',
        'aria-label',
      ]);
    });
  });

  module('FormItem', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormItem>Form item content</FormItem>
        </template>,
      );
      assertDomParity(
        assert,
        formItemFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, formItemFixture, ['default']);
    });
  });

  module('FormLabel', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormLabel>Form label</FormLabel>
        </template>,
      );
      assertDomParity(
        assert,
        formLabelFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('with-id', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <FormLabel @id="form-label-input-1">Form label</FormLabel>
        </template>,
      );
      assertDomParity(
        assert,
        formLabelFixture,
        'with-id',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, formLabelFixture, ['default', 'with-id']);
    });
  });

  module('ComboButton', function () {
    const moreActions = () => 'More actions';

    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ComboButton @label="Primary action" as |MenuItem|>
            <MenuItem @label="Second action" />
          </ComboButton>
        </template>,
      );
      assertDomParity(
        assert,
        comboButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ComboButton @label="Primary action" @size="sm" as |MenuItem|>
            <MenuItem @label="Second action" />
          </ComboButton>
        </template>,
      );
      assertDomParity(
        assert,
        comboButtonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ComboButton @label="Primary action" @size="md" as |MenuItem|>
            <MenuItem @label="Second action" />
          </ComboButton>
        </template>,
      );
      assertDomParity(
        assert,
        comboButtonFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ComboButton @label="Primary action" @disabled={{true}} as |MenuItem|>
            <MenuItem @label="Second action" />
          </ComboButton>
        </template>,
      );
      assertDomParity(
        assert,
        comboButtonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('tooltip-alignment', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ComboButton
            @label="Primary action"
            @tooltipAlignment="bottom"
            as |MenuItem|
          >
            <MenuItem @label="Second action" />
          </ComboButton>
        </template>,
      );
      assertDomParity(
        assert,
        comboButtonFixture,
        'tooltip-alignment',
        this.element.firstElementChild,
      );
    });

    test('translate-with-id', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ComboButton
            @label="Primary action"
            @translateWithId={{moreActions}}
            as |MenuItem|
          >
            <MenuItem @label="Second action" />
          </ComboButton>
        </template>,
      );
      assertDomParity(
        assert,
        comboButtonFixture,
        'translate-with-id',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, comboButtonFixture, [
        'default',
        'size-sm',
        'size-md',
        'disabled',
        'tooltip-alignment',
        'translate-with-id',
      ]);
    });
  });

  module('MenuButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <MenuButton @label="Actions" as |MenuItem|>
            <MenuItem @label="First action" />
          </MenuButton>
        </template>,
      );
      assertDomParity(
        assert,
        menuButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('kind-tertiary', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <MenuButton @label="Actions" @kind="tertiary" as |MenuItem|>
            <MenuItem @label="First action" />
          </MenuButton>
        </template>,
      );
      assertDomParity(
        assert,
        menuButtonFixture,
        'kind-tertiary',
        this.element.firstElementChild,
      );
    });

    test('kind-ghost', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <MenuButton @label="Actions" @kind="ghost" as |MenuItem|>
            <MenuItem @label="First action" />
          </MenuButton>
        </template>,
      );
      assertDomParity(
        assert,
        menuButtonFixture,
        'kind-ghost',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <MenuButton @label="Actions" @size="sm" as |MenuItem|>
            <MenuItem @label="First action" />
          </MenuButton>
        </template>,
      );
      assertDomParity(
        assert,
        menuButtonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <MenuButton @label="Actions" @size="md" as |MenuItem|>
            <MenuItem @label="First action" />
          </MenuButton>
        </template>,
      );
      assertDomParity(
        assert,
        menuButtonFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <MenuButton @label="Actions" @disabled={{true}} as |MenuItem|>
            <MenuItem @label="First action" />
          </MenuButton>
        </template>,
      );
      assertDomParity(
        assert,
        menuButtonFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, menuButtonFixture, [
        'default',
        'kind-tertiary',
        'kind-ghost',
        'size-sm',
        'size-md',
        'disabled',
      ]);
    });
  });

  module('ButtonSet', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ButtonSet>
            <Button @kind="secondary">Cancel</Button>
            <Button>Save</Button>
          </ButtonSet>
        </template>,
      );
      assertDomParity(
        assert,
        buttonSetFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('stacked', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ButtonSet @stacked={{true}}>
            <Button @kind="secondary">Cancel</Button>
            <Button>Save</Button>
          </ButtonSet>
        </template>,
      );
      assertDomParity(
        assert,
        buttonSetFixture,
        'stacked',
        this.element.firstElementChild,
      );
    });

    test('fluid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          {{! Written primary first: the set sorts it last, as React's does. }}
          <ButtonSet @fluid={{true}} as |SetButton|>
            <SetButton>Save</SetButton>
            <SetButton @kind="secondary">Cancel</SetButton>
          </ButtonSet>
        </template>,
      );
      assertDomParity(
        assert,
        buttonSetFixture,
        'fluid',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, buttonSetFixture, [
        'default',
        'stacked',
        'fluid',
      ]);
    });
  });

  module('Stack', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Stack>Stack content</Stack>
        </template>,
      );
      assertDomParity(
        assert,
        stackFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('horizontal', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Stack @orientation="horizontal">Stack content</Stack>
        </template>,
      );
      assertDomParity(
        assert,
        stackFixture,
        'horizontal',
        this.element.firstElementChild,
      );
    });

    test('gap-number', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Stack @gap={{4}}>Stack content</Stack>
        </template>,
      );
      assertDomParity(
        assert,
        stackFixture,
        'gap-number',
        this.element.firstElementChild,
      );
    });

    test('gap-string', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Stack @gap="2rem">Stack content</Stack>
        </template>,
      );
      assertDomParity(
        assert,
        stackFixture,
        'gap-string',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, stackFixture, [
        'default',
        'horizontal',
        'gap-number',
        'gap-string',
      ]);
    });
  });

  module('Layer', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layer>Layer content</Layer>
        </template>,
      );
      assertDomParity(
        assert,
        layerFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('level-0', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layer @level={{0}}>Layer content</Layer>
        </template>,
      );
      assertDomParity(
        assert,
        layerFixture,
        'level-0',
        this.element.firstElementChild,
      );
    });

    test('level-2', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layer @level={{2}}>Layer content</Layer>
        </template>,
      );
      assertDomParity(
        assert,
        layerFixture,
        'level-2',
        this.element.firstElementChild,
      );
    });

    test('with-background', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layer @withBackground={{true}}>Layer content</Layer>
        </template>,
      );
      assertDomParity(
        assert,
        layerFixture,
        'with-background',
        this.element.firstElementChild,
      );
    });

    test('nested', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layer><Layer><Layer>Layer content</Layer></Layer></Layer>
        </template>,
      );
      assertDomParity(
        assert,
        layerFixture,
        'nested',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, layerFixture, [
        'default',
        'level-0',
        'level-2',
        'with-background',
        'nested',
      ]);
    });
  });

  module('Theme', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Theme>Theme content</Theme>
        </template>,
      );
      assertDomParity(
        assert,
        themeFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('white', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Theme @theme="white">Theme content</Theme>
        </template>,
      );
      assertDomParity(
        assert,
        themeFixture,
        'white',
        this.element.firstElementChild,
      );
    });

    test('g10', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Theme @theme="g10">Theme content</Theme>
        </template>,
      );
      assertDomParity(
        assert,
        themeFixture,
        'g10',
        this.element.firstElementChild,
      );
    });

    test('g90', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Theme @theme="g90">Theme content</Theme>
        </template>,
      );
      assertDomParity(
        assert,
        themeFixture,
        'g90',
        this.element.firstElementChild,
      );
    });

    test('g100', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Theme @theme="g100">Theme content</Theme>
        </template>,
      );
      assertDomParity(
        assert,
        themeFixture,
        'g100',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, themeFixture, [
        'default',
        'white',
        'g10',
        'g90',
        'g100',
      ]);
    });
  });

  module('Text', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Text>Text content</Text>
        </template>,
      );
      assertDomParity(
        assert,
        textFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('dir-ltr', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Text @dir="ltr">Text content</Text>
        </template>,
      );
      assertDomParity(
        assert,
        textFixture,
        'dir-ltr',
        this.element.firstElementChild,
      );
    });

    test('dir-rtl', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Text @dir="rtl">Text content</Text>
        </template>,
      );
      assertDomParity(
        assert,
        textFixture,
        'dir-rtl',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, textFixture, [
        'default',
        'dir-ltr',
        'dir-rtl',
      ]);
    });
  });

  module('Layout', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layout>Layout content</Layout>
        </template>,
      );
      assertDomParity(
        assert,
        layoutFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layout @size="md">Layout content</Layout>
        </template>,
      );
      assertDomParity(
        assert,
        layoutFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('density-condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layout @density="condensed">Layout content</Layout>
        </template>,
      );
      assertDomParity(
        assert,
        layoutFixture,
        'density-condensed',
        this.element.firstElementChild,
      );
    });

    test('size-and-density', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Layout @size="lg" @density="normal">Layout content</Layout>
        </template>,
      );
      assertDomParity(
        assert,
        layoutFixture,
        'size-and-density',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, layoutFixture, [
        'default',
        'size-md',
        'density-condensed',
        'size-and-density',
      ]);
    });
  });

  module('LayoutConstraint', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <LayoutConstraint>Layout constraint content</LayoutConstraint>
        </template>,
      );
      assertDomParity(
        assert,
        layoutConstraintFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-constraint', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <LayoutConstraint @size={{hash default="md" min="sm" max="lg"}}>Layout
            constraint content</LayoutConstraint>
        </template>,
      );
      assertDomParity(
        assert,
        layoutConstraintFixture,
        'size-constraint',
        this.element.firstElementChild,
      );
    });

    test('density-constraint', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <LayoutConstraint
            @density={{hash default="normal" min="condensed"}}
          >Layout constraint content</LayoutConstraint>
        </template>,
      );
      assertDomParity(
        assert,
        layoutConstraintFixture,
        'density-constraint',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, layoutConstraintFixture, [
        'default',
        'size-constraint',
        'density-constraint',
      ]);
    });
  });

  module('LayoutDirection', function () {
    test('ltr', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <LayoutDirection @dir="ltr">Layout direction content</LayoutDirection>
        </template>,
      );
      assertDomParity(
        assert,
        layoutDirectionFixture,
        'ltr',
        this.element.firstElementChild,
      );
    });

    test('rtl', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <LayoutDirection @dir="rtl">Layout direction content</LayoutDirection>
        </template>,
      );
      assertDomParity(
        assert,
        layoutDirectionFixture,
        'rtl',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, layoutDirectionFixture, ['ltr', 'rtl']);
    });
  });

  module('ProgressBar', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressBar @label="Uploading file" @value={{50}} />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('v12-release', async function (this: RenderingTestContext, assert) {
      this.owner
        .lookup('service:carbon.feature-flags')
        .enable('enable-v12-release');
      await render(
        <template>
          <ProgressBar @label="Uploading file" @value={{50}} />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'v12-release',
        this.element.firstElementChild,
      );
    });

    test('size-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressBar @label="Uploading file" @size="small" @value={{50}} />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'size-small',
        this.element.firstElementChild,
      );
    });

    test('type-inline', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressBar @label="Uploading file" @type="inline" @value={{30}} />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'type-inline',
        this.element.firstElementChild,
      );
    });

    test('type-indented', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressBar @label="Uploading file" @type="indented" @value={{30}} />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'type-indented',
        this.element.firstElementChild,
      );
    });

    test('finished', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressBar @label="Uploading file" @status="finished" />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'finished',
        this.element.firstElementChild,
      );
    });

    test('error', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressBar @label="Uploading file" @status="error" />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'error',
        this.element.firstElementChild,
      );
    });

    test('indeterminate', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ProgressBar @label="Uploading file" /></template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'indeterminate',
        this.element.firstElementChild,
      );
    });

    test('helper-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressBar
            @label="Uploading file"
            @value={{40}}
            @helperText="Estimated time left: 2 minutes"
          />
        </template>,
      );
      assertDomParity(
        assert,
        progressBarFixture,
        'helper-text',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, progressBarFixture, [
        'default',
        'v12-release',
        'size-small',
        'type-inline',
        'type-indented',
        'finished',
        'error',
        'indeterminate',
        'helper-text',
      ]);
    });
  });

  module('ProgressIndicator', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressIndicator @currentIndex={{1}} as |Step|>
            <Step @label="First step" />
            <Step @label="Second step" />
            <Step @label="Third step" />
          </ProgressIndicator>
        </template>,
      );
      assertDomParity(
        assert,
        progressIndicatorFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('vertical', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressIndicator @currentIndex={{1}} @vertical={{true}} as |Step|>
            <Step @label="First step" />
            <Step @label="Second step" />
            <Step @label="Third step" />
          </ProgressIndicator>
        </template>,
      );
      assertDomParity(
        assert,
        progressIndicatorFixture,
        'vertical',
        this.element.firstElementChild,
      );
    });

    test('space-equally', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressIndicator
            @currentIndex={{0}}
            @spaceEqually={{true}}
            as |Step|
          >
            <Step @label="First step" />
            <Step @label="Second step" />
            <Step @label="Third step" />
          </ProgressIndicator>
        </template>,
      );
      assertDomParity(
        assert,
        progressIndicatorFixture,
        'space-equally',
        this.element.firstElementChild,
      );
    });

    test('secondary-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressIndicator @currentIndex={{0}} as |Step|>
            <Step @label="First step" @secondaryLabel="Optional" />
            <Step @label="Second step" />
            <Step @label="Third step" />
          </ProgressIndicator>
        </template>,
      );
      assertDomParity(
        assert,
        progressIndicatorFixture,
        'secondary-label',
        this.element.firstElementChild,
      );
    });

    test('description', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressIndicator @currentIndex={{0}} as |Step|>
            <Step @label="First step" @description="Step description" />
            <Step @label="Second step" />
            <Step @label="Third step" />
          </ProgressIndicator>
        </template>,
      );
      assertDomParity(
        assert,
        progressIndicatorFixture,
        'description',
        this.element.firstElementChild,
      );
    });

    test('invalid-step', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressIndicator @currentIndex={{0}} as |Step|>
            <Step @label="First step" @invalid={{true}} />
            <Step @label="Second step" />
            <Step @label="Third step" />
          </ProgressIndicator>
        </template>,
      );
      assertDomParity(
        assert,
        progressIndicatorFixture,
        'invalid-step',
        this.element.firstElementChild,
      );
    });

    test('disabled-step', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ProgressIndicator @currentIndex={{2}} as |Step|>
            <Step @label="First step" />
            <Step @label="Second step" />
            <Step @label="Third step" @disabled={{true}} />
          </ProgressIndicator>
        </template>,
      );
      assertDomParity(
        assert,
        progressIndicatorFixture,
        'disabled-step',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, progressIndicatorFixture, [
        'default',
        'vertical',
        'space-equally',
        'secondary-label',
        'description',
        'invalid-step',
        'disabled-step',
      ]);
    });
  });

  module('IconIndicator', function () {
    test('failed', async function (this: RenderingTestContext, assert) {
      await render(
        <template><IconIndicator @kind="failed" @label="Failed" /></template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'failed',
        this.element.firstElementChild,
      );
    });

    test('caution-major', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="caution-major" @label="Caution major" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'caution-major',
        this.element.firstElementChild,
      );
    });

    test('caution-minor', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="caution-minor" @label="Caution minor" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'caution-minor',
        this.element.firstElementChild,
      );
    });

    test('undefined', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="undefined" @label="Undefined" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'undefined',
        this.element.firstElementChild,
      );
    });

    test('succeeded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="succeeded" @label="Succeeded" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'succeeded',
        this.element.firstElementChild,
      );
    });

    test('normal', async function (this: RenderingTestContext, assert) {
      await render(
        <template><IconIndicator @kind="normal" @label="Normal" /></template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'normal',
        this.element.firstElementChild,
      );
    });

    test('in-progress', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="in-progress" @label="In progress" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'in-progress',
        this.element.firstElementChild,
      );
    });

    test('incomplete', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="incomplete" @label="Incomplete" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'incomplete',
        this.element.firstElementChild,
      );
    });

    test('not-started', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="not-started" @label="Not started" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'not-started',
        this.element.firstElementChild,
      );
    });

    test('pending', async function (this: RenderingTestContext, assert) {
      await render(
        <template><IconIndicator @kind="pending" @label="Pending" /></template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'pending',
        this.element.firstElementChild,
      );
    });

    test('unknown', async function (this: RenderingTestContext, assert) {
      await render(
        <template><IconIndicator @kind="unknown" @label="Unknown" /></template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'unknown',
        this.element.firstElementChild,
      );
    });

    test('informative', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="informative" @label="Informative" />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'informative',
        this.element.firstElementChild,
      );
    });

    test('size-20', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator @kind="succeeded" @label="Succeeded" @size={{20}} />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'size-20',
        this.element.firstElementChild,
      );
    });

    test('compact', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <IconIndicator
            @kind="succeeded"
            @label="Succeeded"
            @compact={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        iconIndicatorFixture,
        'compact',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, iconIndicatorFixture, [
        'failed',
        'caution-major',
        'caution-minor',
        'undefined',
        'succeeded',
        'normal',
        'in-progress',
        'incomplete',
        'not-started',
        'pending',
        'unknown',
        'informative',
        'size-20',
        'compact',
      ]);
    });
  });

  module('ShapeIndicator', function () {
    test('failed', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ShapeIndicator @kind="failed" @label="Failed" /></template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'failed',
        this.element.firstElementChild,
      );
    });

    test('critical', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ShapeIndicator @kind="critical" @label="Critical" />
        </template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'critical',
        this.element.firstElementChild,
      );
    });

    test('high', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ShapeIndicator @kind="high" @label="High" /></template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'high',
        this.element.firstElementChild,
      );
    });

    test('medium', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ShapeIndicator @kind="medium" @label="Medium" /></template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'medium',
        this.element.firstElementChild,
      );
    });

    test('low', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ShapeIndicator @kind="low" @label="Low" /></template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'low',
        this.element.firstElementChild,
      );
    });

    test('cautious', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ShapeIndicator @kind="cautious" @label="Cautious" />
        </template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'cautious',
        this.element.firstElementChild,
      );
    });

    test('undefined', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ShapeIndicator @kind="undefined" @label="Undefined" />
        </template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'undefined',
        this.element.firstElementChild,
      );
    });

    test('stable', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ShapeIndicator @kind="stable" @label="Stable" /></template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'stable',
        this.element.firstElementChild,
      );
    });

    test('informative', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ShapeIndicator @kind="informative" @label="Informative" />
        </template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'informative',
        this.element.firstElementChild,
      );
    });

    test('incomplete', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ShapeIndicator @kind="incomplete" @label="Incomplete" />
        </template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'incomplete',
        this.element.firstElementChild,
      );
    });

    test('draft', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ShapeIndicator @kind="draft" @label="Draft" /></template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'draft',
        this.element.firstElementChild,
      );
    });

    test('text-size-14', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ShapeIndicator @kind="stable" @label="Stable" @textSize={{14}} />
        </template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'text-size-14',
        this.element.firstElementChild,
      );
    });

    test('compact', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ShapeIndicator @kind="stable" @label="Stable" @compact={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        shapeIndicatorFixture,
        'compact',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, shapeIndicatorFixture, [
        'failed',
        'critical',
        'high',
        'medium',
        'low',
        'cautious',
        'undefined',
        'stable',
        'informative',
        'incomplete',
        'draft',
        'text-size-14',
        'compact',
      ]);
    });
  });

  module('Slider', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @disabled={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('read-only', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @readOnly={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'read-only',
        this.element.firstElementChild,
      );
    });

    test('invalid', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @invalid={{true}}
            @invalidText="Invalid value"
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'invalid',
        this.element.firstElementChild,
      );
    });

    test('warn', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @warn={{true}}
            @warnText="Warning message"
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'warn',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @hideLabel={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('two-handles', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @unstable_valueUpper={{75}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'two-handles',
        this.element.firstElementChild,
      );
    });

    test('two-handles-labelled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @unstable_valueUpper={{75}}
            @ariaLabelInput="Lower bound"
            @unstable_ariaLabelInputUpper="Upper bound"
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'two-handles-labelled',
        this.element.firstElementChild,
      );
    });

    test('input-type-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @inputType="text"
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'input-type-text',
        this.element.firstElementChild,
      );
    });

    test('hide-text-input', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @hideTextInput={{true}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'hide-text-input',
        this.element.firstElementChild,
      );
    });

    test('two-handles-hide-text-input', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Slider
            @id="slider-1"
            @labelText="Slider label"
            @min={{0}}
            @max={{100}}
            @value={{50}}
            @unstable_valueUpper={{75}}
            @hideTextInput={{true}}
            @ariaLabelInput="Lower bound"
            @unstable_ariaLabelInputUpper="Upper bound"
          />
        </template>,
      );
      assertDomParity(
        assert,
        sliderFixture,
        'two-handles-hide-text-input',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sliderFixture, [
        'default',
        'disabled',
        'read-only',
        'invalid',
        'warn',
        'hide-label',
        'two-handles',
        'two-handles-labelled',
        'input-type-text',
        'hide-text-input',
        'two-handles-hide-text-input',
      ]);
    });
  });

  module('Accordion', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('align-start', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion @align="start" as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'align-start',
        this.element.firstElementChild,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion @disabled={{true}} as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'disabled',
        this.element.firstElementChild,
      );
    });

    test('open-item', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion as |Item|>
            <Item @title="First section" @open={{true}}>First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'open-item',
        this.element.firstElementChild,
      );
    });

    test('disabled-item', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section" @disabled={{true}}>Second section
              content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'disabled-item',
        this.element.firstElementChild,
      );
    });

    test('is-flush', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion @isFlush={{true}} as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'is-flush',
        this.element.firstElementChild,
      );
    });

    test('is-flush-align-start', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion @isFlush={{true}} @align="start" as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'is-flush-align-start',
        this.element.firstElementChild,
      );
    });

    test('ordered', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion @ordered={{true}} as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'ordered',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion @size="sm" as |Item|>
            <Item @title="First section">First section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('open-disabled-item', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion as |Item|>
            <Item @title="First section" @open={{true}} @disabled={{true}}>First
              section content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'open-disabled-item',
        this.element.firstElementChild,
      );
    });

    test('item-aria-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Accordion as |Item|>
            <Item @title="First section" @aria-label="First">First section
              content</Item>
            <Item @title="Second section">Second section content</Item>
            <Item @title="Third section">Third section content</Item>
          </Accordion>
        </template>,
      );
      assertDomParity(
        assert,
        accordionFixture,
        'item-aria-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, accordionFixture, [
        'default',
        'align-start',
        'disabled',
        'open-item',
        'disabled-item',
        'is-flush',
        'is-flush-align-start',
        'ordered',
        'size-sm',
        'open-disabled-item',
        'item-aria-label',
      ]);
    });
  });

  module('StructuredList', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <StructuredListWrapper as |StructuredListRow|>
            <StructuredListHead>
              <StructuredListRow @head={{true}}>
                <StructuredListCell @head={{true}}>Column A</StructuredListCell>
                <StructuredListCell @head={{true}}>Column B</StructuredListCell>
              </StructuredListRow>
            </StructuredListHead>
            <StructuredListBody>
              <StructuredListRow @id="row-1">
                <StructuredListCell @noWrap={{true}}>Row 1 A</StructuredListCell>
                <StructuredListCell>Row 1 B</StructuredListCell>
              </StructuredListRow>
              <StructuredListRow @id="row-2">
                <StructuredListCell>Row 2 A</StructuredListCell>
                <StructuredListCell>Row 2 B</StructuredListCell>
              </StructuredListRow>
            </StructuredListBody>
          </StructuredListWrapper>
        </template>,
      );
      assertDomParity(
        assert,
        structuredListFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('condensed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <StructuredListWrapper @isCondensed={{true}} as |StructuredListRow|>
            <StructuredListHead>
              <StructuredListRow @head={{true}}>
                <StructuredListCell @head={{true}}>Column A</StructuredListCell>
                <StructuredListCell @head={{true}}>Column B</StructuredListCell>
              </StructuredListRow>
            </StructuredListHead>
            <StructuredListBody>
              <StructuredListRow @id="row-1">
                <StructuredListCell @noWrap={{true}}>Row 1 A</StructuredListCell>
                <StructuredListCell>Row 1 B</StructuredListCell>
              </StructuredListRow>
              <StructuredListRow @id="row-2">
                <StructuredListCell>Row 2 A</StructuredListCell>
                <StructuredListCell>Row 2 B</StructuredListCell>
              </StructuredListRow>
            </StructuredListBody>
          </StructuredListWrapper>
        </template>,
      );
      assertDomParity(
        assert,
        structuredListFixture,
        'condensed',
        this.element.firstElementChild,
      );
    });

    test('flush', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <StructuredListWrapper @isFlush={{true}} as |StructuredListRow|>
            <StructuredListHead>
              <StructuredListRow @head={{true}}>
                <StructuredListCell @head={{true}}>Column A</StructuredListCell>
                <StructuredListCell @head={{true}}>Column B</StructuredListCell>
              </StructuredListRow>
            </StructuredListHead>
            <StructuredListBody>
              <StructuredListRow @id="row-1">
                <StructuredListCell @noWrap={{true}}>Row 1 A</StructuredListCell>
                <StructuredListCell>Row 1 B</StructuredListCell>
              </StructuredListRow>
              <StructuredListRow @id="row-2">
                <StructuredListCell>Row 2 A</StructuredListCell>
                <StructuredListCell>Row 2 B</StructuredListCell>
              </StructuredListRow>
            </StructuredListBody>
          </StructuredListWrapper>
        </template>,
      );
      assertDomParity(
        assert,
        structuredListFixture,
        'flush',
        this.element.firstElementChild,
      );
    });

    test('selection', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <StructuredListWrapper @selection={{true}} as |StructuredListRow|>
            <StructuredListHead>
              <StructuredListRow @head={{true}} @selection={{true}}>
                <StructuredListCell @head={{true}}>Column A</StructuredListCell>
                <StructuredListCell @head={{true}}>Column B</StructuredListCell>
              </StructuredListRow>
            </StructuredListHead>
            <StructuredListBody>
              <StructuredListRow
                @id="row-1"
                @selection={{true}}
                as |StructuredListInput|
              >
                <StructuredListInput
                  id="row-1-input"
                  name="structured-list-input"
                  title="Row 1"
                />
                <StructuredListCell @noWrap={{true}}>Row 1 A</StructuredListCell>
                <StructuredListCell>Row 1 B</StructuredListCell>
              </StructuredListRow>
              <StructuredListRow
                @id="row-2"
                @selection={{true}}
                as |StructuredListInput|
              >
                <StructuredListInput
                  id="row-2-input"
                  name="structured-list-input"
                  title="Row 2"
                />
                <StructuredListCell>Row 2 A</StructuredListCell>
                <StructuredListCell>Row 2 B</StructuredListCell>
              </StructuredListRow>
            </StructuredListBody>
          </StructuredListWrapper>
        </template>,
      );
      assertDomParity(
        assert,
        structuredListFixture,
        'selection',
        this.element.firstElementChild,
      );
    });

    test('selection-initial-row', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <StructuredListWrapper
            @selection={{true}}
            @selectedInitialRow="row-2"
            as |StructuredListRow|
          >
            <StructuredListHead>
              <StructuredListRow @head={{true}} @selection={{true}}>
                <StructuredListCell @head={{true}}>Column A</StructuredListCell>
                <StructuredListCell @head={{true}}>Column B</StructuredListCell>
              </StructuredListRow>
            </StructuredListHead>
            <StructuredListBody>
              <StructuredListRow
                @id="row-1"
                @selection={{true}}
                as |StructuredListInput|
              >
                <StructuredListInput
                  id="row-1-input"
                  name="structured-list-input"
                  title="Row 1"
                />
                <StructuredListCell @noWrap={{true}}>Row 1 A</StructuredListCell>
                <StructuredListCell>Row 1 B</StructuredListCell>
              </StructuredListRow>
              <StructuredListRow
                @id="row-2"
                @selection={{true}}
                as |StructuredListInput|
              >
                <StructuredListInput
                  id="row-2-input"
                  name="structured-list-input"
                  title="Row 2"
                />
                <StructuredListCell>Row 2 A</StructuredListCell>
                <StructuredListCell>Row 2 B</StructuredListCell>
              </StructuredListRow>
            </StructuredListBody>
          </StructuredListWrapper>
        </template>,
      );
      assertDomParity(
        assert,
        structuredListFixture,
        'selection-initial-row',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, structuredListFixture, [
        'default',
        'condensed',
        'flush',
        'selection',
        'selection-initial-row',
      ]);
    });
  });

  module('Tabs', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'default',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('selected-index', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs @defaultSelectedIndex={{1}} as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'selected-index',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('disabled-tab', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab @disabled={{true}}>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'disabled-tab',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @size="sm"
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'size-sm',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('manual-activation', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @activation="manual"
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'manual-activation',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('contained', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @contained={{true}}
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'contained',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('contained-size-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @contained={{true}}
              @size="lg"
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'contained-size-lg',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('contained-secondary-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @contained={{true}}
              as |Tab|
            >
              <Tab @secondaryLabel="Secondary">First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'contained-secondary-label',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('contained-full-width', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @contained={{true}}
              @fullWidth={{true}}
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'contained-full-width',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('dismissable', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs
            @dismissable={{true}}
            @onTabCloseRequest={{noop}}
            as |TabList TabPanels|
          ><TabList aria-label="List of tabs" as |Tab|>
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel>
              <TabPanel>Second tab content</TabPanel>
              <TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'dismissable',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('selected-panel', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              as |Tab|
            >
              <Tab>First tab</Tab>
              <Tab>Second tab</Tab>
              <Tab>Third tab</Tab>
            </TabList><TabPanels as |TabPanel|><TabPanel>First tab content</TabPanel><TabPanel
              >Second tab content</TabPanel><TabPanel>Third tab content</TabPanel>
            </TabPanels>
          </Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsFixture,
        'selected-panel',
        this.element.children[1] ?? null,
        this.element as Element,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tabsFixture, [
        'default',
        'selected-index',
        'disabled-tab',
        'size-sm',
        'manual-activation',
        'contained',
        'contained-size-lg',
        'contained-secondary-label',
        'contained-full-width',
        'dismissable',
        'selected-panel',
      ]);
    });
  });

  module('IconTab', function () {
    test('icon-size-default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @iconSize="default"
              as |Tab IconTab|
            ><IconTab @label="Activity"><Activity /></IconTab><IconTab
                @label="Chat"
              ><Chat /></IconTab><IconTab @label="Notification"><Notification
                /></IconTab></TabList><TabPanels as |TabPanel|><TabPanel
              >Activity</TabPanel><TabPanel>Chat</TabPanel><TabPanel
              >Notification</TabPanel></TabPanels></Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        iconTabFixture,
        'icon-size-default',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('icon-size-lg', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @iconSize="lg"
              as |Tab IconTab|
            ><IconTab @label="Activity"><Activity
                  @size={{20}}
                /></IconTab><IconTab @label="Chat"><Chat
                  @size={{20}}
                /></IconTab><IconTab @label="Notification"><Notification
                  @size={{20}}
                /></IconTab></TabList><TabPanels as |TabPanel|><TabPanel
              >Activity</TabPanel><TabPanel>Chat</TabPanel><TabPanel
              >Notification</TabPanel></TabPanels></Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        iconTabFixture,
        'icon-size-lg',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('badge-indicator', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @iconSize="default"
              as |Tab IconTab|
            ><IconTab @label="Activity"><Activity /></IconTab><IconTab
                @label="Chat"
              ><Chat /></IconTab><IconTab
                @label="Notification"
                @badgeIndicator={{true}}
              ><Notification /></IconTab></TabList><TabPanels
              as |TabPanel|
            ><TabPanel>Activity</TabPanel><TabPanel>Chat</TabPanel><TabPanel
              >Notification</TabPanel></TabPanels></Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        iconTabFixture,
        'badge-indicator',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('disabled', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Tabs as |TabList TabPanels|><TabList
              aria-label="List of tabs"
              @iconSize="default"
              as |Tab IconTab|
            ><IconTab @label="Activity" @disabled={{true}}><Activity
                /></IconTab><IconTab @label="Chat"><Chat /></IconTab><IconTab
                @label="Notification"
              ><Notification /></IconTab></TabList><TabPanels
              as |TabPanel|
            ><TabPanel>Activity</TabPanel><TabPanel>Chat</TabPanel><TabPanel
              >Notification</TabPanel></TabPanels></Tabs>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        iconTabFixture,
        'disabled',
        this.element.firstElementChild,
        this.element as Element,
      );
    });
  });

  module('TabsVertical', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TabsVertical as |TabListVertical TabPanels|><TabListVertical
              aria-label="List of tabs"
              as |Tab|
            ><Tab>First tab</Tab><Tab>Second tab</Tab><Tab>Third tab</Tab></TabListVertical><TabPanels
              as |TabPanel|
            ><TabPanel>First tab content</TabPanel><TabPanel>Second tab content</TabPanel><TabPanel
              >Third tab content</TabPanel></TabPanels></TabsVertical>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsVerticalFixture,
        'default',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TabsVertical as |TabListVertical TabPanels|><TabListVertical
              aria-label="List of tabs"
              @size="sm"
              as |Tab|
            ><Tab>First tab</Tab><Tab>Second tab</Tab><Tab>Third tab</Tab></TabListVertical><TabPanels
              as |TabPanel|
            ><TabPanel>First tab content</TabPanel><TabPanel>Second tab content</TabPanel><TabPanel
              >Third tab content</TabPanel></TabPanels></TabsVertical>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsVerticalFixture,
        'size-sm',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('selected-index', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TabsVertical
            @defaultSelectedIndex={{1}}
            as |TabListVertical TabPanels|
          ><TabListVertical aria-label="List of tabs" as |Tab|><Tab>First tab</Tab><Tab
              >Second tab</Tab><Tab>Third tab</Tab></TabListVertical><TabPanels
              as |TabPanel|
            ><TabPanel>First tab content</TabPanel><TabPanel>Second tab content</TabPanel><TabPanel
              >Third tab content</TabPanel></TabPanels></TabsVertical>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsVerticalFixture,
        'selected-index',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('disabled-tab', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TabsVertical as |TabListVertical TabPanels|><TabListVertical
              aria-label="List of tabs"
              as |Tab|
            ><Tab>First tab</Tab><Tab @disabled={{true}}>Second tab</Tab><Tab
              >Third tab</Tab></TabListVertical><TabPanels
              as |TabPanel|
            ><TabPanel>First tab content</TabPanel><TabPanel>Second tab content</TabPanel><TabPanel
              >Third tab content</TabPanel></TabPanels></TabsVertical>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsVerticalFixture,
        'disabled-tab',
        this.element.firstElementChild,
        this.element as Element,
      );
    });

    test('height', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TabsVertical
            @height="400px"
            as |TabListVertical TabPanels|
          ><TabListVertical aria-label="List of tabs" as |Tab|><Tab>First tab</Tab><Tab
              >Second tab</Tab><Tab>Third tab</Tab></TabListVertical><TabPanels
              as |TabPanel|
            ><TabPanel>First tab content</TabPanel><TabPanel>Second tab content</TabPanel><TabPanel
              >Third tab content</TabPanel></TabPanels></TabsVertical>
        </template>,
      );
      await waitUntil(
        () => this.element.querySelectorAll('[role="tab"]').length === 3,
      );
      assertDomParity(
        assert,
        tabsVerticalFixture,
        'height',
        this.element.firstElementChild,
        this.element as Element,
      );
    });
  });

  module('TabContent', function () {
    test('selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TabContent @selected={{true}}>Tab content</TabContent>
        </template>,
      );
      assertDomParity(
        assert,
        tabContentFixture,
        'selected',
        this.element.firstElementChild,
      );
    });

    test('hidden', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TabContent @selected={{false}}>Tab content</TabContent>
        </template>,
      );
      assertDomParity(
        assert,
        tabContentFixture,
        'hidden',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tabContentFixture, ['selected', 'hidden']);
    });
  });

  // The whole table: the ids DataTable generates and the aria wiring between
  // its parts, compared with Carbon React's.
  module('DataTable', function () {
    const headers = [
      { key: 'name', header: 'Name' },
      { key: 'role', header: 'Role' },
    ];
    const rows = [
      { id: 'a', name: 'Ada', role: 'Engineer' },
      { id: 'b', name: 'Grace', role: 'Admiral' },
    ];
    const first = (props: object) => [{ ...rows[0]!, ...props }, rows[1]!];

    interface CaseArgs {
      rows: typeof rows;
      isSortable?: boolean;
      radio?: boolean;
      size?: 'sm';
      useZebraStyles?: boolean;
      select?: 'multi' | 'radio';
      expand?: boolean;
      batchActions?: boolean;
    }

    const Case: TOC<{ Args: CaseArgs }> = <template>
      {{~! no whitespace beside the table ~}}
      <DataTable
        @rows={{@rows}}
        @headers={{headers}}
        @isSortable={{@isSortable}}
        @radio={{@radio}}
        @size={{@size}}
        @useZebraStyles={{@useZebraStyles}}
        as |table|
      >
        {{~! the block is the root, so no whitespace beside it ~}}
        <table.TableContainer @title="Team" as |Table|>
          {{#if @batchActions}}
            <table.TableToolbar>
              <table.TableBatchActions>
                <TableBatchAction>Add</TableBatchAction>
              </table.TableBatchActions>
            </table.TableToolbar>
          {{/if}}
          <Table>
            <TableHead>
              <TableRow>
                {{#if @expand}}
                  <table.TableExpandHeader @enableToggle={{true}} />
                {{/if}}
                {{#if (eq @select "multi")}}
                  <table.TableSelectAll />
                {{else if (eq @select "radio")}}
                  <th scope="col"></th>
                {{/if}}
                {{#each table.headers key="key" as |header|}}
                  <table.TableHeader
                    @header={{header}}
                  >{{header.header}}</table.TableHeader>
                {{/each}}
              </TableRow>
            </TableHead>
            <TableBody>
              {{#each table.rows key="id" as |row|}}
                {{#if @expand}}
                  <table.TableExpandRow @row={{row}}>
                    {{#if @select}}
                      <table.TableSelectRow @row={{row}} />
                    {{/if}}
                    {{#each row.cells key="id" as |cell|}}
                      <table.TableCell
                        @cell={{cell}}
                      >{{cell.value}}</table.TableCell>
                    {{/each}}
                  </table.TableExpandRow>
                  <table.TableExpandedRow
                    @row={{row}}
                    @colSpan={{if @select 4 3}}
                  >Details</table.TableExpandedRow>
                {{else}}
                  <table.TableRow @row={{row}}>
                    {{#if @select}}
                      <table.TableSelectRow @row={{row}} />
                    {{/if}}
                    {{#each row.cells key="id" as |cell|}}
                      <table.TableCell
                        @cell={{cell}}
                      >{{cell.value}}</table.TableCell>
                    {{/each}}
                  </table.TableRow>
                {{/if}}
              {{/each}}
            </TableBody>
          </Table>
        </table.TableContainer>
        {{~! ~}}
      </DataTable>
      {{~! ~}}
    </template>;

    const cases: Array<[string, CaseArgs]> = [
      ['default', { rows }],
      ['sortable', { rows, isSortable: true }],
      ['size-sm-zebra', { rows, size: 'sm', useZebraStyles: true }],
      ['selection', { rows, select: 'multi' }],
      [
        'selection-preselected',
        { rows: first({ isSelected: true }), select: 'multi' },
      ],
      ['radio', { rows, radio: true, select: 'radio' }],
      ['expansion', { rows, expand: true }],
      [
        'expansion-expanded',
        { rows: first({ isExpanded: true }), expand: true },
      ],
      ['selection-and-expansion', { rows, select: 'multi', expand: true }],
      [
        'batch-actions',
        {
          rows: first({ isSelected: true }),
          select: 'multi',
          batchActions: true,
        },
      ],
    ];

    for (const [variant, args] of cases) {
      test(variant, async function (this: RenderingTestContext, assert) {
        const {
          rows,
          isSortable,
          radio,
          size,
          useZebraStyles,
          select,
          expand,
          batchActions,
        } = args;

        await render(
          <template>
            <Case
              @rows={{rows}}
              @isSortable={{isSortable}}
              @radio={{radio}}
              @size={{size}}
              @useZebraStyles={{useZebraStyles}}
              @select={{select}}
              @expand={{expand}}
              @batchActions={{batchActions}}
            />
          </template>,
        );
        assertDomParity(
          assert,
          dataTableFixture,
          variant,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(
        assert,
        dataTableFixture,
        cases.map(([variant]) => variant),
      );
    });
  });

  // The hand-built table parts. Table and TableContainer compare the whole
  // table; the others compare their own element in a table around it.
  module('Table parts', function () {
    const Rows = <template>
      <TableHead>
        <TableRow>
          <TableHeader>Name</TableHeader>
          <TableHeader>Role</TableHeader>
        </TableRow>
      </TableHead>
      <TableBody>
        <TableRow>
          <TableCell>Ada</TableCell>
          <TableCell>Engineer</TableCell>
        </TableRow>
        <TableRow>
          <TableCell>Grace</TableCell>
          <TableCell>Admiral</TableCell>
        </TableRow>
      </TableBody>
    </template>;

    module('TableContainer', function () {
      const cases: Array<
        [
          string,
          {
            title?: string;
            description?: string;
            stickyHeader?: boolean;
            useStaticWidth?: boolean;
            aiEnabled?: boolean;
          },
        ]
      > = [
        ['default', {}],
        ['title', { title: 'Team' }],
        ['description', { description: 'Who works here' }],
        ['title-description', { title: 'Team', description: 'Who works here' }],
        ['sticky-header', { title: 'Team', stickyHeader: true }],
        ['static-width', { title: 'Team', useStaticWidth: true }],
        ['ai-enabled', { title: 'Team', aiEnabled: true }],
      ];

      for (const [variant, args] of cases) {
        test(variant, async function (this: RenderingTestContext, assert) {
          const {
            title,
            description,
            stickyHeader,
            useStaticWidth,
            aiEnabled,
          } = args;

          await render(
            <template>
              <TableContainer
                @title={{title}}
                @description={{description}}
                @stickyHeader={{stickyHeader}}
                @useStaticWidth={{useStaticWidth}}
                @aiEnabled={{aiEnabled}}
                as |Table|
              >
                <Table @stickyHeader={{stickyHeader}}>
                  <Rows />
                </Table>
              </TableContainer>
            </template>,
          );
          assertDomParity(
            assert,
            tableContainerFixture,
            variant,
            this.element.firstElementChild,
          );
        });
      }

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(
          assert,
          tableContainerFixture,
          cases.map(([variant]) => variant),
        );
      });
    });

    module('Table', function () {
      const sizes = ['xs', 'sm', 'md', 'lg', 'xl'] as const;

      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><Rows /></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableFixture,
          'default',
          this.element.firstElementChild,
        );
      });

      for (const size of sizes) {
        test(`size-${size}`, async function (this: RenderingTestContext, assert) {
          await render(
            <template>
              <Table @size={{size}}><Rows /></Table>
            </template>,
          );
          assertDomParity(
            assert,
            tableFixture,
            `size-${size}`,
            this.element.firstElementChild,
          );
        });
      }

      test('zebra', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table @useZebraStyles={{true}}><Rows /></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableFixture,
          'zebra',
          this.element.firstElementChild,
        );
      });

      test('sortable', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table @isSortable={{true}}><Rows /></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableFixture,
          'sortable',
          this.element.firstElementChild,
        );
      });

      test('static-width', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table @useStaticWidth={{true}}><Rows /></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableFixture,
          'static-width',
          this.element.firstElementChild,
        );
      });

      test('sticky-header', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table @stickyHeader={{true}}><Rows /></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableFixture,
          'sticky-header',
          this.element.firstElementChild,
        );
      });

      test('overflow-menu-visible', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table @overflowMenuOnHover={{false}}><Rows /></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableFixture,
          'overflow-menu-visible',
          this.element.firstElementChild,
        );
      });

      test('auto-align', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table @experimentalAutoAlign={{true}}><Rows /></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableFixture,
          'auto-align',
          this.element.firstElementChild,
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableFixture, [
          'default',
          ...sizes.map((size) => `size-${size}`),
          'zebra',
          'sortable',
          'static-width',
          'sticky-header',
          'overflow-menu-visible',
          'auto-align',
        ]);
      });
    });

    module('TableHeader', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableHeader
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableHeaderFixture,
          'default',
          this.element.querySelector('th'),
        );
      });

      test('scope-row', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableHeader
                    @scope="row"
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableHeaderFixture,
          'scope-row',
          this.element.querySelector('th'),
        );
      });

      test('col-span', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableHeader
                    @colSpan={{2}}
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableHeaderFixture,
          'col-span',
          this.element.querySelector('th'),
        );
      });

      test('sortable', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableHeader
                    @isSortable={{true}}
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableHeaderFixture,
          'sortable',
          this.element.querySelector('th'),
        );
      });

      test('decorator', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableHeader><:default
                    >Name</:default><:decorator as |AILabel|><AILabel
                      /></:decorator></TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableHeaderFixture,
          'decorator',
          this.element.querySelector('th'),
        );
      });

      test('sortable-decorator', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableHeader
                    @isSortable={{true}}
                  ><:default>Name</:default><:decorator as |AILabel|><AILabel
                      /></:decorator></TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableHeaderFixture,
          'sortable-decorator',
          this.element.querySelector('th'),
        );
      });

      const directions = [
        ['sortable-none', 'NONE'],
        ['sortable-ascending', 'ASC'],
        ['sortable-descending', 'DESC'],
      ] as const;

      for (const [variant, sortDirection] of directions) {
        test(variant, async function (this: RenderingTestContext, assert) {
          await render(
            <template>
              <Table><TableHead><TableRow><TableHeader
                      @isSortable={{true}}
                      @isSortHeader={{true}}
                      @sortDirection={{sortDirection}}
                    >Name</TableHeader></TableRow></TableHead></Table>
            </template>,
          );
          assertDomParity(
            assert,
            tableHeaderFixture,
            variant,
            this.element.querySelector('th'),
          );
        });
      }

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableHeaderFixture, [
          'default',
          'scope-row',
          'col-span',
          'sortable',
          'sortable-none',
          'sortable-ascending',
          'sortable-descending',
          'decorator',
          'sortable-decorator',
        ]);
      });
    });

    module('TableRow', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableBody><TableRow><TableCell>Ada</TableCell><TableCell
                  >Engineer</TableCell></TableRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableRowFixture,
          'default',
          this.element.querySelector('tbody > tr'),
        );
      });

      test('selected', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableBody><TableRow @isSelected={{true}}>
                  <TableCell>Ada</TableCell>
                  <TableCell>Engineer</TableCell>
                </TableRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableRowFixture,
          'selected',
          this.element.querySelector('tbody > tr'),
        );
      });

      test('ai-label', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableBody><TableRow>
                  <:decorator as |AILabel|><AILabel
                      @ariaLabel="AI"
                    /></:decorator>
                  <:default><TableCell>Ada</TableCell><TableCell
                    >Engineer</TableCell></:default>
                </TableRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableRowFixture,
          'ai-label',
          this.element.querySelector('tbody > tr'),
        );
      });

      test('ai-label-selected', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableBody><TableRow @isSelected={{true}}>
                  <:decorator as |AILabel|><AILabel
                      @ariaLabel="AI"
                    /></:decorator>
                  <:default><TableCell>Ada</TableCell><TableCell
                    >Engineer</TableCell></:default>
                </TableRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableRowFixture,
          'ai-label-selected',
          this.element.querySelector('tbody > tr'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableRowFixture, [
          'default',
          'selected',
          'ai-label',
          'ai-label-selected',
        ]);
      });
    });

    module('TableCell', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableBody>
                <TableRow><TableCell>Ada</TableCell></TableRow>
              </TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableCellFixture,
          'default',
          this.element.querySelector('td'),
        );
      });

      test('col-span', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableBody>
                <TableRow><TableCell colspan="2">Ada</TableCell></TableRow>
              </TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableCellFixture,
          'col-span',
          this.element.querySelector('td'),
        );
      });

      test('headers', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableBody>
                <TableRow><TableCell headers="name">Ada</TableCell></TableRow>
              </TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableCellFixture,
          'headers',
          this.element.querySelector('td'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableCellFixture, [
          'default',
          'col-span',
          'headers',
        ]);
      });
    });

    module('TableExpandHeader', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}><TableCell
                  >Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandHeaderFixture,
          'default',
          this.element.querySelector('thead th.cds--table-expand'),
        );
      });

      test('enable-toggle', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader
                    @enableToggle={{true}}
                    @isExpanded={{false}}
                    @onExpand={{noop}}
                    @ariaLabel="Expand all rows"
                    @ariaControls="details"
                    @expandIconDescription="Expand"
                  /><TableHeader>Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}><TableCell
                  >Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandHeaderFixture,
          'enable-toggle',
          this.element.querySelector('thead th.cds--table-expand'),
        );
      });

      test('expanded', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader
                    @enableToggle={{true}}
                    @isExpanded={{true}}
                    @onExpand={{noop}}
                    @ariaLabel="Collapse all rows"
                  /><TableHeader>Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}><TableCell
                  >Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandHeaderFixture,
          'expanded',
          this.element.querySelector('thead th.cds--table-expand'),
        );
      });

      test('id', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader @id="toggle" /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}><TableCell
                  >Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandHeaderFixture,
          'id',
          this.element.querySelector('thead th.cds--table-expand'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableExpandHeaderFixture, [
          'default',
          'enable-toggle',
          'expanded',
          'id',
        ]);
      });
    });
    module('TableExpandRow', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}><TableCell
                  >Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandRowFixture,
          'default',
          this.element.querySelector('tbody tr[data-parent-row]'),
        );
      });

      test('expanded', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow
                  @onExpand={{noop}}
                  @isExpanded={{true}}
                ><TableCell>Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandRowFixture,
          'expanded',
          this.element.querySelector('tbody tr[data-parent-row]'),
        );
      });

      test('selected', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow
                  @onExpand={{noop}}
                  @isSelected={{true}}
                ><TableCell>Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandRowFixture,
          'selected',
          this.element.querySelector('tbody tr[data-parent-row]'),
        );
      });

      test('labelled', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow
                  @onExpand={{noop}}
                  @ariaLabel="Expand Ada"
                  @ariaControls="details"
                  @expandIconDescription="Expand"
                ><TableCell>Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandRowFixture,
          'labelled',
          this.element.querySelector('tbody tr[data-parent-row]'),
        );
      });

      test('expand-header', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow
                  @onExpand={{noop}}
                  @expandHeader="toggle"
                ><TableCell>Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandRowFixture,
          'expand-header',
          this.element.querySelector('tbody tr[data-parent-row]'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableExpandRowFixture, [
          'default',
          'expanded',
          'selected',
          'labelled',
          'expand-header',
        ]);
      });
    });
    module('TableExpandedRow', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}><TableCell
                  >Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandedRowFixture,
          'default',
          this.element.querySelector('tbody tr[data-child-row]'),
        );
      });

      test('class-name', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}><TableCell
                  >Ada</TableCell></TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                  class="mine"
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableExpandedRowFixture,
          'class-name',
          this.element.querySelector('tbody tr[data-child-row]'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableExpandedRowFixture, [
          'default',
          'class-name',
        ]);
      });
    });
    module('TableDecoratorRow', function () {
      test('ai-label', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table>
              <TableHead>
                <TableRow><TableExpandHeader /><TableHeader
                  >Name</TableHeader></TableRow>
              </TableHead>
              <TableBody><TableExpandRow @onExpand={{noop}}>
                  <:decorator as |AILabel|><AILabel
                      @ariaLabel="AI"
                    /></:decorator>
                  <:default><TableCell>Ada</TableCell></:default>
                </TableExpandRow><TableExpandedRow
                  @colSpan={{3}}
                >Details</TableExpandedRow></TableBody>
            </Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableDecoratorRowFixture,
          'ai-label',
          this.element.querySelector('tbody td.cds--table-column-decorator'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableDecoratorRowFixture, ['ai-label']);
      });
    });

    module('TableSelectAll', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableSelectAll
                    @id="select-all"
                    @name="select-all"
                    @onSelect={{noop}}
                  /><TableHeader
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectAllFixture,
          'default',
          this.element.querySelector('th'),
        );
      });

      test('checked', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableSelectAll
                    @id="select-all"
                    @name="select-all"
                    @onSelect={{noop}}
                    @checked={{true}}
                  /><TableHeader
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectAllFixture,
          'checked',
          this.element.querySelector('th'),
        );
      });

      test('indeterminate', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableSelectAll
                    @id="select-all"
                    @name="select-all"
                    @onSelect={{noop}}
                    @indeterminate={{true}}
                  /><TableHeader
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectAllFixture,
          'indeterminate',
          this.element.querySelector('th'),
        );
      });

      test('disabled', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableSelectAll
                    @id="select-all"
                    @name="select-all"
                    @onSelect={{noop}}
                    @disabled={{true}}
                  /><TableHeader
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectAllFixture,
          'disabled',
          this.element.querySelector('th'),
        );
      });

      test('aria-label', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableSelectAll
                    @id="select-all"
                    @name="select-all"
                    @onSelect={{noop}}
                    @ariaLabel="Select every row"
                  /><TableHeader
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectAllFixture,
          'aria-label',
          this.element.querySelector('th'),
        );
      });

      test('class-name', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableHead><TableRow><TableSelectAll
                    @id="select-all"
                    @name="select-all"
                    @onSelect={{noop}}
                    class="mine"
                  /><TableHeader
                  >Name</TableHeader></TableRow></TableHead></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectAllFixture,
          'class-name',
          this.element.querySelector('th'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableSelectAllFixture, [
          'default',
          'checked',
          'indeterminate',
          'disabled',
          'aria-label',
          'class-name',
        ]);
      });
    });

    module('TableSelectRow', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'default',
          this.element.querySelector('td'),
        );
      });

      test('checked', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                    @checked={{true}}
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'checked',
          this.element.querySelector('td'),
        );
      });

      test('disabled', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                    @disabled={{true}}
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'disabled',
          this.element.querySelector('td'),
        );
      });

      test('aria-label', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                    @ariaLabel="Select Ada"
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'aria-label',
          this.element.querySelector('td'),
        );
      });

      test('class-name', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                    class="mine"
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'class-name',
          this.element.querySelector('td'),
        );
      });

      test('radio', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                    @radio={{true}}
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'radio',
          this.element.querySelector('td'),
        );
      });

      test('radio-checked', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                    @radio={{true}}
                    @checked={{true}}
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'radio-checked',
          this.element.querySelector('td'),
        );
      });

      test('radio-aria-label', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <Table><TableBody><TableRow><TableSelectRow
                    @id="select-row"
                    @name="select-row"
                    @onSelect={{noop}}
                    @radio={{true}}
                    @ariaLabel="Select Ada"
                  /><TableCell>Ada</TableCell></TableRow></TableBody></Table>
          </template>,
        );
        assertDomParity(
          assert,
          tableSelectRowFixture,
          'radio-aria-label',
          this.element.querySelector('td'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableSelectRowFixture, [
          'default',
          'checked',
          'disabled',
          'aria-label',
          'class-name',
          'radio',
          'radio-checked',
          'radio-aria-label',
        ]);
      });
    });

    module('TableToolbar', function () {
      const sizes = ['xs', 'sm', 'lg'] as const;

      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <TableToolbar as |Content|><Content /></TableToolbar>
          </template>,
        );
        assertDomParity(
          assert,
          tableToolbarFixture,
          'default',
          this.element.firstElementChild,
        );
      });

      for (const size of sizes) {
        test(`size-${size}`, async function (this: RenderingTestContext, assert) {
          await render(
            <template>
              <TableToolbar @size={{size}} as |Content|><Content
                /></TableToolbar>
            </template>,
          );
          assertDomParity(
            assert,
            tableToolbarFixture,
            `size-${size}`,
            this.element.firstElementChild,
          );
        });
      }

      test('aria-label', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <TableToolbar
              aria-label="Load balancer actions"
              as |Content|
            ><Content /></TableToolbar>
          </template>,
        );
        assertDomParity(
          assert,
          tableToolbarFixture,
          'aria-label',
          this.element.firstElementChild,
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableToolbarFixture, [
          'default',
          'size-xs',
          'size-sm',
          'size-lg',
          'aria-label',
        ]);
      });
    });

    module('TableToolbarContent', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <TableToolbar as |Content|><Content>
                <TableActionList />
              </Content></TableToolbar>
          </template>,
        );
        assertDomParity(
          assert,
          tableToolbarContentFixture,
          'default',
          this.element.querySelector('.cds--toolbar-content'),
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableToolbarContentFixture, ['default']);
      });
    });

    module('TableActionList', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <TableActionList>Actions</TableActionList>
          </template>,
        );
        assertDomParity(
          assert,
          tableActionListFixture,
          'default',
          this.element.firstElementChild,
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableActionListFixture, ['default']);
      });
    });

    module('TableToolbarSearch', function () {
      const variants: Record<
        string,
        TableToolbarSearchSignature['Args'] & {
          placeholder?: string;
          toolbar?: boolean;
        }
      > = {
        default: {},
        persistent: { persistent: true },
        expanded: { expanded: true },
        'default-expanded': { defaultExpanded: true },
        disabled: { disabled: true },
        'default-value': { defaultValue: 'Load' },
        'collapsed-value': { expanded: false, defaultValue: 'Load' },
        'size-sm': { size: 'sm' },
        'label-text': { labelText: 'Filter balancers' },
        placeholder: { placeholder: 'Find a balancer' },
        id: { id: 'filter' },
        'search-container-class': { searchContainerClass: 'custom-search' },
        'class-name': { className: 'custom-class' },
        'in-toolbar-size-sm': { toolbar: true },
      };

      for (const [variant, props] of Object.entries(variants)) {
        test(variant, async function (this: RenderingTestContext, assert) {
          const size = props.toolbar ? 'sm' : undefined;

          await render(
            <template>
              <TableToolbar @size={{size}} as |Content|>
                <Content as |Search|>
                  {{~#let
                    (component
                      Search
                      className=props.className
                      defaultExpanded=props.defaultExpanded
                      defaultValue=props.defaultValue
                      disabled=props.disabled
                      expanded=props.expanded
                      id=props.id
                      labelText=props.labelText
                      persistent=props.persistent
                      searchContainerClass=props.searchContainerClass
                      size=props.size
                    )
                    as |ToolbarSearch|
                  ~}}
                    {{! Without a placeholder, keep the search's own. }}
                    {{~#if props.placeholder~}}
                      <ToolbarSearch placeholder={{props.placeholder}} />
                    {{~else~}}
                      <ToolbarSearch />
                    {{~/if~}}
                  {{~/let~}}
                </Content>
              </TableToolbar>
            </template>,
          );
          assertDomParity(
            assert,
            tableToolbarSearchFixture,
            variant,
            this.element.querySelector('.cds--search'),
          );
        });
      }

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(
          assert,
          tableToolbarSearchFixture,
          Object.keys(variants),
        );
      });
    });

    module('TableToolbarMenu', function () {
      const variants: Record<
        string,
        TableToolbarMenuSignature['Args'] & {
          root: 'trigger' | 'menu';
        }
      > = {
        trigger: { root: 'trigger' },
        'trigger-size-sm': { size: 'sm', root: 'trigger' },
        'trigger-icon-description': {
          iconDescription: 'Table settings',
          root: 'trigger',
        },
        'trigger-disabled': { disabled: true, root: 'trigger' },
        open: { open: true, root: 'menu' },
        'open-menu-options-class': {
          open: true,
          menuOptionsClass: 'custom-menu',
          root: 'menu',
        },
      };

      for (const [variant, props] of Object.entries(variants)) {
        test(variant, async function (this: RenderingTestContext, assert) {
          await render(
            <template>
              <TableToolbarMenu
                @ariaLabel="Toolbar menu"
                @disabled={{props.disabled}}
                @iconDescription={{props.iconDescription}}
                @menuOptionsClass={{props.menuOptionsClass}}
                @open={{props.open}}
                @size={{props.size}}
                as |Action|
              >
                <Action>Refresh data</Action>
                <Action>Download</Action>
              </TableToolbarMenu>
            </template>,
          );
          const root = {
            trigger: 'button.cds--overflow-menu',
            menu: '.cds--overflow-menu-options',
          };

          assertDomParity(
            assert,
            tableToolbarMenuFixture,
            variant,
            document.querySelector(root[props.root]),
            this.element as Element,
          );
        });
      }

      test('trigger-class-name', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <TableToolbarMenu class="custom-class" as |Action|>
              <Action>Refresh data</Action>
            </TableToolbarMenu>
          </template>,
        );
        assertDomParity(
          assert,
          tableToolbarMenuFixture,
          'trigger-class-name',
          document.querySelector('button.cds--overflow-menu'),
          this.element as Element,
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableToolbarMenuFixture, [
          ...Object.keys(variants),
          'trigger-class-name',
        ]);
      });
    });

    module('TableToolbarAction', function () {
      test('default', async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <TableToolbarMenu
              @ariaLabel="Toolbar menu"
              @open={{true}}
              as |Action|
            ><Action>Refresh data</Action><Action
              >Download</Action></TableToolbarMenu>
          </template>,
        );
        assertDomParity(
          assert,
          tableToolbarActionFixture,
          'default',
          document.querySelector('.cds--overflow-menu-options li'),
          this.element as Element,
        );
      });

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(assert, tableToolbarActionFixture, ['default']);
      });
    });

    module('TableBatchActions', function () {
      const variants: Record<
        string,
        Omit<
          TableBatchActionsSignature['Args'],
          'onCancel' | 'totalSelected'
        > & {
          totalSelected?: number;
          className?: string;
          selectAll?: boolean;
        }
      > = {
        default: {},
        active: { shouldShowBatchActions: true, totalSelected: 2 },
        'one-selected': { shouldShowBatchActions: true, totalSelected: 1 },
        'select-all': {
          shouldShowBatchActions: true,
          totalSelected: 2,
          totalCount: 8,
          selectAll: true,
        },
        'class-name': {
          className: 'custom-class',
          shouldShowBatchActions: true,
          totalSelected: 2,
        },
      };

      for (const [variant, props] of Object.entries(variants)) {
        test(variant, async function (this: RenderingTestContext, assert) {
          const selectAll = props.selectAll ? noop : undefined;
          const total = props.totalSelected ?? 0;

          await render(
            <template>
              <TableBatchActions
                class={{props.className}}
                @onCancel={{noop}}
                @onSelectAll={{selectAll}}
                @shouldShowBatchActions={{props.shouldShowBatchActions}}
                @totalCount={{props.totalCount}}
                @totalSelected={{total}}
              >
                <TableBatchAction>Add</TableBatchAction>
              </TableBatchActions>
            </template>,
          );
          assertDomParity(
            assert,
            tableBatchActionsFixture,
            variant,
            this.element.firstElementChild,
          );
        });
      }

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(
          assert,
          tableBatchActionsFixture,
          Object.keys(variants),
        );
      });
    });

    module('TableBatchAction', function () {
      const variants: Record<string, TableBatchActionSignature['Args']> = {
        default: {},
        'kind-secondary': { kind: 'secondary' },
        'size-sm': { size: 'sm' },
        disabled: { disabled: true },
        'icon-description': { hasIconOnly: true, iconDescription: 'Add item' },
      };

      for (const [variant, props] of Object.entries(variants)) {
        test(variant, async function (this: RenderingTestContext, assert) {
          await render(
            <template>
              <TableBatchAction
                @disabled={{props.disabled}}
                @hasIconOnly={{props.hasIconOnly}}
                @iconDescription={{props.iconDescription}}
                @kind={{props.kind}}
                @size={{props.size}}
              >Add</TableBatchAction>
            </template>,
          );
          assertDomParity(
            assert,
            tableBatchActionFixture,
            variant,
            this.element.firstElementChild,
          );
        });
      }

      test('every fixture variant is covered', function (assert) {
        assertFullCoverage(
          assert,
          tableBatchActionFixture,
          Object.keys(variants),
        );
      });
    });
  });

  module('PageHeader', function (hooks) {
    // No observer reports anything clipped, as in the fixtures' generator:
    // here that depends on when its callback lands.
    let original: typeof IntersectionObserver;

    hooks.beforeEach(function () {
      original = window.IntersectionObserver;
      window.IntersectionObserver = class {
        observe() {}
        unobserve() {}
        disconnect() {}
        takeRecords() {
          return [];
        }
      } as unknown as typeof IntersectionObserver;
    });
    hooks.afterEach(function () {
      window.IntersectionObserver = original;
    });

    const noActions: never[] = [];
    const OverflowBreadcrumb: TOC<{
      Element: HTMLLIElement;
      Args: { hiddenBreadcrumbs: HTMLElement[] };
    }> = <template>
      <BreadcrumbItem
        data-floating-menu-container="true"
        ...attributes
      >Overflow</BreadcrumbItem>
    </template>;
    const Icon16: TOC<{ Element: SVGSVGElement }> = <template>
      <svg width="16" height="16" ...attributes></svg>
    </template>;
    const Icon32: TOC<{ Element: SVGSVGElement }> = <template>
      <svg width="32" height="32" ...attributes></svg>
    </template>;
    const actions = ['one', 'two'].map((id) => ({
      id,
      onClick: noop,
      body: <template>
        <button type="button" class="cds--btn" ...attributes>{{id}}</button>
      </template> as TOC<{ Element: HTMLButtonElement }>,
      menuItem: { label: id },
    }));

    test('content', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|>
            <PageHeader.Content @title="Virtual machine">
              <PageHeader.ContentText @subtitle="Subtitle">Some text</PageHeader.ContentText>
            </PageHeader.Content>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'content',
        this.element.firstElementChild,
      );
    });

    test('breadcrumb-bar', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader @fullWidthGrid="xl" @narrowGrid={{true}} as |PageHeader|>
            <PageHeader.BreadcrumbBar
              @border={{false}}
              @renderIcon={{Icon16}}
              @pageActionsFlush={{true}}
            >
              <:default>
                <PageHeader.BreadcrumbOverflow
                  @noTrailingSlash={{true}}
                  @renderOverflowBreadcrumb={{OverflowBreadcrumb}}
                  as |BreadcrumbItem TitleBreadcrumb|
                >
                  <BreadcrumbItem @href="/1">Breadcrumb 1</BreadcrumbItem>
                  <BreadcrumbItem @href="/2">Breadcrumb 2</BreadcrumbItem>
                  <TitleBreadcrumb data-fixed="true">Virtual machine</TitleBreadcrumb>
                </PageHeader.BreadcrumbOverflow>
              </:default>
              <:pageActions><div>Page actions</div></:pageActions>
            </PageHeader.BreadcrumbBar>
            <PageHeader.Content
              @title="Virtual machine"
              @titleAs="h2"
              @renderIcon={{Icon32}}
            >
              <:contextualActions><Tag
                  @type="blue"
                >Tag</Tag></:contextualActions>
            </PageHeader.Content>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'breadcrumb-bar',
        this.element.firstElementChild,
      );
    });

    test('tab-bar', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|>
            <PageHeader.Content @title="Virtual machine" @titleTruncate={{1}} />
            <PageHeader.TabBar @disableStickyTabBar={{true}}>
              <:default><div class="tabs">Tabs</div></:default>
              <:tags><div class="tags">Tags</div></:tags>
              <:scroller><div class="scroller">Scroller</div></:scroller>
            </PageHeader.TabBar>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'tab-bar',
        this.element.firstElementChild,
      );
    });

    test('tab-bar-without-tags', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|>
            <PageHeader.TabBar><div class="tabs">Tabs</div></PageHeader.TabBar>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'tab-bar-without-tags',
        this.element.firstElementChild,
      );
    });

    test('hero-image', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|>
            <PageHeader.HeroImage @objectFit="contain">
              <img src="hero.jpg" alt="Hero" />
            </PageHeader.HeroImage>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'hero-image',
        this.element.firstElementChild,
      );
    });

    test('scroll-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|><PageHeader.ScrollButton /></PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'scroll-button',
        this.element.firstElementChild,
      );
    });

    test('content-page-actions', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|>
            <PageHeader.Content @title="Virtual machine">
              <:pageActions>
                <PageHeader.ContentPageActions
                  @menuButtonLabel="Actions"
                  @actions={{actions}}
                />
              </:pageActions>
            </PageHeader.Content>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'content-page-actions',
        this.element.firstElementChild,
      );
    });

    test('breadcrumb-page-actions', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|>
            <PageHeader.BreadcrumbBar>
              <:pageActions>
                <PageHeader.BreadcrumbPageActions
                  @actions={{noActions}}
                  @buttonSize="sm"
                  @overflowMenuLabel="More"
                />
              </:pageActions>
            </PageHeader.BreadcrumbBar>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'breadcrumb-page-actions',
        this.element.firstElementChild,
      );
    });

    test('tag-overflow', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <PageHeader as |PageHeader|>
            <PageHeader.TabBar>
              <:default><div class="tabs">Tabs</div></:default>
              <:tags>
                <PageHeader.TagOverflow>
                  <:default>
                    <span id="tag-1">Tag 1</span>
                    <span id="tag-2">Tag 2</span>
                  </:default>
                  <:renderOverflowTag as |hidden toggle open triggerId|>
                    <button
                      id={{triggerId}}
                      type="button"
                      aria-expanded={{if open "true" "false"}}
                      {{on "click" toggle}}
                    >{{concat "+" hidden.length}}</button>
                  </:renderOverflowTag>
                  <:renderPopoverContent></:renderPopoverContent>
                </PageHeader.TagOverflow>
              </:tags>
            </PageHeader.TabBar>
          </PageHeader>
        </template>,
      );
      assertDomParity(
        assert,
        pageHeaderFixture,
        'tag-overflow',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, pageHeaderFixture, [
        'content',
        'breadcrumb-bar',
        'tab-bar',
        'tab-bar-without-tags',
        'hero-image',
        'scroll-button',
        'content-page-actions',
        'breadcrumb-page-actions',
        'tag-overflow',
      ]);
    });
  });

  module('TruncatedText', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template><TruncatedText @value="Virtual machine" /></template>,
      );
      assertDomParity(
        assert,
        truncatedTextFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('lines', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TruncatedText @value="Virtual machine" @lines={{3}} />
        </template>,
      );
      assertDomParity(
        assert,
        truncatedTextFixture,
        'lines',
        this.element.firstElementChild,
      );
    });

    test('expand', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TruncatedText
            @value="Virtual machine"
            @type="expand"
            @expandLabel="View more"
            @collapseLabel="View less"
          />
        </template>,
      );
      assertDomParity(
        assert,
        truncatedTextFixture,
        'expand',
        this.element.firstElementChild,
      );
    });

    test('id-and-class', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <TruncatedText
            @value="Virtual machine"
            @id="example-id"
            class="custom-class"
          />
        </template>,
      );
      assertDomParity(
        assert,
        truncatedTextFixture,
        'id-and-class',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, truncatedTextFixture, [
        'default',
        'lines',
        'expand',
        'id-and-class',
      ]);
    });
  });

  module('Header', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Header aria-label="Platform">Header</Header>
        </template>,
      );
      assertDomParity(
        assert,
        headerFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerFixture, ['default']);
    });
  });

  module('HeaderGlobalAction', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction @ariaLabel="Notifications"><Notification
              @size={{20}}
            /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            @isActive={{true}}
          ><Notification @size={{20}} /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('align-start', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            @tooltipAlignment="start"
          ><Notification @size={{20}} /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'align-start',
        this.element.firstElementChild,
      );
    });

    test('align-end', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            @tooltipAlignment="end"
          ><Notification @size={{20}} /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'align-end',
        this.element.firstElementChild,
      );
    });

    test('low-contrast', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            @tooltipHighContrast={{false}}
          ><Notification @size={{20}} /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'low-contrast',
        this.element.firstElementChild,
      );
    });

    test('drop-shadow', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            @tooltipDropShadow={{true}}
          ><Notification @size={{20}} /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'drop-shadow',
        this.element.firstElementChild,
      );
    });

    test('badge-dot', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            @badgeCount={{0}}
          ><Notification @size={{20}} /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'badge-dot',
        this.element.firstElementChild,
      );
    });

    test('badge-count', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            @badgeCount={{4}}
          ><Notification @size={{20}} /></HeaderGlobalAction>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalActionFixture,
        'badge-count',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerGlobalActionFixture, [
        'default',
        'active',
        'align-start',
        'align-end',
        'low-contrast',
        'drop-shadow',
        'badge-dot',
        'badge-count',
      ]);
    });
  });

  module('HeaderGlobalBar', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderGlobalBar>Actions</HeaderGlobalBar>
        </template>,
      );
      assertDomParity(
        assert,
        headerGlobalBarFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerGlobalBarFixture, ['default']);
    });
  });

  module('HeaderMenu', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenu
            @menuLinkName="Menu"
            @ariaLabel="Products"
            as |HeaderMenuItem|
          ><HeaderMenuItem @href="#">Item</HeaderMenuItem></HeaderMenu>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('labelled-by', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenu
            @menuLinkName="Menu"
            @ariaLabelledBy="Products"
            as |HeaderMenuItem|
          ><HeaderMenuItem @href="#">Item</HeaderMenuItem></HeaderMenu>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuFixture,
        'labelled-by',
        this.element.firstElementChild,
      );
    });

    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenu
            @menuLinkName="Menu"
            @ariaLabel="Products"
            @isActive={{true}}
            as |HeaderMenuItem|
          ><HeaderMenuItem @href="#">Item</HeaderMenuItem></HeaderMenu>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('current-item', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenu
            @menuLinkName="Menu"
            @ariaLabel="Products"
            as |HeaderMenuItem|
          ><HeaderMenuItem
              @href="#"
              @isActive={{true}}
            >Item</HeaderMenuItem></HeaderMenu>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuFixture,
        'current-item',
        this.element.firstElementChild,
      );
    });

    test('menu-content', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenu
            @menuLinkName="Menu"
            @ariaLabel="Products"
            @renderMenuContent={{Add}}
            as |HeaderMenuItem|
          ><HeaderMenuItem @href="#">Item</HeaderMenuItem></HeaderMenu>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuFixture,
        'menu-content',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerMenuFixture, [
        'default',
        'labelled-by',
        'active',
        'current-item',
        'menu-content',
      ]);
    });
  });

  module('HeaderMenuButton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template><HeaderMenuButton @ariaLabel="Open menu" /></template>,
      );
      assertDomParity(
        assert,
        headerMenuButtonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuButton @ariaLabel="Open menu" @isActive={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuButtonFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('collapsible', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuButton @ariaLabel="Open menu" @isCollapsible={{true}} />
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuButtonFixture,
        'collapsible',
        this.element.firstElementChild,
      );
    });

    test('menu-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuButton
            @ariaLabel="Open menu"
            @renderMenuIcon={{Add}}
            @renderCloseIcon={{Chat}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuButtonFixture,
        'menu-icon',
        this.element.firstElementChild,
      );
    });

    test('close-icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuButton
            @ariaLabel="Open menu"
            @isActive={{true}}
            @renderMenuIcon={{Add}}
            @renderCloseIcon={{Chat}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuButtonFixture,
        'close-icon',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerMenuButtonFixture, [
        'default',
        'active',
        'collapsible',
        'menu-icon',
        'close-icon',
      ]);
    });
  });

  module('HeaderMenuItem', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuItem @href="#">Link</HeaderMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuItemFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuItem @href="#" @isActive={{true}}>Link</HeaderMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuItemFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('active-aria-current-page', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuItem
            @href="#"
            @isActive={{true}}
            @ariaCurrent="page"
          >Link</HeaderMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuItemFixture,
        'active-aria-current-page',
        this.element.firstElementChild,
      );
    });

    test('li-class-and-role', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuItem
            @href="#"
            @className="custom"
            @role="none"
          >Link</HeaderMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuItemFixture,
        'li-class-and-role',
        this.element.firstElementChild,
      );
    });

    test('as-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderMenuItem @as="button">Link</HeaderMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        headerMenuItemFixture,
        'as-button',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerMenuItemFixture, [
        'default',
        'active',
        'active-aria-current-page',
        'li-class-and-role',
        'as-button',
      ]);
    });
  });

  module('HeaderName', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderName @href="#">Platform</HeaderName>
        </template>,
      );
      assertDomParity(
        assert,
        headerNameFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('prefix', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderName @href="#" @prefix="Acme">Platform</HeaderName>
        </template>,
      );
      assertDomParity(
        assert,
        headerNameFixture,
        'prefix',
        this.element.firstElementChild,
      );
    });

    test('no-prefix', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderName @href="#" @prefix="">Platform</HeaderName>
        </template>,
      );
      assertDomParity(
        assert,
        headerNameFixture,
        'no-prefix',
        this.element.firstElementChild,
      );
    });

    test('as-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderName @as="button">Platform</HeaderName>
        </template>,
      );
      assertDomParity(
        assert,
        headerNameFixture,
        'as-button',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerNameFixture, [
        'default',
        'prefix',
        'no-prefix',
        'as-button',
      ]);
    });
  });

  module('HeaderNavigation', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderNavigation aria-label="Platform"><HeaderMenuItem
              @href="#"
            >Link</HeaderMenuItem></HeaderNavigation>
        </template>,
      );
      assertDomParity(
        assert,
        headerNavigationFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerNavigationFixture, ['default']);
    });
  });

  module('HeaderPanel', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderPanel>Panel</HeaderPanel>
        </template>,
      );
      assertDomParity(
        assert,
        headerPanelFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderPanel @expanded={{true}}>Panel</HeaderPanel>
        </template>,
      );
      assertDomParity(
        assert,
        headerPanelFixture,
        'expanded',
        this.element.firstElementChild,
      );
    });

    test('switcher-expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderPanel @expanded={{true}} as |Switcher|><Switcher
              aria-label="Products"
              @expanded={{true}}
              as |SwitcherItem|
            ><SwitcherItem
                aria-label="One"
                @href="#"
              >One</SwitcherItem><SwitcherDivider /><SwitcherItem
                aria-label="Two"
                @href="#"
                @isSelected={{true}}
              >Two</SwitcherItem></Switcher></HeaderPanel>
        </template>,
      );
      assertDomParity(
        assert,
        headerPanelFixture,
        'switcher-expanded',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerPanelFixture, [
        'default',
        'expanded',
        'switcher-expanded',
      ]);
    });
  });

  module('HeaderSideNavItems', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderSideNavItems><HeaderMenuItem
              @href="#"
            >Link</HeaderMenuItem></HeaderSideNavItems>
        </template>,
      );
      assertDomParity(
        assert,
        headerSideNavItemsFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('divider', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <HeaderSideNavItems @hasDivider={{true}}><HeaderMenuItem
              @href="#"
            >Link</HeaderMenuItem></HeaderSideNavItems>
        </template>,
      );
      assertDomParity(
        assert,
        headerSideNavItemsFixture,
        'divider',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, headerSideNavItemsFixture, [
        'default',
        'divider',
      ]);
    });
  });

  module('SkipToContent', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SkipToContent /></template>);
      assertDomParity(
        assert,
        skipToContentFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('text-and-href', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SkipToContent href="#content" tabindex="-1">Skip</SkipToContent>
        </template>,
      );
      assertDomParity(
        assert,
        skipToContentFixture,
        'text-and-href',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, skipToContentFixture, [
        'default',
        'text-and-href',
      ]);
    });
  });

  module('Content', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Content>Content</Content>
        </template>,
      );
      assertDomParity(
        assert,
        contentFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('tag-name', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Content @tagName="div">Content</Content>
        </template>,
      );
      assertDomParity(
        assert,
        contentFixture,
        'tag-name',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, contentFixture, ['default', 'tag-name']);
    });
  });

  module('Switcher', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Switcher aria-label="Products" as |SwitcherItem|><SwitcherItem
              aria-label="One"
              @href="#"
            >One</SwitcherItem><SwitcherDivider /><SwitcherItem
              aria-label="Two"
              @href="#"
              @isSelected={{true}}
            >Two</SwitcherItem></Switcher>
        </template>,
      );
      assertDomParity(
        assert,
        switcherFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <Switcher
            aria-label="Products"
            @expanded={{true}}
            as |SwitcherItem|
          ><SwitcherItem
              aria-label="One"
              @href="#"
            >One</SwitcherItem><SwitcherDivider /><SwitcherItem
              aria-label="Two"
              @href="#"
              @isSelected={{true}}
            >Two</SwitcherItem></Switcher>
        </template>,
      );
      assertDomParity(
        assert,
        switcherFixture,
        'expanded',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, switcherFixture, ['default', 'expanded']);
    });
  });

  module('SwitcherItem', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SwitcherItem aria-label="One" @href="#">One</SwitcherItem>
        </template>,
      );
      assertDomParity(
        assert,
        switcherItemFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('selected', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SwitcherItem
            aria-label="One"
            @href="#"
            @isSelected={{true}}
          >One</SwitcherItem>
        </template>,
      );
      assertDomParity(
        assert,
        switcherItemFixture,
        'selected',
        this.element.firstElementChild,
      );
    });

    test('li-class', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SwitcherItem
            aria-label="One"
            @href="#"
            @className="custom"
          >One</SwitcherItem>
        </template>,
      );
      assertDomParity(
        assert,
        switcherItemFixture,
        'li-class',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, switcherItemFixture, [
        'default',
        'selected',
        'li-class',
      ]);
    });
  });

  module('SwitcherDivider', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SwitcherDivider /></template>);
      assertDomParity(
        assert,
        switcherDividerFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, switcherDividerFixture, ['default']);
    });
  });

  module('SideNav', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @expanded={{true}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'expanded',
        this.element.firstElementChild,
      );
    });

    test('default-expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @defaultExpanded={{true}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'default-expanded',
        this.element.firstElementChild,
      );
    });

    test('fixed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @isFixedNav={{true}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'fixed',
        this.element.firstElementChild,
      );
    });

    test('fixed-expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @isFixedNav={{true}}
              @expanded={{true}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'fixed-expanded',
        this.element.firstElementChild,
      );
    });

    test('rail', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @isRail={{true}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'rail',
        this.element.firstElementChild,
      );
    });

    test('rail-expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @isRail={{true}}
              @expanded={{true}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'rail-expanded',
        this.element.firstElementChild,
      );
    });

    test('not-child-of-header', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @isChildOfHeader={{false}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'not-child-of-header',
        this.element.firstElementChild,
      );
    });

    test('not-persistent', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <div><SideNav
              aria-label="Side navigation"
              @isPersistent={{false}}
              as |SideNavItems|
            ><SideNavItems as |SideNavLink|><SideNavLink
                  @href="#"
                >Link</SideNavLink></SideNavItems></SideNav></div>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFixture,
        'not-persistent',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavFixture, [
        'default',
        'expanded',
        'default-expanded',
        'fixed',
        'fixed-expanded',
        'rail',
        'rail-expanded',
        'not-child-of-header',
        'not-persistent',
      ]);
    });
  });

  module('SideNavItems', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavItems as |SideNavLink|><SideNavLink
              @href="#"
            >Link</SideNavLink></SideNavItems>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavItemsFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavItems
            @isSideNavExpanded={{true}}
            as |SideNavLink|
          ><SideNavLink @href="#">Link</SideNavLink></SideNavItems>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavItemsFixture,
        'expanded',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavItemsFixture, ['default', 'expanded']);
    });
  });

  module('SideNavLink', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavLink @href="#">Link</SideNavLink>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavLinkFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavLink @href="#" @isSideNavExpanded={{true}}>Link</SideNavLink>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavLinkFixture,
        'expanded',
        this.element.firstElementChild,
      );
    });

    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavLink @href="#" @isActive={{true}}>Link</SideNavLink>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavLinkFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('large', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavLink @href="#" @large={{true}}>Link</SideNavLink>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavLinkFixture,
        'large',
        this.element.firstElementChild,
      );
    });

    test('icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavLink @href="#" @renderIcon={{Add}}>Link</SideNavLink>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavLinkFixture,
        'icon',
        this.element.firstElementChild,
      );
    });

    test('as-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavLink @as="button">Link</SideNavLink>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavLinkFixture,
        'as-button',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavLinkFixture, [
        'default',
        'expanded',
        'active',
        'large',
        'icon',
        'as-button',
      ]);
    });
  });

  module('SideNavMenu', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu @title="Menu" as |SideNavMenuItem|><SideNavMenuItem
              @href="#"
            >Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('side-nav-expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu
            @title="Menu"
            @isSideNavExpanded={{true}}
            as |SideNavMenuItem|
          ><SideNavMenuItem @href="#">Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'side-nav-expanded',
        this.element.firstElementChild,
      );
    });

    test('open', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu
            @title="Menu"
            @defaultExpanded={{true}}
            as |SideNavMenuItem|
          ><SideNavMenuItem @href="#">Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'open',
        this.element.firstElementChild,
      );
    });

    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu
            @title="Menu"
            @isActive={{true}}
            as |SideNavMenuItem|
          ><SideNavMenuItem @href="#">Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('large', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu
            @title="Menu"
            @large={{true}}
            as |SideNavMenuItem|
          ><SideNavMenuItem @href="#">Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'large',
        this.element.firstElementChild,
      );
    });

    test('icon', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu
            @title="Menu"
            @renderIcon={{Add}}
            as |SideNavMenuItem|
          ><SideNavMenuItem @href="#">Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'icon',
        this.element.firstElementChild,
      );
    });

    test('tab-index', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu
            @title="Menu"
            @tabIndex={{0}}
            as |SideNavMenuItem|
          ><SideNavMenuItem @href="#">Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'tab-index',
        this.element.firstElementChild,
      );
    });

    test('current-item', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu @title="Menu" as |SideNavMenuItem|><SideNavMenuItem
              @href="#"
              @isActive={{true}}
            >Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'current-item',
        this.element.firstElementChild,
      );
    });

    test('aria-current-item', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenu @title="Menu" as |SideNavMenuItem|><SideNavMenuItem
              @href="#"
              @ariaCurrent="page"
            >Item</SideNavMenuItem></SideNavMenu>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuFixture,
        'aria-current-item',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavMenuFixture, [
        'default',
        'side-nav-expanded',
        'open',
        'active',
        'large',
        'icon',
        'tab-index',
        'current-item',
        'aria-current-item',
      ]);
    });
  });

  module('SideNavMenuItem', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenuItem @href="#">Item</SideNavMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuItemFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('active', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenuItem @href="#" @isActive={{true}}>Item</SideNavMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuItemFixture,
        'active',
        this.element.firstElementChild,
      );
    });

    test('li-class', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenuItem @href="#" @className="custom">Item</SideNavMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuItemFixture,
        'li-class',
        this.element.firstElementChild,
      );
    });

    test('as-button', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenuItem @as="button">Item</SideNavMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuItemFixture,
        'as-button',
        this.element.firstElementChild,
      );
    });

    test('aria-current', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavMenuItem @href="#" @ariaCurrent="page">Item</SideNavMenuItem>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavMenuItemFixture,
        'aria-current',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavMenuItemFixture, [
        'default',
        'active',
        'li-class',
        'as-button',
        'aria-current',
      ]);
    });
  });

  module('SideNavDetails', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavDetails @title="Title">Details</SideNavDetails>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavDetailsFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavDetailsFixture, ['default']);
    });
  });

  module('SideNavDivider', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SideNavDivider /></template>);
      assertDomParity(
        assert,
        sideNavDividerFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavDividerFixture, ['default']);
    });
  });

  module('SideNavFooter', function () {
    test('collapsed', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavFooter @expanded={{false}} @onToggle={{noop}} />
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFooterFixture,
        'collapsed',
        this.element.firstElementChild,
      );
    });

    test('expanded', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavFooter @expanded={{true}} @onToggle={{noop}} />
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFooterFixture,
        'expanded',
        this.element.firstElementChild,
      );
    });

    test('assistive-text', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavFooter
            @expanded={{false}}
            @assistiveText="Toggle navigation"
            @onToggle={{noop}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        sideNavFooterFixture,
        'assistive-text',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavFooterFixture, [
        'collapsed',
        'expanded',
        'assistive-text',
      ]);
    });
  });

  module('SideNavHeader', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavHeader @renderIcon={{Add}}>Header</SideNavHeader>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavHeaderFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavHeaderFixture, ['default']);
    });
  });

  module('SideNavIcon', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavIcon><Add /></SideNavIcon>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavIconFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavIcon @small={{true}}><Add /></SideNavIcon>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavIconFixture,
        'small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavIconFixture, ['default', 'small']);
    });
  });

  module('SideNavItem', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavItem>Item</SideNavItem>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavItemFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('large', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavItem @large={{true}}>Item</SideNavItem>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavItemFixture,
        'large',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavItemFixture, ['default', 'large']);
    });
  });

  module('SideNavLinkText', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavLinkText>Text</SideNavLinkText>
        </template>,
      );
      assertDomParity(
        assert,
        sideNavLinkTextFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavLinkTextFixture, ['default']);
    });
  });

  module('SideNavSwitcher', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <SideNavSwitcher @labelText="Switcher" @options={{switcherOptions}} />
        </template>,
      );
      assertDomParity(
        assert,
        sideNavSwitcherFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, sideNavSwitcherFixture, ['default']);
    });
  });

  module('AccordionSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><AccordionSkeleton /></template>);
      assertDomParity(
        assert,
        accordionSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('align-start', async function (this: RenderingTestContext, assert) {
      await render(<template><AccordionSkeleton @align="start" /></template>);
      assertDomParity(
        assert,
        accordionSkeletonFixture,
        'align-start',
        this.element.firstElementChild,
      );
    });

    test('flush', async function (this: RenderingTestContext, assert) {
      await render(
        <template><AccordionSkeleton @isFlush={{true}} /></template>,
      );
      assertDomParity(
        assert,
        accordionSkeletonFixture,
        'flush',
        this.element.firstElementChild,
      );
    });

    test('flush-align-start', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AccordionSkeleton @isFlush={{true}} @align="start" />
        </template>,
      );
      assertDomParity(
        assert,
        accordionSkeletonFixture,
        'flush-align-start',
        this.element.firstElementChild,
      );
    });

    test('closed', async function (this: RenderingTestContext, assert) {
      await render(<template><AccordionSkeleton @open={{false}} /></template>);
      assertDomParity(
        assert,
        accordionSkeletonFixture,
        'closed',
        this.element.firstElementChild,
      );
    });

    test('count', async function (this: RenderingTestContext, assert) {
      await render(<template><AccordionSkeleton @count={{2}} /></template>);
      assertDomParity(
        assert,
        accordionSkeletonFixture,
        'count',
        this.element.firstElementChild,
      );
    });

    test('ordered', async function (this: RenderingTestContext, assert) {
      await render(
        <template><AccordionSkeleton @ordered={{true}} /></template>,
      );
      assertDomParity(
        assert,
        accordionSkeletonFixture,
        'ordered',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, accordionSkeletonFixture, [
        'default',
        'align-start',
        'flush',
        'flush-align-start',
        'closed',
        'count',
        'ordered',
      ]);
    });
  });

  module('AISkeletonIcon', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><AISkeletonIcon /></template>);
      assertDomParity(
        assert,
        aiSkeletonIconFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, aiSkeletonIconFixture, ['default']);
    });
  });

  module('AISkeletonPlaceholder', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><AISkeletonPlaceholder /></template>);
      assertDomParity(
        assert,
        aiSkeletonPlaceholderFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, aiSkeletonPlaceholderFixture, ['default']);
    });
  });

  module('AISkeletonText', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><AISkeletonText /></template>);
      assertDomParity(
        assert,
        aiSkeletonTextFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('heading', async function (this: RenderingTestContext, assert) {
      await render(<template><AISkeletonText @heading={{true}} /></template>);
      assertDomParity(
        assert,
        aiSkeletonTextFixture,
        'heading',
        this.element.firstElementChild,
      );
    });

    test('paragraph', async function (this: RenderingTestContext, assert) {
      await render(<template><AISkeletonText @paragraph={{true}} /></template>);
      assertDomParity(
        assert,
        aiSkeletonTextFixture,
        'paragraph',
        this.element.firstElementChild,
      );
    });

    test('paragraph-line-count', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AISkeletonText @paragraph={{true}} @lineCount={{5}} />
        </template>,
      );
      assertDomParity(
        assert,
        aiSkeletonTextFixture,
        'paragraph-line-count',
        this.element.firstElementChild,
      );
    });

    test('width', async function (this: RenderingTestContext, assert) {
      await render(<template><AISkeletonText @width="300px" /></template>);
      assertDomParity(
        assert,
        aiSkeletonTextFixture,
        'width',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, aiSkeletonTextFixture, [
        'default',
        'heading',
        'paragraph',
        'paragraph-line-count',
        'width',
      ]);
    });
  });

  module('BreadcrumbSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><BreadcrumbSkeleton /></template>);
      assertDomParity(
        assert,
        breadcrumbSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('items', async function (this: RenderingTestContext, assert) {
      await render(<template><BreadcrumbSkeleton @items={{2}} /></template>);
      assertDomParity(
        assert,
        breadcrumbSkeletonFixture,
        'items',
        this.element.firstElementChild,
      );
    });

    test('no-trailing-slash', async function (this: RenderingTestContext, assert) {
      await render(
        <template><BreadcrumbSkeleton @noTrailingSlash={{true}} /></template>,
      );
      assertDomParity(
        assert,
        breadcrumbSkeletonFixture,
        'no-trailing-slash',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><BreadcrumbSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        breadcrumbSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, breadcrumbSkeletonFixture, [
        'default',
        'items',
        'no-trailing-slash',
        'size-sm',
      ]);
    });
  });

  module('ButtonSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><ButtonSkeleton /></template>);
      assertDomParity(
        assert,
        buttonSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-xs', async function (this: RenderingTestContext, assert) {
      await render(<template><ButtonSkeleton @size="xs" /></template>);
      assertDomParity(
        assert,
        buttonSkeletonFixture,
        'size-xs',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><ButtonSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        buttonSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(<template><ButtonSkeleton @size="md" /></template>);
      assertDomParity(
        assert,
        buttonSkeletonFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('size-xl', async function (this: RenderingTestContext, assert) {
      await render(<template><ButtonSkeleton @size="xl" /></template>);
      assertDomParity(
        assert,
        buttonSkeletonFixture,
        'size-xl',
        this.element.firstElementChild,
      );
    });

    test('size-2xl', async function (this: RenderingTestContext, assert) {
      await render(<template><ButtonSkeleton @size="2xl" /></template>);
      assertDomParity(
        assert,
        buttonSkeletonFixture,
        'size-2xl',
        this.element.firstElementChild,
      );
    });

    test('href', async function (this: RenderingTestContext, assert) {
      await render(<template><ButtonSkeleton @href="#" /></template>);
      assertDomParity(
        assert,
        buttonSkeletonFixture,
        'href',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, buttonSkeletonFixture, [
        'default',
        'size-xs',
        'size-sm',
        'size-md',
        'size-xl',
        'size-2xl',
        'href',
      ]);
    });
  });

  module('CheckboxSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><CheckboxSkeleton /></template>);
      assertDomParity(
        assert,
        checkboxSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, checkboxSkeletonFixture, ['default']);
    });
  });

  module('CodeSnippetSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><CodeSnippetSkeleton /></template>);
      assertDomParity(
        assert,
        codeSnippetSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('multi', async function (this: RenderingTestContext, assert) {
      await render(<template><CodeSnippetSkeleton @type="multi" /></template>);
      assertDomParity(
        assert,
        codeSnippetSkeletonFixture,
        'multi',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, codeSnippetSkeletonFixture, [
        'default',
        'multi',
      ]);
    });
  });

  module('DataTableSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><DataTableSkeleton /></template>);
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('headers', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DataTableSkeleton @headers={{skeletonHeaders}} @rowCount={{1}} />
        </template>,
      );
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'headers',
        this.element.firstElementChild,
      );
    });

    test('column-and-row-count', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <DataTableSkeleton @columnCount={{2}} @rowCount={{3}} />
        </template>,
      );
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'column-and-row-count',
        this.element.firstElementChild,
      );
    });

    test('no-header', async function (this: RenderingTestContext, assert) {
      await render(
        <template><DataTableSkeleton @showHeader={{false}} /></template>,
      );
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'no-header',
        this.element.firstElementChild,
      );
    });

    test('no-toolbar', async function (this: RenderingTestContext, assert) {
      await render(
        <template><DataTableSkeleton @showToolbar={{false}} /></template>,
      );
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'no-toolbar',
        this.element.firstElementChild,
      );
    });

    test('toolbar-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template><DataTableSkeleton @toolbarLabel="Team toolbar" /></template>,
      );
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'toolbar-label',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><DataTableSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('zebra', async function (this: RenderingTestContext, assert) {
      await render(<template><DataTableSkeleton @zebra={{true}} /></template>);
      assertDomParity(
        assert,
        dataTableSkeletonFixture,
        'zebra',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, dataTableSkeletonFixture, [
        'default',
        'headers',
        'column-and-row-count',
        'no-header',
        'no-toolbar',
        'toolbar-label',
        'size-sm',
        'zebra',
      ]);
    });
  });

  module('DatePickerSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><DatePickerSkeleton /></template>);
      assertDomParity(
        assert,
        datePickerSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('range', async function (this: RenderingTestContext, assert) {
      await render(<template><DatePickerSkeleton @range={{true}} /></template>);
      assertDomParity(
        assert,
        datePickerSkeletonFixture,
        'range',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template><DatePickerSkeleton @hideLabel={{true}} /></template>,
      );
      assertDomParity(
        assert,
        datePickerSkeletonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, datePickerSkeletonFixture, [
        'default',
        'range',
        'hide-label',
      ]);
    });
  });

  module('DropdownSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><DropdownSkeleton /></template>);
      assertDomParity(
        assert,
        dropdownSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><DropdownSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        dropdownSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(<template><DropdownSkeleton @size="lg" /></template>);
      assertDomParity(
        assert,
        dropdownSkeletonFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template><DropdownSkeleton @hideLabel={{true}} /></template>,
      );
      assertDomParity(
        assert,
        dropdownSkeletonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, dropdownSkeletonFixture, [
        'default',
        'size-sm',
        'size-lg',
        'hide-label',
      ]);
    });
  });

  module('FluidTextInputSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><FluidTextInputSkeleton /></template>);
      assertDomParity(
        assert,
        fluidTextInputSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fluidTextInputSkeletonFixture, ['default']);
    });
  });

  module('NumberInputSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><NumberInputSkeleton /></template>);
      assertDomParity(
        assert,
        numberInputSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><NumberInputSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        numberInputSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(<template><NumberInputSkeleton @size="lg" /></template>);
      assertDomParity(
        assert,
        numberInputSkeletonFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template><NumberInputSkeleton @hideLabel={{true}} /></template>,
      );
      assertDomParity(
        assert,
        numberInputSkeletonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, numberInputSkeletonFixture, [
        'default',
        'size-sm',
        'size-lg',
        'hide-label',
      ]);
    });
  });

  module('PaginationSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><PaginationSkeleton /></template>);
      assertDomParity(
        assert,
        paginationSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, paginationSkeletonFixture, ['default']);
    });
  });

  module('ProgressIndicatorSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><ProgressIndicatorSkeleton /></template>);
      assertDomParity(
        assert,
        progressIndicatorSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('vertical', async function (this: RenderingTestContext, assert) {
      await render(
        <template><ProgressIndicatorSkeleton @vertical={{true}} /></template>,
      );
      assertDomParity(
        assert,
        progressIndicatorSkeletonFixture,
        'vertical',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, progressIndicatorSkeletonFixture, [
        'default',
        'vertical',
      ]);
    });
  });

  module('RadioButtonSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><RadioButtonSkeleton /></template>);
      assertDomParity(
        assert,
        radioButtonSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, radioButtonSkeletonFixture, ['default']);
    });
  });

  module('SearchSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SearchSkeleton /></template>);
      assertDomParity(
        assert,
        searchSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><SearchSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        searchSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(<template><SearchSkeleton @size="md" /></template>);
      assertDomParity(
        assert,
        searchSkeletonFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(<template><SearchSkeleton @size="lg" /></template>);
      assertDomParity(
        assert,
        searchSkeletonFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, searchSkeletonFixture, [
        'default',
        'size-sm',
        'size-md',
        'size-lg',
      ]);
    });
  });

  module('SelectSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><SelectSkeleton /></template>);
      assertDomParity(
        assert,
        selectSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(<template><SelectSkeleton @hideLabel={{true}} /></template>);
      assertDomParity(
        assert,
        selectSkeletonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, selectSkeletonFixture, [
        'default',
        'hide-label',
      ]);
    });
  });

  module('StructuredListSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><StructuredListSkeleton /></template>);
      assertDomParity(
        assert,
        structuredListSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('row-count', async function (this: RenderingTestContext, assert) {
      await render(
        <template><StructuredListSkeleton @rowCount={{2}} /></template>,
      );
      assertDomParity(
        assert,
        structuredListSkeletonFixture,
        'row-count',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, structuredListSkeletonFixture, [
        'default',
        'row-count',
      ]);
    });
  });

  module('TabsSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><TabsSkeleton /></template>);
      assertDomParity(
        assert,
        tabsSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('contained', async function (this: RenderingTestContext, assert) {
      await render(<template><TabsSkeleton @contained={{true}} /></template>);
      assertDomParity(
        assert,
        tabsSkeletonFixture,
        'contained',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tabsSkeletonFixture, ['default', 'contained']);
    });
  });

  module('TagSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><TagSkeleton /></template>);
      assertDomParity(
        assert,
        tagSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><TagSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        tagSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-md', async function (this: RenderingTestContext, assert) {
      await render(<template><TagSkeleton @size="md" /></template>);
      assertDomParity(
        assert,
        tagSkeletonFixture,
        'size-md',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(<template><TagSkeleton @size="lg" /></template>);
      assertDomParity(
        assert,
        tagSkeletonFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, tagSkeletonFixture, [
        'default',
        'size-sm',
        'size-md',
        'size-lg',
      ]);
    });
  });

  module('TextInputSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><TextInputSkeleton /></template>);
      assertDomParity(
        assert,
        textInputSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('size-sm', async function (this: RenderingTestContext, assert) {
      await render(<template><TextInputSkeleton @size="sm" /></template>);
      assertDomParity(
        assert,
        textInputSkeletonFixture,
        'size-sm',
        this.element.firstElementChild,
      );
    });

    test('size-lg', async function (this: RenderingTestContext, assert) {
      await render(<template><TextInputSkeleton @size="lg" /></template>);
      assertDomParity(
        assert,
        textInputSkeletonFixture,
        'size-lg',
        this.element.firstElementChild,
      );
    });

    test('hide-label', async function (this: RenderingTestContext, assert) {
      await render(
        <template><TextInputSkeleton @hideLabel={{true}} /></template>,
      );
      assertDomParity(
        assert,
        textInputSkeletonFixture,
        'hide-label',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, textInputSkeletonFixture, [
        'default',
        'size-sm',
        'size-lg',
        'hide-label',
      ]);
    });
  });

  module('ToggleSkeleton', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(<template><ToggleSkeleton /></template>);
      assertDomParity(
        assert,
        toggleSkeletonFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, toggleSkeletonFixture, ['default']);
    });
  });

  module('AspectRatio', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio>Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('ratio-1x1', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="1x1">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-1x1',
        this.element.firstElementChild,
      );
    });

    test('ratio-2x3', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="2x3">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-2x3',
        this.element.firstElementChild,
      );
    });

    test('ratio-3x2', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="3x2">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-3x2',
        this.element.firstElementChild,
      );
    });

    test('ratio-3x4', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="3x4">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-3x4',
        this.element.firstElementChild,
      );
    });

    test('ratio-4x3', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="4x3">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-4x3',
        this.element.firstElementChild,
      );
    });

    test('ratio-1x2', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="1x2">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-1x2',
        this.element.firstElementChild,
      );
    });

    test('ratio-2x1', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="2x1">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-2x1',
        this.element.firstElementChild,
      );
    });

    test('ratio-9x16', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="9x16">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-9x16',
        this.element.firstElementChild,
      );
    });

    test('ratio-16x9', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @ratio="16x9">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'ratio-16x9',
        this.element.firstElementChild,
      );
    });

    test('as', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <AspectRatio @as="article">Content</AspectRatio>
        </template>,
      );
      assertDomParity(
        assert,
        aspectRatioFixture,
        'as',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, aspectRatioFixture, [
        'default',
        'ratio-1x1',
        'ratio-2x3',
        'ratio-3x2',
        'ratio-3x4',
        'ratio-4x3',
        'ratio-1x2',
        'ratio-2x1',
        'ratio-9x16',
        'ratio-16x9',
        'as',
      ]);
    });
  });
});

module('DOM parity | Carbon for IBM Products', function (hooks) {
  setupRenderingTest(hooks);
  failOnStaleDifferences(hooks);

  const emptyStateAction = {
    text: 'Create new',
    kind: 'secondary' as const,
    onClick: noop,
  };
  const link = { text: 'View documentation', href: '/docs' };

  module('EmptyState', function () {
    test('default', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <EmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
          />
        </template>,
      );
      assertDomParity(
        assert,
        emptyStateFixture,
        'default',
        this.element.firstElementChild,
      );
    });

    test('illustration', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <EmptyState
            @title="Start by adding data assets"
            @illustration="empty.svg"
            @illustrationDescription="Empty"
            @illustrationPosition="right"
          />
        </template>,
      );
      assertDomParity(
        assert,
        emptyStateFixture,
        'illustration',
        this.element.firstElementChild,
      );
    });

    test('small-with-action-and-link', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <EmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
            @size="sm"
            @headingAs="h3"
            @action={{emptyStateAction}}
            @link={{link}}
          />
        </template>,
      );
      assertDomParity(
        assert,
        emptyStateFixture,
        'small-with-action-and-link',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, emptyStateFixture, [
        'default',
        'illustration',
        'small-with-action-and-link',
      ]);
    });
  });

  module('ErrorEmptyState', function () {
    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ErrorEmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
          />
        </template>,
      );
      assertDomParity(
        assert,
        errorEmptyStateFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('dark-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <ErrorEmptyState
            @title="Start by adding data assets"
            @illustrationTheme="dark"
            @illustrationPosition="left"
            @size="sm"
          />
        </template>,
      );
      assertDomParity(
        assert,
        errorEmptyStateFixture,
        'dark-small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, errorEmptyStateFixture, [
        'light',
        'dark-small',
      ]);
    });
  });

  module('NoDataEmptyState', function () {
    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NoDataEmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
          />
        </template>,
      );
      assertDomParity(
        assert,
        noDataEmptyStateFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('dark-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NoDataEmptyState
            @title="Start by adding data assets"
            @illustrationTheme="dark"
            @illustrationPosition="left"
            @size="sm"
          />
        </template>,
      );
      assertDomParity(
        assert,
        noDataEmptyStateFixture,
        'dark-small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, noDataEmptyStateFixture, [
        'light',
        'dark-small',
      ]);
    });
  });

  module('NoTagsEmptyState', function () {
    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NoTagsEmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
          />
        </template>,
      );
      assertDomParity(
        assert,
        noTagsEmptyStateFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('dark-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NoTagsEmptyState
            @title="Start by adding data assets"
            @illustrationTheme="dark"
            @illustrationPosition="left"
            @size="sm"
          />
        </template>,
      );
      assertDomParity(
        assert,
        noTagsEmptyStateFixture,
        'dark-small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, noTagsEmptyStateFixture, [
        'light',
        'dark-small',
      ]);
    });
  });

  module('NotFoundEmptyState', function () {
    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NotFoundEmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
          />
        </template>,
      );
      assertDomParity(
        assert,
        notFoundEmptyStateFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('dark-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NotFoundEmptyState
            @title="Start by adding data assets"
            @illustrationTheme="dark"
            @illustrationPosition="left"
            @size="sm"
          />
        </template>,
      );
      assertDomParity(
        assert,
        notFoundEmptyStateFixture,
        'dark-small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, notFoundEmptyStateFixture, [
        'light',
        'dark-small',
      ]);
    });
  });

  module('NotificationsEmptyState', function () {
    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NotificationsEmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
          />
        </template>,
      );
      assertDomParity(
        assert,
        notificationsEmptyStateFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('dark-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <NotificationsEmptyState
            @title="Start by adding data assets"
            @illustrationTheme="dark"
            @illustrationPosition="left"
            @size="sm"
          />
        </template>,
      );
      assertDomParity(
        assert,
        notificationsEmptyStateFixture,
        'dark-small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, notificationsEmptyStateFixture, [
        'light',
        'dark-small',
      ]);
    });
  });

  module('UnauthorizedEmptyState', function () {
    test('light', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <UnauthorizedEmptyState
            @title="Start by adding data assets"
            @subtitle="Click Upload assets to upload your data"
          />
        </template>,
      );
      assertDomParity(
        assert,
        unauthorizedEmptyStateFixture,
        'light',
        this.element.firstElementChild,
      );
    });

    test('dark-small', async function (this: RenderingTestContext, assert) {
      await render(
        <template>
          <UnauthorizedEmptyState
            @title="Start by adding data assets"
            @illustrationTheme="dark"
            @illustrationPosition="left"
            @size="sm"
          />
        </template>,
      );
      assertDomParity(
        assert,
        unauthorizedEmptyStateFixture,
        'dark-small',
        this.element.firstElementChild,
      );
    });

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, unauthorizedEmptyStateFixture, [
        'light',
        'dark-small',
      ]);
    });
  });

  module('FullPageError', function () {
    for (const kind of ['custom', '403', '404'] as const) {
      test(kind, async function (this: RenderingTestContext, assert) {
        await render(
          <template>
            <FullPageError
              @kind={{kind}}
              @label="Error 404"
              @title="Page not found"
              @description="The page you requested has moved or is unavailable."
            />
          </template>,
        );
        assertDomParity(
          assert,
          fullPageErrorFixture,
          kind,
          this.element.firstElementChild,
        );
      });
    }

    test('every fixture variant is covered', function (assert) {
      assertFullCoverage(assert, fullPageErrorFixture, [
        'custom',
        '403',
        '404',
      ]);
    });
  });
});
