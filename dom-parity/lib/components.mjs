/**
 * The components the DOM-parity fixtures cover, each with its variants. A
 * variant renders the upstream component (`@carbon/react`'s, or
 * `@carbon/ibm-products`' for an entry marked `ibmProducts`) with one
 * combination of props. The matching Ember render is in
 * carbon-components-ember/tests/components/dom-parity-test.gts, kept in sync by
 * hand; the fixture records `props` to check it against. The README says how to
 * add a component or variant.
 *
 * Variants cover what both sides implement and shows in the DOM: Ember-only
 * arguments and handlers such as `onClick` are out of scope. The argument check
 * tracks the arguments themselves.
 *
 * What only renders once open is opened through a prop, not by simulating input:
 * `open` where there is one, else `defaultOpen` or downshift's `isOpen`
 * (`downshiftProps`). DatePicker has none, so its calendar is opened through
 * flatpickr. Nothing shows CopyButton's "Copied!", so only its closed state is
 * covered.
 *
 * Where a component needs a note:
 *
 * - `ClickableTile`'s variants pass `href: '#'`, as Ember's test does, so
 *   `tabIndex` is absent on both sides.
 * - `ExpandableTile` renders React's interactive branch, a root `<div>` with a
 *   separate chevron `<button>`. React picks it by looking for interactive
 *   content in the DOM, so the content above the fold is a `<button>`; a
 *   decorator forces it too.
 * - `ClickableTile` and `RadioTile` render with v12's icon flags
 *   (`enable-v12-tile-default-icons`, `enable-v12-tile-radio-icons`) off, their
 *   default, except in the `default-icons*` and `radio-icons*` variants. A
 *   `@carbon/react` upgrade that changes a default changes these fixtures.
 * - A `RadioTile` in a disabled `TileGroup` has no variant: React relies on the
 *   `<fieldset disabled>` alone, and ours disables the input too.
 * - Grid is the CSS Grid (`enable-css-grid` on, as both sides default it) and
 *   FlexGrid the flexbox one. Column's entry is the flexbox column; the CSS
 *   Grid's is Grid's `columns` variant.
 * - ActionableNotification renders under
 *   `enable-focus-wrap-without-sentinels`, the focus wrap Ember always uses, so
 *   neither side has the hidden sentinels.
 *
 * Some components have nothing upstream to compare with:
 *
 * - `Icon`: `@carbon/icons-react` has one component per icon.
 * - `Resizer`: React exports none.
 * - `TextDirection`, `Portal`, `GridSettings` and `HeaderContainer` add no
 *   element of their own in React.
 * - The charts wrap `@carbon/charts`, not `@carbon/react`.
 *
 * TreeView and TreeNode have no fixtures yet (#1685).
 */

// `LayoutConstraint` has no top-level `@carbon/react` export at all, under
// either its `preview_`/`unstable_` alias or a bare name (confirmed by
// grepping the package's own `index.js`) - only its sibling `Layout` is
// re-exported that way. Imported directly from its real source module
// instead, matching the same (CJS, `main: lib/index.js`) build the rest of
// this file already receives as `Carbon` via `import('@carbon/react')` in
// generate.mjs, so this doesn't end up mixing two separate module
// instances of the same component family.
import { LayoutConstraint as CarbonLayoutConstraint } from '@carbon/react/lib/components/Layout/index.js';
// Carbon React's TruncatedText, which its PageHeader renders and v12 exports.
import { TruncatedText as CarbonTruncatedText } from '@carbon/react/lib/components/TruncatedText/TruncatedText.js';
import { createRequire } from 'node:module';

// `@carbon/icons-react` is `@carbon/react`'s dependency, not this package's.
const { Activity, Add, Chat, Notification } = createRequire(
  createRequire(import.meta.url).resolve('@carbon/react'),
)('@carbon/icons-react');

// A variant of a UI shell part, skeleton or AspectRatio, put together by
// `build` with `h`, which is `React.createElement`.
const part = (name, props, build) => ({
  name,
  props,
  createElement: (React, Carbon) => build(React.createElement, Carbon, props),
});

// The fixture records `props` as JSON, so an icon goes in by name.
const button = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Button,
      { ...props, ...(props.renderIcon && { renderIcon: Add }) },
      'Button',
    ),
});

const iconButton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.IconButton,
      { label: 'Add', ...props },
      React.createElement(Add),
    ),
});

// ChatButton is exported only as `preview__ChatButton`/`unstable__ChatButton`,
// as IconIndicator is. Its icon goes in by name, as Button's does.
const chatButton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.preview__ChatButton,
      { ...props, ...(props.renderIcon && { renderIcon: Add }) },
      'Ask AI',
    ),
});

const chatButtonSkeleton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.preview__ChatButtonSkeleton, props),
});

const paginationNav = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.PaginationNav, props),
});

const tag = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Tag, props, 'Tag content'),
});

const definitionTooltip = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.DefinitionTooltip,
      { definition: 'Uniform Resource Locator', ...props },
      'URL',
    ),
});

// A tab tip's trigger is its first child, as in Carbon React's story.
const popover = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Popover,
      { open: true, ...props },
      React.createElement('button', { key: 'button', type: 'button' }, 'Open'),
      React.createElement(
        Carbon.PopoverContent,
        { key: 'content', className: 'custom-content' },
        'Popover content',
      ),
    ),
});

const tooltip = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Tooltip,
      { ...(!props.description && { label: 'Tooltip label' }), ...props },
      React.createElement('button', { type: 'button' }, 'Trigger'),
    ),
});

const toggletip = (name, { buttonLabel, ...props }) => ({
  name,
  props: { ...(buttonLabel && { buttonLabel }), ...props },
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Toggletip,
      props,
      React.createElement(
        Carbon.ToggletipButton,
        { key: 'button', ...(buttonLabel && { label: buttonLabel }) },
        'Trigger',
      ),
      React.createElement(
        Carbon.ToggletipContent,
        { key: 'content' },
        React.createElement('p', null, 'Toggletip content'),
        React.createElement(
          Carbon.ToggletipActions,
          null,
          React.createElement(Carbon.Button, { size: 'sm' }, 'Button'),
        ),
      ),
    ),
});

const toggletipLabel = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.ToggletipLabel, props, 'Toggletip label'),
});

// Its content and actions, as in Carbon React's story.
const aiLabel = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.AILabel,
      props,
      React.createElement(
        Carbon.AILabelContent,
        null,
        React.createElement('p', null, 'AI Explained'),
        React.createElement(
          Carbon.AILabelActions,
          null,
          React.createElement(Carbon.Button, null, 'View details'),
        ),
      ),
    ),
});

// DismissibleTag, OperationalTag and SelectableTag take their text as `text`.
const interactiveTag = (component) => (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon[component], {
      text: 'Tag content',
      ...props,
      ...(props.renderIcon && { renderIcon: Add }),
    }),
});
const dismissibleTag = interactiveTag('DismissibleTag');
const operationalTag = interactiveTag('OperationalTag');
const selectableTag = interactiveTag('SelectableTag');

const link = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Link,
      { ...props, ...(props.renderIcon && { renderIcon: Add }) },
      'Link text',
    ),
});

const copy = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Copy, props, 'npm install'),
});

const copyButton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.CopyButton, props),
});

const codeSnippet = (name, props, code = 'npm install') => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.CodeSnippet, props, code),
});

const inlineLoading = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.InlineLoading, props),
});

// Both list factories render two `ListItem`s so a regression in the
// `cds--list__item` class the parent list stamps onto its children (see
// ordered-list.gts's `addItemClass` modifier) would show up here too, not
// just in ListItem's own standalone fixture below.
const unorderedList = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.UnorderedList,
      props,
      React.createElement(Carbon.ListItem, { key: '1' }, 'Item 1'),
      React.createElement(Carbon.ListItem, { key: '2' }, 'Item 2'),
    ),
});

const orderedList = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.OrderedList,
      props,
      React.createElement(Carbon.ListItem, { key: '1' }, 'Item 1'),
      React.createElement(Carbon.ListItem, { key: '2' }, 'Item 2'),
    ),
});

const grid = (name, props, children = 'Grid content') => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Grid,
      props,
      typeof children === 'function' ? children(React, Carbon) : children,
    ),
});

const flexGrid = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FlexGrid, props, 'Grid content'),
});

const gridRow = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Row, props, 'Row content'),
});

const gridColumn = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Column, props, 'Column content'),
});

const NOTIFICATION_KINDS = [
  'error',
  'info',
  'info-square',
  'success',
  'warning',
  'warning-alt',
];
const NOTIFICATION_CONTENT = {
  title: 'Notification title',
  subtitle: 'Notification subtitle',
};

// Renders an entry inside Carbon's `<FeatureFlags>`, for a variant with
// flags on: `withFlags({ enableV12Release: true }, progressBar(…))`. The
// fixture records them, and the Ember side turns the same flags on through
// the carbon.feature-flags service.
const withFlags = (flags, entry) => ({
  ...entry,
  flags,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.FeatureFlags,
      flags,
      entry.createElement(React, Carbon),
    ),
});

const notification = (component) => (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon[component], props),
});
const toastNotification = notification('ToastNotification');
const inlineNotification = notification('InlineNotification');
const callout = notification('Callout');
const actionableNotification = (name, props) =>
  withFlags(
    { enableFocusWrapWithoutSentinels: true },
    notification('ActionableNotification')(name, props),
  );

const withDecorator = (React, Carbon, props, decorator) =>
  decorator
    ? { ...props, decorator: React.createElement(Carbon.AILabel) }
    : props;

const tile = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Tile,
      withDecorator(React, Carbon, props, decorator),
      'Tile content',
    ),
});

const clickableTile = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.ClickableTile,
      withDecorator(React, Carbon, props, decorator),
      'Clickable tile content',
    ),
});

const tileContent = (component, text) => (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon[component], props, text),
});

const tileAboveTheFoldContent = tileContent(
  'TileAboveTheFoldContent',
  'Above content',
);
const tileBelowTheFoldContent = tileContent(
  'TileBelowTheFoldContent',
  'Below content',
);

const radioTile = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.RadioTile,
      withDecorator(React, Carbon, props, decorator),
      'Radio tile content',
    ),
});

// Renders two real `RadioTile` children, matching upstream's own
// `getRadioTilesWithWrappers` (which only special-cases actual `RadioTile`
// elements) and this addon's own `tile-group-test.gts` usage.
const tileGroup = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TileGroup,
      props,
      React.createElement(
        Carbon.RadioTile,
        { key: 'a', value: 'a' },
        'Option A',
      ),
      React.createElement(
        Carbon.RadioTile,
        { key: 'b', value: 'b' },
        'Option B',
      ),
    ),
});

const selectableTile = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.SelectableTile,
      withDecorator(React, Carbon, props, decorator),
      'Selectable tile content',
    ),
});

// Renders a real `<button>` as the "above" content so upstream's own
// interactive-content scan (`getInteractiveContent`/`getRoleContent`, see
// this file's top comment) deterministically picks its *interactive*
// branch - the branch Ember's ExpandableTile renders. A plain
// string/div child would instead exercise upstream's non-interactive
// (root `<button>`) branch, which isn't the one being ported.
const expandableTile = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.ExpandableTile,
      withDecorator(React, Carbon, props, decorator),
      React.createElement(
        'button',
        { key: 'above', type: 'button' },
        'Above content',
      ),
      'Below content',
    ),
});

const skeletonText = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.SkeletonText, props),
});

const textAreaSkeleton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.TextAreaSkeleton, props),
});

const sliderSkeleton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.SliderSkeleton, props),
});

const checkbox = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Checkbox, {
      id: 'checkbox-1',
      labelText: 'Checkbox label',
      ...props,
    }),
});

const checkboxGroup = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.CheckboxGroup,
      {
        legendText: 'Group label',
        ...props,
        ...(decorator && { decorator: React.createElement(Carbon.AILabel) }),
      },
      React.createElement(Carbon.Checkbox, {
        key: 'a',
        id: 'checkbox-1',
        labelText: 'Checkbox label 1',
      }),
      React.createElement(Carbon.Checkbox, {
        key: 'b',
        id: 'checkbox-2',
        labelText: 'Checkbox label 2',
      }),
    ),
  pickRoot: (container) => container.querySelector('fieldset'),
});

const inlineCheckbox = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.InlineCheckbox, {
      id: 'inline-checkbox-1',
      name: 'inline-checkbox',
      'aria-label': 'Select row',
      ...props,
    }),
});

const radioButton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.RadioButton, {
      id: 'radio-button-1',
      name: 'radio-group',
      value: 'a',
      labelText: 'Radio label',
      ...props,
    }),
});

// Renders two real `RadioButton` children, as this addon's block-param usage.
const radioButtonGroup = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.RadioButtonGroup,
      { name: 'radio-group', legendText: 'Choose one', ...props },
      React.createElement(Carbon.RadioButton, {
        key: 'a',
        value: 'a',
        labelText: 'Option A',
      }),
      React.createElement(Carbon.RadioButton, {
        key: 'b',
        value: 'b',
        labelText: 'Option B',
      }),
    ),
});

const toggle = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Toggle, {
      id: 'toggle-1',
      labelText: 'Toggle label',
      ...props,
    }),
});

const textInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.TextInput, {
      id: 'text-input-1',
      labelText: 'Text input label',
      ...props,
    }),
});

// Two links and the current page as text. `second` replaces the second
// item's props, or with `link`, renders it as a custom <a> child, or with
// `overflowMenu`, as a closed OverflowMenu of two items.
const breadcrumb = (name, props, second = { href: '#b' }) => ({
  name,
  props: { ...props, secondItem: second },
  createElement: (React, Carbon) => {
    const { link, overflowMenu, ...secondProps } = second;
    const content = overflowMenu
      ? React.createElement(
          Carbon.OverflowMenu,
          { align: 'bottom', 'aria-label': 'Overflow menu in a breadcrumb' },
          React.createElement(Carbon.OverflowMenuItem, {
            key: 'x',
            itemText: 'Breadcrumb 2',
          }),
          React.createElement(Carbon.OverflowMenuItem, {
            key: 'y',
            itemText: 'Breadcrumb 2b',
          }),
        )
      : link
        ? React.createElement('a', { href: link }, 'Breadcrumb 2')
        : 'Breadcrumb 2';
    return React.createElement(
      Carbon.Breadcrumb,
      props,
      React.createElement(
        Carbon.BreadcrumbItem,
        { key: 'a', href: '#a' },
        'Breadcrumb 1',
      ),
      React.createElement(
        Carbon.BreadcrumbItem,
        { key: 'b', ...secondProps },
        content,
      ),
      React.createElement(
        Carbon.BreadcrumbItem,
        { key: 'c', isCurrentPage: true },
        'Breadcrumb 3',
      ),
    );
  },
});

// Two plain `SelectItem` children, as this addon's `Select` takes them.
const select = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Select,
      { id: 'select-1', labelText: 'Select label', ...props },
      React.createElement(Carbon.SelectItem, {
        key: 'option-1',
        value: 'option-1',
        text: 'Option 1',
      }),
      React.createElement(Carbon.SelectItem, {
        key: 'option-2',
        value: 'option-2',
        text: 'Option 2',
      }),
    ),
});

const pagination = (name, props) => ({
  name,
  props: { id: 'pagination-1', totalItems: 103, ...props },
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Pagination, {
      id: 'pagination-1',
      totalItems: 103,
      ...props,
    }),
});

// Carbon React's Modal wraps its container in an overlay <div>; this addon's
// overlay is the <dialog> itself, so compare from the container in.
const modal = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Modal,
      { open: true, modalHeading: 'Add a custom domain', ...props },
      React.createElement('p', null, 'Content'),
    ),
  pickRoot: (container) => container.querySelector('.cds--modal-container'),
});

// ComposedModal from its parts, compared from the container in, as Modal is,
// without the focus sentinels either side of its body: our native <dialog>
// keeps focus in without them. `header`, `body` and `footer` hold its parts'
// props; a `footer` of `null` leaves it out, which makes the modal passive.
const composedModal = (name, { header, body, footer, ...props } = {}) => ({
  name,
  props: { ...props, header, body, footer },
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.ComposedModal,
      { open: true, ...props },
      React.createElement(Carbon.ModalHeader, {
        label: 'Account resources',
        title: 'Add a custom domain',
        ...header,
      }),
      React.createElement(
        Carbon.ModalBody,
        body,
        React.createElement('p', null, 'Content'),
      ),
      footer === null
        ? null
        : React.createElement(Carbon.ModalFooter, {
            primaryButtonText: 'Add',
            secondaryButtonText: 'Cancel',
            ...footer,
          }),
    ),
  pickRoot: (container) => {
    const root = container
      .querySelector('.cds--modal-container')
      .cloneNode(true);
    for (const sentinel of root.querySelectorAll(
      ':scope > button.cds--visually-hidden',
    )) {
      sentinel.remove();
    }
    return root;
  },
});

// Tearsheet from its parts, rendered in place (`disablePortal`) and compared
// from its root in. `header`, `influencer`, `body`, `summary` and `footer` hold
// its parts' props; an `influencer` of `undefined` leaves it out, and a
// `footer` of `null`. `headerActions` is the number of header actions,
// `navigationBar` adds a navigation bar with a scroll button, `decorator` an AI
// label, and `customFooter` puts a button of its own in the footer.
const tearsheet = (
  name,
  {
    header,
    headerContent,
    influencer,
    body,
    summary,
    footer,
    headerActions = 0,
    navigationBar,
    decorator,
    customFooter,
    ...props
  } = {},
) => ({
  name,
  props: {
    ...props,
    header,
    headerContent,
    influencer,
    body,
    summary,
    footer,
    headerActions,
    navigationBar,
    decorator,
    customFooter,
  },
  createElement: (React, Carbon) => {
    const { Tearsheet } = Carbon;
    const actions = Array.from({ length: headerActions }, (_, index) =>
      React.createElement(
        Tearsheet.HeaderActionItem,
        { key: index, overflowItemLabel: `Action ${index + 1}` },
        React.createElement(
          Carbon.Button,
          { kind: 'tertiary', size: 'sm' },
          `Action ${index + 1}`,
        ),
      ),
    );

    return React.createElement(
      Tearsheet,
      {
        open: true,
        disablePortal: true,
        decorator: decorator
          ? React.createElement(
              Carbon.AILabel,
              { size: 'xs' },
              React.createElement(Carbon.AILabelContent, null, 'AI explained'),
            )
          : undefined,
        ...props,
      },
      React.createElement(
        Tearsheet.Header,
        header,
        React.createElement(Tearsheet.HeaderContent, {
          label: 'Customer data',
          title: 'Title of the tearsheet',
          description: 'A description of the flow.',
          headerActions:
            headerActions > 0
              ? React.createElement(Tearsheet.HeaderActions, null, ...actions)
              : undefined,
          ...headerContent,
        }),
        navigationBar
          ? React.createElement(
              Tearsheet.NavigationBar,
              { scroller: React.createElement(Tearsheet.ScrollButton) },
              React.createElement('p', null, 'Navigation'),
            )
          : null,
      ),
      influencer
        ? React.createElement(
            Tearsheet.Influencer,
            influencer,
            React.createElement('p', null, 'Influencer'),
          )
        : null,
      React.createElement(
        Tearsheet.Body,
        body,
        React.createElement(
          Tearsheet.MainContent,
          { isFlush: summary?.main?.isFlush },
          React.createElement('p', null, 'Main content'),
        ),
        React.createElement(
          Tearsheet.SummaryContent,
          { isFlush: summary?.isFlush },
          React.createElement('p', null, 'Summary'),
        ),
      ),
      footer === null
        ? null
        : customFooter
          ? React.createElement(
              Tearsheet.Footer,
              null,
              React.createElement(Carbon.Button, { size: '2xl' }, 'Save'),
            )
          : React.createElement(Tearsheet.Footer, {
              actions: [
                { kind: 'ghost', label: 'Cancel' },
                { kind: 'secondary', label: 'Back' },
                { kind: 'primary', label: 'Submit' },
              ],
              ...footer,
            }),
    );
  },
  // Without the focus sentinels either side of its body, as ComposedModal's.
  pickRoot: (container) => {
    const root = container.querySelector('.cds--tearsheet').cloneNode(true);
    for (const sentinel of root.querySelectorAll(
      '.cds--modal-container > button.cds--visually-hidden',
    )) {
      sentinel.remove();
    }
    return root;
  },
});

// Carbon React exports Dialog only as `preview__Dialog`, a namespace of it and
// its parts. `header`, `body` and `footer` hold its parts' props, and a
// `header` or `footer` of `null` leaves it out; `header.subtitle` of `null`
// leaves out the subtitle, and a footer's `custom` puts a button of its own in
// it. Opened, as an open dialog is what a page shows.
const dialog = (name, { header, body, footer, ...props } = {}) => ({
  name,
  props: { ...props, header, body, footer },
  createElement: (React, Carbon) => {
    const {
      Dialog,
      DialogBody,
      DialogCloseButton,
      DialogControls,
      DialogFooter,
      DialogHeader,
      DialogSubtitle,
      DialogTitle,
    } = Carbon.preview__Dialog;
    const { subtitle, subtitleId, title, titleId } = {
      subtitle: 'Configure dialog settings',
      title: 'Add a custom domain',
      ...header,
    };
    const { custom, ...footerProps } = footer ?? {};
    return React.createElement(
      Dialog,
      { open: true, ...props },
      header === null
        ? null
        : React.createElement(
            DialogHeader,
            null,
            subtitle === null
              ? null
              : React.createElement(
                  DialogSubtitle,
                  { id: subtitleId },
                  subtitle,
                ),
            React.createElement(DialogTitle, { id: titleId }, title),
            React.createElement(
              DialogControls,
              null,
              React.createElement(DialogCloseButton),
            ),
          ),
      React.createElement(
        DialogBody,
        body,
        React.createElement('p', null, 'Content'),
      ),
      footer === null
        ? null
        : React.createElement(
            DialogFooter,
            footerProps,
            custom
              ? React.createElement(
                  'button',
                  { type: 'button' },
                  'Custom action',
                )
              : undefined,
          ),
    );
  },
});

// Two items, the second a danger item after a divider. `trigger` variants
// compare the button, which the tooltip's wrapper would hide (its tag
// differs), and `menu` ones the open menu, which FloatingMenu portals out of
// the wrapper. Both canonicalize ids over the whole page, so the button's
// references to the tooltip and the menu compare.
const overflowMenu = (name, props, { root = 'wrapper' } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.OverflowMenu,
      { 'aria-label': 'Overflow menu', ...props },
      React.createElement(Carbon.OverflowMenuItem, {
        key: 'a',
        itemText: 'Stop app',
      }),
      React.createElement(Carbon.OverflowMenuItem, {
        key: 'b',
        itemText: 'Delete app',
        isDelete: true,
        hasDivider: true,
      }),
    ),
  ...(root !== 'wrapper' && {
    pickRoot: (container) =>
      container.ownerDocument.querySelector(
        root === 'trigger'
          ? 'button.cds--overflow-menu'
          : '.cds--overflow-menu-options',
      ),
    idScope: (container) => container.ownerDocument.body,
  }),
});

// An open menu, which React portals into the body, with `items` of one kind.
const menuItems = {
  items: (React, Carbon) => [
    React.createElement(Carbon.MenuItem, { key: 'a', label: 'Cut' }),
    React.createElement(Carbon.MenuItemDivider, { key: 'b' }),
    React.createElement(Carbon.MenuItem, {
      key: 'c',
      label: 'Paste',
      disabled: true,
    }),
    React.createElement(Carbon.MenuItem, {
      key: 'd',
      label: 'Delete',
      kind: 'danger',
      shortcut: '⌫',
    }),
  ],
  icons: (React, Carbon) => [
    React.createElement(Carbon.MenuItem, {
      key: 'a',
      label: 'Add',
      renderIcon: Add,
    }),
    React.createElement(Carbon.MenuItem, { key: 'b', label: 'Paste' }),
  ],
  group: (React, Carbon) =>
    React.createElement(
      Carbon.MenuItemGroup,
      { label: 'Clipboard' },
      React.createElement(Carbon.MenuItem, { label: 'Cut' }),
    ),
  selectable: (React, Carbon) => [
    React.createElement(Carbon.MenuItemSelectable, {
      key: 'a',
      label: 'Bold',
      defaultSelected: true,
    }),
    React.createElement(Carbon.MenuItemSelectable, {
      key: 'b',
      label: 'Italic',
    }),
  ],
  'radio-group': (React, Carbon) =>
    React.createElement(Carbon.MenuItemRadioGroup, {
      label: 'Alignment',
      items: ['Left', 'Right'],
      defaultSelectedItem: 'Right',
    }),
  submenu: (React, Carbon) =>
    React.createElement(
      Carbon.MenuItem,
      { label: 'Share with' },
      React.createElement(Carbon.MenuItem, { label: 'Everyone' }),
    ),
};
const menu = (name, { items = 'items', ...props }) => ({
  name,
  props: { items, ...props },
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Menu,
      { open: true, label: 'Menu', ...props },
      menuItems[items](React, Carbon),
    ),
  pickRoot: (container) =>
    container.ownerDocument.querySelector('.cds--menu:not(.cds--menu *)'),
  idScope: (container) => container.ownerDocument.body,
});

const textArea = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.TextArea, {
      id: 'text-area-1',
      labelText: 'Text area label',
      ...props,
    }),
});

const passwordInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.PasswordInput, {
      id: 'password-input-1',
      labelText: 'Password label',
      ...props,
    }),
});

const numberInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.NumberInput, {
      id: 'number-input-1',
      label: 'Number label',
      ...props,
    }),
});

const fluidTextInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidTextInput, {
      id: 'fluid-text-input-1',
      labelText: 'Fluid text input label',
      ...props,
    }),
});

const fluidPasswordInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidPasswordInput, {
      id: 'fluid-password-input-1',
      labelText: 'Fluid password label',
      ...props,
    }),
});

const search = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Search, { labelText: 'Search label', ...props }),
});

const fluidSearch = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidSearch, {
      id: 'fluid-search-1',
      labelText: 'Fluid search label',
      ...props,
    }),
});

const fluidSelect = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.FluidSelect,
      { id: 'fluid-select-1', labelText: 'Fluid select label', ...props },
      React.createElement(Carbon.SelectItem, {
        key: 'option-1',
        value: 'option-1',
        text: 'Option 1',
      }),
      React.createElement(Carbon.SelectItem, {
        key: 'option-2',
        value: 'option-2',
        text: 'Option 2',
      }),
    ),
});

const fluidTextArea = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidTextArea, {
      id: 'fluid-text-area-1',
      labelText: 'Fluid text area label',
      ...props,
    }),
});

const fluidNumberInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidNumberInput, {
      id: 'fluid-number-input-1',
      label: 'Fluid number label',
      ...props,
    }),
});

// The time field, then an AM/PM and a time zone select, as in Carbon React's
// TimePicker story.
const timePicker = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TimePicker,
      { id: 'time-picker-1', labelText: 'Time', ...props },
      React.createElement(
        Carbon.TimePickerSelect,
        { key: 'period', id: 'time-picker-select-1', 'aria-label': 'Clock' },
        React.createElement(Carbon.SelectItem, {
          key: 'am',
          value: 'AM',
          text: 'AM',
        }),
        React.createElement(Carbon.SelectItem, {
          key: 'pm',
          value: 'PM',
          text: 'PM',
        }),
      ),
      React.createElement(
        Carbon.TimePickerSelect,
        {
          key: 'zone',
          id: 'time-picker-select-2',
          'aria-label': 'Timezone',
          className: 'custom-select',
        },
        React.createElement(Carbon.SelectItem, { value: 'EST', text: 'EST' }),
      ),
    ),
});

// The time field, then an AM/PM select and, unless `selects` is 1, a time
// zone select, as in Carbon React's FluidTimePicker story.
const fluidTimePicker = (name, { selects = 2, ...props }) => ({
  name,
  props: { selects, ...props },
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.FluidTimePicker,
      { id: 'fluid-time-picker-1', labelText: 'Time', ...props },
      React.createElement(
        Carbon.FluidTimePickerSelect,
        { key: 'period', id: 'fluid-time-picker-select-1', labelText: 'Clock' },
        React.createElement(Carbon.SelectItem, {
          key: 'am',
          value: 'am',
          text: 'AM',
        }),
        React.createElement(Carbon.SelectItem, {
          key: 'pm',
          value: 'pm',
          text: 'PM',
        }),
      ),
      selects === 2
        ? React.createElement(
            Carbon.FluidTimePickerSelect,
            {
              key: 'zone',
              id: 'fluid-time-picker-select-2',
              labelText: 'Timezone',
            },
            React.createElement(Carbon.SelectItem, {
              key: 'est',
              value: 'EST',
              text: 'EST',
            }),
          )
        : null,
    ),
});

const skeleton = (component, name = 'default', props = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon[component], props),
});

const listBoxItems = ['Option 1', 'Option 2', 'Option 3'];

// Dropdown, ComboBox, MultiSelect and FilterableMultiSelect. `open` opens the
// menu, through downshift for the two that take no `open`. `items: 'objects'`
// has a disabled item, and `'select-all'` an item that selects the others.
const listBoxObjects = {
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
const listBox = (component) => (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) => {
    const { decorator, items, open, ...rest } = props;
    const hasInput =
      component === 'ComboBox' || component === 'FilterableMultiSelect';
    const hasOpen = component.endsWith('MultiSelect');

    return React.createElement(Carbon[component], {
      id: 'list-box-1',
      titleText: 'Label',
      [hasInput ? 'placeholder' : 'label']: 'Choose an option',
      items: listBoxObjects[items] ?? listBoxItems,
      onChange: () => {},
      ...(decorator && { decorator: React.createElement(Carbon.AILabel) }),
      ...(open && (hasOpen ? { open } : { downshiftProps: { isOpen: true } })),
      ...rest,
    });
  },
});
const dropdown = listBox('Dropdown');
const comboBox = listBox('ComboBox');
const multiSelect = listBox('MultiSelect');
const filterableMultiSelect = listBox('FilterableMultiSelect');

const listBoxVariants = (factory, selection) => {
  const selected = {
    [selection]:
      selection === 'initialSelectedItem' ? 'Option 2' : ['Option 2'],
  };

  return [
    factory('default', {}),
    factory('size-sm', { size: 'sm' }),
    factory('size-lg', { size: 'lg' }),
    factory('helper-text', { helperText: 'Helper text' }),
    factory('invalid', { invalid: true, invalidText: 'Invalid value' }),
    factory('warn', { warn: true, warnText: 'Warning message' }),
    factory('disabled', { disabled: true }),
    factory('read-only', { readOnly: true }),
    factory('selected', selected),
    factory('decorator', { decorator: true }),
    factory('direction-top', { direction: 'top' }),
    factory('auto-align', { autoAlign: true }),
    withFlags(
      { enableV12DynamicFloatingStyles: true },
      factory('floating-styles', {}),
    ),
    withFlags({ enableV12Autoalign: true }, factory('v12-autoalign', {})),
    factory('open', { open: true }),
    factory('open-selected', { open: true, ...selected }),
    factory('open-disabled-item', { open: true, items: 'objects' }),
  ];
};
// The three with a visible label to hide and an inline type.
const inlineListBoxVariants = (factory) => [
  factory('inline', { type: 'inline' }),
  factory('inline-invalid', {
    type: 'inline',
    invalid: true,
    invalidText: 'Invalid value',
  }),
  factory('hide-label', { hideLabel: true }),
];
const multiSelectVariants = (factory) => [
  ...listBoxVariants(factory, 'initialSelectedItems'),
  ...inlineListBoxVariants(factory),
  factory('open-item-titles', { open: true, useTitleInItem: true }),
  factory('open-select-all', { open: true, items: 'select-all' }),
];

const fluidDropdown = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidDropdown, {
      id: 'fluid-dropdown-1',
      titleText: 'Label',
      label: 'Choose an option',
      items: listBoxItems,
      ...props,
    }),
});

const fluidComboBox = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidComboBox, {
      id: 'fluid-combo-box-1',
      titleText: 'Label',
      label: 'Choose an option',
      items: listBoxItems,
      onChange: () => {},
      ...props,
    }),
});

const fluidMultiSelect = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidMultiSelect, {
      id: 'fluid-multi-select-1',
      titleText: 'Label',
      label: 'Choose an option',
      items: listBoxItems,
      ...props,
    }),
});

// The same variants, as the stories of Carbon React's three list boxes.
const fluidListBoxVariants = (factory, selection) => [
  factory('default', {}),
  factory('condensed', { isCondensed: true }),
  factory('invalid', { invalid: true, invalidText: 'Invalid value' }),
  factory('warn', { warn: true, warnText: 'Warning message' }),
  factory('disabled', { disabled: true }),
  factory('read-only', { readOnly: true }),
  factory('selected', {
    [selection]:
      selection === 'initialSelectedItem' ? 'Option 2' : ['Option 2'],
  }),
  withFlags(
    { enableV12DynamicFloatingStyles: true },
    factory('floating-styles', {}),
  ),
  withFlags({ enableV12Autoalign: true }, factory('v12-autoalign', {})),
];

// Carbon React's FluidDatePicker story spreads the same props onto the picker
// and its inputs; a `range` picker has two inputs, a `simple` or `single` one.
// The picker's `invalidText` and `warnText` only land on its wrapper <div> as
// unknown attributes, so the fixtures give the texts to the inputs.
const fluidDatePicker = (name, datePickerType, props) => ({
  name,
  props: { datePickerType, ...props },
  createElement: (React, Carbon) => {
    const { readOnly, invalid, invalidText, warn, warnText, ...inputProps } =
      props;
    const shared = { readOnly, invalid, invalidText, warn, warnText };
    const input = (id, labelText) =>
      React.createElement(Carbon.FluidDatePickerInput, {
        id,
        labelText,
        placeholder: 'mm/dd/yyyy',
        ...shared,
        ...inputProps,
      });
    return React.createElement(
      Carbon.FluidDatePicker,
      { datePickerType, readOnly, invalid, warn },
      datePickerType === 'range'
        ? [
            input('fluid-date-picker-start', 'Start date'),
            input('fluid-date-picker-end', 'End date'),
          ]
        : input('fluid-date-picker-1', 'Fluid date picker label'),
    );
  },
});

const fluidDatePickerInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidDatePickerInput, {
      id: 'fluid-date-picker-input-1',
      labelText: 'Fluid date picker input label',
      placeholder: 'mm/dd/yyyy',
      ...props,
    }),
});

const fluidDatePickerSkeleton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FluidDatePickerSkeleton, props),
});

// As in Carbon React's stories, the picker takes `datePickerType`, `light`,
// `short`, `readOnly` (which its inputs inherit), `value` and `className`, and
// every other prop goes to its inputs (`range` has two). `decorator` puts an
// AILabel in each input and `inputClassName` is each input's `className`. The
// input renders a Fragment, which Ember's wrapper stands in for, so most of its
// variants are the picker's.
const datePickerOf =
  (components, id) =>
  (name, datePickerType, props = {}) => ({
    name,
    props: { datePickerType, ...props },
    createElement: (React, Carbon) => {
      const { DatePicker, DatePickerInput } = components(Carbon);
      const {
        light,
        short,
        readOnly,
        value,
        className,
        decorator,
        inputClassName,
        ...inputProps
      } = props;
      const input = (suffix, labelText) =>
        React.createElement(DatePickerInput, {
          key: suffix,
          id: `${id}-${suffix}`,
          labelText,
          placeholder: 'mm/dd/yyyy',
          className: inputClassName,
          ...(decorator && { decorator: React.createElement(Carbon.AILabel) }),
          ...inputProps,
        });

      return React.createElement(
        DatePicker,
        { datePickerType, light, short, readOnly, value, className },
        datePickerType === 'range'
          ? [input('start', 'Start date'), input('end', 'End date')]
          : input('1', 'Date Picker label'),
      );
    },
  });

const datePicker = datePickerOf((Carbon) => Carbon, 'date-picker');
// The calendar flatpickr adds to the page, opened as a click does. Its month is
// a past one, so no day is today's.
const datePickerCalendar = (name, datePickerType, props) => ({
  ...datePicker(name, datePickerType, props),
  pickRoot: (container) => {
    const { calendarContainer, open } =
      container.querySelector('input')._flatpickr;

    open();

    return calendarContainer;
  },
});

const datePickerInput = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) => {
    const { decorator, ...rest } = props;

    return React.createElement(Carbon.DatePickerInput, {
      id: 'date-picker-input-1',
      labelText: 'Date picker input label',
      placeholder: 'mm/dd/yyyy',
      ...(decorator && { decorator: React.createElement(Carbon.AILabel) }),
      ...rest,
    });
  },
});

// Carbon React exports the next DatePicker only as `preview__DatePicker`, a
// namespace of it, its input and its skeleton. Its calendar opens from an
// interaction and shows today's month, so only closed pickers are compared.
const previewDatePicker = datePickerOf(
  (Carbon) => Carbon.preview__DatePicker,
  'preview-date-picker',
);

const previewDatePickerSkeleton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.preview__DatePicker.DatePickerSkeleton, props),
});

// Upstream renders a Fragment of 3 sibling elements (the visible `<button>`,
// a visually-hidden `<label>`, and a visually-hidden file `<input>`) rather
// than one wrapping element. Ember's `file-uploader-button.gts` root (per
// its `Element: HTMLButtonElement` signature) is just the `<button>` -
// scope the comparison to that (see `pickRoot`), matching the component's
// own addressable root rather than the whole 3-node Fragment.
const fileUploaderButton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FileUploaderButton, props),
  pickRoot: (container) => container.children[0],
});

const fileUploaderDropContainer = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FileUploaderDropContainer, props),
});

// No files are ever added (simulating a real file pick/drop needs a File
// API round-trip this offline jsdom harness doesn't attempt anywhere else
// either), so every variant here only exercises the label/description/
// button empty-state markup, not the per-file `cds--file-container` rows.
const fileUploader = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FileUploader, {
      filenameStatus: 'edit',
      ...props,
    }),
});

// jsdom measures nothing, so the name is never cut off, which would put it in a
// tooltip.
const fileUploaderItem = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FileUploaderItem, {
      name: 'a file.txt',
      ...props,
    }),
});

const form = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Form, props, 'Form content'),
});

const formGroup = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.FormGroup,
      { legendText: 'Group label', ...props },
      'Form group content',
    ),
});

const formItem = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FormItem, props, 'Form item content'),
});

const formLabel = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.FormLabel, props, 'Form label'),
});

// Closed: Carbon React renders the menu only while it's open.
const menuButton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.MenuButton,
      { label: 'Actions', ...props },
      React.createElement(Carbon.MenuItem, { label: 'First action' }),
    ),
});

const comboButton = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.ComboButton,
      { label: 'Primary action', ...props },
      React.createElement(Carbon.MenuItem, { label: 'Second action' }),
    ),
});

// Listed in Carbon's order, which a fluid set sorts them into: ours
// renders them as written.
const buttonSet = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.ButtonSet,
      props,
      React.createElement(
        Carbon.Button,
        { kind: 'secondary', key: 's' },
        'Cancel',
      ),
      React.createElement(Carbon.Button, { kind: 'primary', key: 'p' }, 'Save'),
    ),
});

const stack = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Stack, props, 'Stack content'),
});

const layer = (name, props, children = 'Layer content') => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Layer,
      props,
      typeof children === 'function' ? children(React, Carbon) : children,
    ),
});

const theme = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Theme, props, 'Theme content'),
});

// Without a `TextDirection` or another `Text` around it:
// tests/components/text-direction-test.gts covers those.
const text = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.preview_Text, props, 'Text content'),
});

const layout = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.preview_Layout, props, 'Layout content'),
});

// See this file's top-of-file `CarbonLayoutConstraint` import comment for
// why this renders through its own direct import rather than the `Carbon`
// param every other factory here uses.
const layoutConstraint = (name, props) => ({
  name,
  props,
  createElement: (React) =>
    React.createElement(
      CarbonLayoutConstraint,
      props,
      'Layout constraint content',
    ),
});

const layoutDirection = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.preview_LayoutDirection,
      props,
      'Layout direction content',
    ),
});

const progressBar = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.ProgressBar, {
      label: 'Uploading file',
      ...props,
    }),
});

// Renders 3 real `ProgressStep` children (matching progress-indicator.gts's
// own class-doc example) with per-step prop overrides, so a variant can
// exercise e.g. one invalid/disabled/described step among otherwise-plain
// ones without every variant needing its own bespoke step list.
const progressIndicator = (name, props, stepOverrides = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.ProgressIndicator,
      props,
      React.createElement(Carbon.ProgressStep, {
        key: '0',
        label: 'First step',
        ...stepOverrides[0],
      }),
      React.createElement(Carbon.ProgressStep, {
        key: '1',
        label: 'Second step',
        ...stepOverrides[1],
      }),
      React.createElement(Carbon.ProgressStep, {
        key: '2',
        label: 'Third step',
        ...stepOverrides[2],
      }),
    ),
});

// Like Text/Layout/LayoutConstraint/LayoutDirection above, IconIndicator has
// no bare top-level export - only `preview__IconIndicator`/
// `unstable__IconIndicator` (confirmed via a throwaway `Object.keys` dump of
// the real package - note the double underscore, unlike `preview_Text`'s
// single one). Same "still marked experimental upstream" caveat applies.
const iconIndicator = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.preview__IconIndicator, {
      kind: 'succeeded',
      label: 'Succeeded',
      ...props,
    }),
});

// Same no-bare-export situation as IconIndicator above -
// `preview__ShapeIndicator`/`unstable__ShapeIndicator` only.
const shapeIndicator = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.preview__ShapeIndicator, {
      kind: 'stable',
      label: 'Stable',
      ...props,
    }),
});

const slider = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Slider, {
      id: 'slider-1',
      labelText: 'Slider label',
      min: 0,
      max: 100,
      value: 50,
      ...props,
    }),
});

// Renders 3 real `AccordionItem` children with per-item prop overrides
// (same shape as `progressIndicator` above), so a variant can exercise one
// open/disabled item among otherwise-plain ones.
const accordion = (name, props, itemOverrides = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Accordion,
      props,
      ['First section', 'Second section', 'Third section'].map((title, i) =>
        React.createElement(
          Carbon.AccordionItem,
          { key: String(i), title, ...itemOverrides[i] },
          `${title} content`,
        ),
      ),
    ),
});

// Upstream's `selection` is a per-`StructuredListRow` prop, not read from
// the wrapper's context (only the selected-row *state* is shared via
// context) - so it's passed to the wrapper *and* every row here, header
// row included, or the selection icon cell would never render. Every body
// row gets an explicit `id` and its `StructuredListInput` an explicit
// `name`: upstream's input `value` is the row id and its default `name` is
// built from `useId`, and neither attribute is id-canonicalized by
// normalize-dom.mjs (only `id` and id-*reference* attributes are), so
// leaving them generated would record a guaranteed, meaningless diff.
const STRUCTURED_LIST_ROWS = ['row-1', 'row-2'];
const structuredList = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) => {
    const { selection } = props;
    return React.createElement(
      Carbon.StructuredListWrapper,
      props,
      React.createElement(
        Carbon.StructuredListHead,
        null,
        React.createElement(
          Carbon.StructuredListRow,
          { head: true, selection },
          React.createElement(
            Carbon.StructuredListCell,
            { head: true },
            'Column A',
          ),
          React.createElement(
            Carbon.StructuredListCell,
            { head: true },
            'Column B',
          ),
        ),
      ),
      React.createElement(
        Carbon.StructuredListBody,
        null,
        STRUCTURED_LIST_ROWS.map((id, i) =>
          React.createElement(
            Carbon.StructuredListRow,
            { key: id, id, selection },
            selection
              ? React.createElement(Carbon.StructuredListInput, {
                  id: `${id}-input`,
                  name: 'structured-list-input',
                  title: `Row ${i + 1}`,
                })
              : null,
            React.createElement(
              Carbon.StructuredListCell,
              { noWrap: i === 0 },
              `Row ${i + 1} A`,
            ),
            React.createElement(
              Carbon.StructuredListCell,
              null,
              `Row ${i + 1} B`,
            ),
          ),
        ),
      ),
    );
  },
});

// Hand-built tables. `table(...)` renders the parts in a small table; the
// header, row and cell variants render one table around the part under
// test, and the fixture's root is that part's own element (or the table's
// wrapper for `Table`).
const tableBody = (
  React,
  Carbon,
  rowProps = {},
  cellProps = {},
  decorator = null,
) => [
  React.createElement(
    Carbon.TableHead,
    { key: 'head' },
    React.createElement(
      Carbon.TableRow,
      null,
      React.createElement(Carbon.TableHeader, null, 'Name'),
      React.createElement(Carbon.TableHeader, null, 'Role'),
    ),
  ),
  React.createElement(
    Carbon.TableBody,
    { key: 'body' },
    React.createElement(
      Carbon.TableRow,
      rowProps,
      decorator,
      React.createElement(Carbon.TableCell, cellProps, 'Ada'),
      React.createElement(Carbon.TableCell, null, 'Engineer'),
    ),
    React.createElement(
      Carbon.TableRow,
      null,
      React.createElement(Carbon.TableCell, null, 'Grace'),
      React.createElement(Carbon.TableCell, null, 'Admiral'),
    ),
  ),
];

// The cell with a row's AI label.
const tableDecorator = (React, Carbon) =>
  React.createElement(Carbon.TableDecoratorRow, {
    decorator: React.createElement(Carbon.AILabel, { 'aria-label': 'AI' }),
  });

const table = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.Table, props, ...tableBody(React, Carbon)),
});

const tableContainer = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TableContainer,
      props,
      React.createElement(
        Carbon.Table,
        props.stickyHeader ? { stickyHeader: true } : null,
        ...tableBody(React, Carbon),
      ),
    ),
});

// A header's own element: the `<th>` in a table around it.
const tableHeader = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Table,
      null,
      React.createElement(
        Carbon.TableHead,
        null,
        React.createElement(
          Carbon.TableRow,
          null,
          React.createElement(
            Carbon.TableHeader,
            decorator
              ? { ...props, decorator: React.createElement(Carbon.AILabel) }
              : props,
            'Name',
          ),
        ),
      ),
    ),
  pickRoot: (container) => container.querySelector('th'),
});

const tableRow = (name, props, { decorator = false } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Table,
      null,
      ...tableBody(
        React,
        Carbon,
        props,
        {},
        decorator ? tableDecorator(React, Carbon) : null,
      ),
    ),
  pickRoot: (container) => container.querySelector('tbody > tr'),
});

const tableCell = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Table,
      null,
      ...tableBody(React, Carbon, {}, props),
    ),
  pickRoot: (container) => container.querySelector('tbody td'),
});

// A whole DataTable, built from its render props: its generated ids and the
// aria wiring between its parts (the headers, selection, expansion and batch
// actions). `parts` picks what the table has; it is part of `props` so the
// fixture records it.
const DATA_TABLE_HEADERS = [
  { key: 'name', header: 'Name' },
  { key: 'role', header: 'Role' },
];
const DATA_TABLE_ROWS = [
  { id: 'a', name: 'Ada', role: 'Engineer' },
  { id: 'b', name: 'Grace', role: 'Admiral' },
];

const dataTable = (name, props = {}) => ({
  name,
  props,
  createElement: (React, Carbon) => {
    const { parts = {}, rows = DATA_TABLE_ROWS, ...tableProps } = props;
    const h = React.createElement;
    const noop = () => {};
    return h(
      Carbon.DataTable,
      { rows, headers: DATA_TABLE_HEADERS, ...tableProps },
      (t) =>
        h(
          Carbon.TableContainer,
          { title: 'Team', ...t.getTableContainerProps() },
          parts.batchActions
            ? h(
                Carbon.TableToolbar,
                t.getToolbarProps(),
                h(
                  Carbon.TableBatchActions,
                  t.getBatchActionProps(),
                  h(
                    Carbon.TableBatchAction,
                    { key: 'a', onClick: noop },
                    'Add',
                  ),
                ),
              )
            : null,
          h(
            Carbon.Table,
            t.getTableProps(),
            h(
              Carbon.TableHead,
              null,
              h(
                Carbon.TableRow,
                null,
                parts.expand
                  ? h(Carbon.TableExpandHeader, {
                      enableToggle: true,
                      ...t.getExpandHeaderProps(),
                    })
                  : null,
                parts.select === 'multi'
                  ? h(Carbon.TableSelectAll, t.getSelectionProps())
                  : parts.select === 'radio'
                    ? h('th', { scope: 'col' })
                    : null,
                ...t.headers.map((header) =>
                  h(
                    Carbon.TableHeader,
                    t.getHeaderProps({ header }),
                    header.header,
                  ),
                ),
              ),
            ),
            h(
              Carbon.TableBody,
              null,
              ...t.rows.map((row) =>
                h(
                  React.Fragment,
                  { key: row.id },
                  h(
                    parts.expand ? Carbon.TableExpandRow : Carbon.TableRow,
                    t.getRowProps({ row }),
                    parts.select
                      ? h(Carbon.TableSelectRow, t.getSelectionProps({ row }))
                      : null,
                    ...row.cells.map((cell) =>
                      h(Carbon.TableCell, t.getCellProps({ cell }), cell.value),
                    ),
                  ),
                  parts.expand
                    ? h(
                        Carbon.TableExpandedRow,
                        {
                          colSpan: t.headers.length + (parts.select ? 2 : 1),
                          ...t.getExpandedRowProps({ row }),
                        },
                        'Details',
                      )
                    : null,
                ),
              ),
            ),
          ),
        ),
    );
  },
});

// The toolbar and batch-action parts. The toolbar variants render the part
// in the toolbar it belongs in; `pickRoot` finds the part's own element.
const tableToolbar = (name, props, children = () => []) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TableToolbar,
      props,
      React.createElement(
        Carbon.TableToolbarContent,
        null,
        ...children(React, Carbon),
      ),
    ),
});

const tableToolbarPart = (name, props, root) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TableToolbar,
      props.toolbar ?? null,
      React.createElement(
        Carbon.TableToolbarContent,
        null,
        React.createElement(Carbon[root.part], root.props ?? {}),
      ),
    ),
  pickRoot: (container) => container.querySelector(root.selector),
});

const tableToolbarMenu = (name, props, { root = 'trigger' } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TableToolbarMenu,
      { 'aria-label': 'Toolbar menu', ...props },
      React.createElement(
        Carbon.TableToolbarAction,
        { key: 'a', onClick: () => {} },
        'Refresh data',
      ),
      React.createElement(
        Carbon.TableToolbarAction,
        { key: 'b', onClick: () => {} },
        'Download',
      ),
    ),
  pickRoot: (container) =>
    container.ownerDocument.querySelector(
      root === 'trigger'
        ? 'button.cds--overflow-menu'
        : root === 'action'
          ? '.cds--overflow-menu-options li'
          : '.cds--overflow-menu-options',
    ),
  idScope: (container) => container.ownerDocument.body,
});

const tableBatchActions = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TableBatchActions,
      { onCancel: () => {}, totalSelected: 0, ...props },
      React.createElement(Carbon.TableBatchAction, { key: 'a' }, 'Add'),
    ),
});

const tableBatchAction = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.TableBatchAction, props, 'Add'),
});

const tableActionList = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.TableActionList, props, 'Actions'),
});

// The selection cells, each in the table around it: the `<th>` of a header
// row, and the first `<td>` of a body row.
const tableSelectAll = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Table,
      null,
      React.createElement(
        Carbon.TableHead,
        null,
        React.createElement(
          Carbon.TableRow,
          null,
          React.createElement(Carbon.TableSelectAll, {
            id: 'select-all',
            name: 'select-all',
            onSelect: () => {},
            ...props,
          }),
          React.createElement(Carbon.TableHeader, null, 'Name'),
        ),
      ),
    ),
  pickRoot: (container) => container.querySelector('th'),
});

const tableSelectRow = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Table,
      null,
      React.createElement(
        Carbon.TableBody,
        null,
        React.createElement(
          Carbon.TableRow,
          null,
          React.createElement(Carbon.TableSelectRow, {
            id: 'select-row',
            name: 'select-row',
            onSelect: () => {},
            ...props,
          }),
          React.createElement(Carbon.TableCell, null, 'Ada'),
        ),
      ),
    ),
  pickRoot: (container) => container.querySelector('td'),
});

// The expansion parts, each in a table with an expand header, an expandable
// row and the row it expands; the fixture's root is the part under test.
const tableExpansion = (name, pick, { header, row, expanded, decorator }) => ({
  name,
  props: { header, row, expanded, decorator },
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Table,
      null,
      React.createElement(
        Carbon.TableHead,
        null,
        React.createElement(
          Carbon.TableRow,
          null,
          React.createElement(Carbon.TableExpandHeader, header ?? null),
          React.createElement(Carbon.TableHeader, null, 'Name'),
        ),
      ),
      React.createElement(
        Carbon.TableBody,
        null,
        React.createElement(
          Carbon.TableExpandRow,
          { onExpand: () => {}, ...row },
          decorator ? tableDecorator(React, Carbon) : null,
          React.createElement(Carbon.TableCell, null, 'Ada'),
        ),
        React.createElement(
          Carbon.TableExpandedRow,
          { colSpan: 3, ...expanded },
          'Details',
        ),
      ),
    ),
  pickRoot: (container) => container.querySelector(pick),
});

const tableExpandHeader = (name, header) =>
  tableExpansion(name, 'thead th.cds--table-expand', { header });
const tableExpandRow = (name, row, decorator) =>
  tableExpansion(name, 'tbody tr[data-parent-row]', { row, decorator });
const tableExpandedRow = (name, expanded) =>
  tableExpansion(name, 'tbody tr[data-child-row]', { expanded });
const tableDecoratorRow = (name) =>
  tableExpansion(name, 'tbody td.cds--table-column-decorator', {
    decorator: true,
  });

// `Tabs` itself is a context provider with no DOM of its own - it renders
// `TabList` (the `cds--tabs` root Ember's `Tabs` compares against, picked
// via `pickRoot`) followed by `TabPanels`' sibling panel `<div>`s. Every
// variant renders 3 real `Tab`/`TabPanel` pairs with per-tab prop overrides
// (same shape as `progressIndicator` above). `aria-label` is always passed
// explicitly: upstream leaves the tablist's `aria-label` unset unless given,
// while Ember's defaults to "List of tabs" - passing the same string on
// both sides keeps that default out of every variant's diff. Out-of-subtree
// ID references in `aria-controls` / `aria-labelledby` (pointing between the
// tab buttons in `TabList` and their sibling `TabPanel`s) are canonicalized
// by `normalize-dom.mjs` via parent container scanning.
const TAB_TITLES = ['First tab', 'Second tab', 'Third tab'];
const tabs = (
  name,
  props,
  { tabsProps = {}, tabOverrides = {}, pickPanel } = {},
) => ({
  name,
  props: { ...tabsProps, ...props },
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Tabs,
      tabsProps,
      React.createElement(
        Carbon.TabList,
        { 'aria-label': 'List of tabs', ...props },
        TAB_TITLES.map((title, i) =>
          React.createElement(
            Carbon.Tab,
            { key: String(i), ...tabOverrides[i] },
            title,
          ),
        ),
      ),
      React.createElement(
        Carbon.TabPanels,
        null,
        TAB_TITLES.map((title, i) =>
          React.createElement(
            Carbon.TabPanel,
            { key: String(i) },
            `${title} content`,
          ),
        ),
      ),
    ),
  // `pickPanel` compares the given panel instead of the tablist - `1` is the
  // first `TabPanel`, since `TabList`'s root is container child `0`.
  pickRoot: (container) => container.children[pickPanel ?? 0],
  idScope: (container) => container,
});

// `IconTab`s inside a `TabList`, compared as `tabs` compares a TabList (the
// panels resolve the tabs' `aria-controls`); each renders inside its
// Tooltip. `iconSize` "lg" gets 20px icons, as in Carbon React's Icon20Only
// story.
const ICON_TABS = [
  ['Activity', Activity],
  ['Chat', Chat],
  ['Notification', Notification],
];
const iconTabs = (name, props, { tabOverrides = {} } = {}) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.Tabs,
      null,
      React.createElement(
        Carbon.TabList,
        { 'aria-label': 'List of tabs', ...props },
        ICON_TABS.map(([label, Icon], i) =>
          React.createElement(
            Carbon.IconTab,
            { key: String(i), label, ...tabOverrides[i] },
            React.createElement(
              Icon,
              props.iconSize === 'lg' ? { size: 20 } : null,
            ),
          ),
        ),
      ),
      React.createElement(
        Carbon.TabPanels,
        null,
        ICON_TABS.map(([label], i) =>
          React.createElement(Carbon.TabPanel, { key: String(i) }, label),
        ),
      ),
    ),
  pickRoot: (container) => container.children[0],
  idScope: (container) => container,
});

// `TabsVertical` renders a Grid around its `TabListVertical` and panels (from
// the `md` breakpoint, which jsdom's matchMedia never matches below), so the
// Grid is the root compared.
const tabsVertical = (
  name,
  props,
  { tabsProps = {}, tabOverrides = {} } = {},
) => ({
  name,
  props: { ...tabsProps, ...props },
  createElement: (React, Carbon) =>
    React.createElement(
      Carbon.TabsVertical,
      tabsProps,
      React.createElement(
        Carbon.TabListVertical,
        { 'aria-label': 'List of tabs', ...props },
        TAB_TITLES.map((title, i) =>
          React.createElement(
            Carbon.Tab,
            { key: String(i), ...tabOverrides[i] },
            title,
          ),
        ),
      ),
      React.createElement(
        Carbon.TabPanels,
        null,
        TAB_TITLES.map((title, i) =>
          React.createElement(
            Carbon.TabPanel,
            { key: String(i) },
            `${title} content`,
          ),
        ),
      ),
    ),
  idScope: (container) => container,
});

// The real, standalone `@carbon/react` `TabContent` export (still exported
// upstream alongside `TabPanel`), not `TabPanel` - Ember's `TabContent` is
// its 1:1 port (a bare `selected` arg driving `hidden`, no Tabs context).
const tabContent = (name, props) => ({
  name,
  props,
  createElement: (React, Carbon) =>
    React.createElement(Carbon.TabContent, props, 'Tab content'),
});

// A Carbon for IBM Products component, from @carbon/ibm-products.
const ibmProducts = (component, name, props) => ({
  name,
  props,
  createElement: (React, _Carbon, IBMProducts) =>
    React.createElement(IBMProducts[component], props),
});

// A variant of Carbon React's PageHeader, whose parts `build` puts together
// from `{ h: React.createElement, PageHeader, Carbon }`.
const pageHeader = (name, build) => ({
  name,
  props: {},
  createElement: (React, Carbon) =>
    build({ h: React.createElement, PageHeader: Carbon.PageHeader, Carbon }),
});

// The breadcrumbs of most PageHeader variants.
const breadcrumbs = ({ h, PageHeader, Carbon }, ...extra) =>
  h(
    PageHeader.BreadcrumbOverflow,
    {
      noTrailingSlash: true,
      renderOverflowBreadcrumb: () =>
        h(
          Carbon.BreadcrumbItem,
          { 'data-floating-menu-container': true },
          'Overflow',
        ),
    },
    h(Carbon.BreadcrumbItem, { href: '/1' }, 'Breadcrumb 1'),
    h(Carbon.BreadcrumbItem, { href: '/2' }, 'Breadcrumb 2'),
    ...extra,
  );

export const COMPONENTS = [
  {
    name: 'Button',
    variants: [
      button('primary-lg', { kind: 'primary', size: 'lg' }),
      button('secondary', { kind: 'secondary', size: 'md' }),
      button('danger', { kind: 'danger', size: 'md' }),
      button('tertiary', { kind: 'tertiary', size: 'md' }),
      button('ghost', { kind: 'ghost', size: 'md' }),
      button('size-sm', { kind: 'primary', size: 'sm' }),
      button('size-md', { kind: 'primary', size: 'md' }),
      button('size-xl', { kind: 'primary', size: 'xl' }),
      button('disabled', { kind: 'primary', size: 'md', disabled: true }),
      button('default', {}),
      button('size-xs', { size: 'xs' }),
      button('size-2xl', { size: '2xl' }),
      button('danger-primary', { kind: 'danger--primary' }),
      button('danger-tertiary', { kind: 'danger--tertiary' }),
      button('danger-ghost', { kind: 'danger--ghost' }),
      button('danger-description', {
        kind: 'danger',
        dangerDescription: 'Deletes the project',
      }),
      button('danger-primary-description', {
        kind: 'danger--primary',
        dangerDescription: 'Deletes the project',
      }),
      button('expressive', { isExpressive: true, size: 'lg' }),
      button('href', { href: '#docs' }),
      button('href-disabled', { href: '#docs', disabled: true }),
      button('href-danger-description', {
        href: '#docs',
        kind: 'danger',
        dangerDescription: 'Deletes the project',
      }),
      button('with-icon', { renderIcon: 'Add', iconDescription: 'Add' }),
      button('icon-only', {
        hasIconOnly: true,
        renderIcon: 'Add',
        iconDescription: 'Add',
        kind: 'ghost',
      }),
      button('icon-only-selected', {
        hasIconOnly: true,
        renderIcon: 'Add',
        iconDescription: 'Add',
        kind: 'ghost',
        isSelected: true,
      }),
      button('icon-only-badge', {
        hasIconOnly: true,
        renderIcon: 'Add',
        iconDescription: 'Add',
        kind: 'ghost',
        size: 'lg',
        badgeCount: 4,
      }),
      withFlags(
        { enableV12Release: true },
        button('icon-only-v12-release', {
          hasIconOnly: true,
          renderIcon: 'Add',
          iconDescription: 'Add',
          kind: 'ghost',
        }),
      ),
      withFlags(
        { enableV12DynamicFloatingStyles: true },
        button('icon-only-floating-styles', {
          hasIconOnly: true,
          renderIcon: 'Add',
          iconDescription: 'Add',
          kind: 'ghost',
        }),
      ),
    ],
  },
  {
    name: 'PaginationNav',
    variants: [
      paginationNav('default', { totalItems: 25 }),
      paginationNav('page-12', { totalItems: 25, page: 12 }),
      paginationNav('last-page', { totalItems: 25, page: 24 }),
      paginationNav('few-items', { totalItems: 4 }),
      paginationNav('items-shown-4', { totalItems: 10, itemsShown: 4 }),
      paginationNav('size-sm', { totalItems: 25, size: 'sm', itemsShown: 6 }),
      paginationNav('size-md', { totalItems: 25, size: 'md' }),
      paginationNav('disable-overflow', {
        totalItems: 25,
        page: 12,
        disableOverflow: true,
      }),
      paginationNav('loop', { totalItems: 10, loop: true }),
      paginationNav('tooltip-alignment', {
        totalItems: 10,
        tooltipAlignment: 'end',
        tooltipPosition: 'right',
      }),
    ],
  },
  {
    name: 'IconButton',
    variants: [
      iconButton('default', {}),
      iconButton('ghost-selected', { kind: 'ghost', isSelected: true }),
      iconButton('size-sm', { size: 'sm' }),
      iconButton('disabled', { disabled: true }),
      iconButton('align-bottom', { align: 'bottom' }),
      iconButton('wrapper-classes', { wrapperClasses: 'custom-wrapper' }),
      iconButton('default-open', { defaultOpen: true }),
      iconButton('danger-description', {
        kind: 'danger--primary',
        dangerDescription: 'Deletes the item',
      }),
      iconButton('href', { href: '#docs' }),
      iconButton('badge', { kind: 'ghost', size: 'lg', badgeCount: 4 }),
      iconButton('badge-truncated', {
        kind: 'ghost',
        size: 'lg',
        badgeCount: 1000,
      }),
      iconButton('badge-dot', { kind: 'ghost', size: 'lg', badgeCount: 0 }),
      iconButton('href-badge', {
        href: '#docs',
        kind: 'ghost',
        size: 'lg',
        badgeCount: 4,
      }),
    ],
  },
  {
    name: 'ChatButton',
    variants: [
      chatButton('default', {}),
      chatButton('secondary-md', { kind: 'secondary', size: 'md' }),
      chatButton('ghost-sm', { kind: 'ghost', size: 'sm' }),
      chatButton('danger', { kind: 'danger' }),
      chatButton('tertiary', { kind: 'tertiary' }),
      chatButton('with-icon', { renderIcon: 'Add' }),
      chatButton('quick-action', {
        isQuickAction: true,
        kind: 'primary',
        size: 'lg',
      }),
      chatButton('quick-action-selected', {
        isQuickAction: true,
        isSelected: true,
      }),
      chatButton('disabled', { disabled: true }),
    ],
  },
  {
    name: 'ChatButtonSkeleton',
    variants: [
      chatButtonSkeleton('default', {}),
      chatButtonSkeleton('size-sm', { size: 'sm' }),
    ],
  },
  {
    name: 'Tag',
    variants: [
      tag('red', { type: 'red' }),
      tag('magenta', { type: 'magenta' }),
      tag('purple', { type: 'purple' }),
      tag('blue', { type: 'blue' }),
      tag('cyan', { type: 'cyan' }),
      tag('teal', { type: 'teal' }),
      tag('green', { type: 'green' }),
      tag('gray', { type: 'gray' }),
      tag('cool-gray', { type: 'cool-gray' }),
      tag('warm-gray', { type: 'warm-gray' }),
      tag('high-contrast', { type: 'high-contrast' }),
      tag('outline', { type: 'outline' }),
      tag('disabled', { type: 'gray', disabled: true }),
      tag('size-sm', { type: 'gray', size: 'sm' }),
      tag('size-lg', { type: 'gray', size: 'lg' }),
      tag('as-button', { type: 'gray', as: 'button' }),
    ],
  },
  {
    name: 'DismissibleTag',
    variants: [
      dismissibleTag('default', { type: 'red' }),
      dismissibleTag('disabled', { type: 'gray', disabled: true }),
      dismissibleTag('size-sm', { type: 'gray', size: 'sm' }),
      dismissibleTag('with-icon', { type: 'blue', renderIcon: 'Add' }),
      dismissibleTag('custom-title', {
        type: 'gray',
        title: 'Remove filter',
        tagTitle: 'Full tag title',
      }),
    ],
  },
  {
    name: 'OperationalTag',
    variants: [
      operationalTag('default', {}),
      operationalTag('red', { type: 'red' }),
      operationalTag('disabled', { disabled: true }),
      operationalTag('size-sm', { size: 'sm' }),
      operationalTag('with-icon', { renderIcon: 'Add' }),
    ],
  },
  {
    name: 'SelectableTag',
    variants: [
      selectableTag('default', {}),
      selectableTag('selected', { selected: true }),
      selectableTag('disabled', { disabled: true }),
      selectableTag('size-sm', { size: 'sm' }),
      selectableTag('with-icon', { renderIcon: 'Add' }),
    ],
  },
  {
    name: 'DefinitionTooltip',
    variants: [
      definitionTooltip('default', {}),
      definitionTooltip('default-open', { defaultOpen: true }),
      definitionTooltip('align-top', { align: 'top' }),
      definitionTooltip('auto-align', { autoAlign: true }),
      withFlags(
        { enableV12Autoalign: true },
        definitionTooltip('v12-autoalign', {}),
      ),
      withFlags(
        { enableV12Release: true },
        definitionTooltip('v12-release', {}),
      ),
      withFlags(
        { enableV12DynamicFloatingStyles: true },
        definitionTooltip('floating-styles', {}),
      ),
      definitionTooltip('class-names', {
        className: 'custom-popover',
        triggerClassName: 'custom-trigger',
      }),
      definitionTooltip('id', { id: 'url-definition' }),
    ],
  },
  {
    name: 'Popover',
    variants: [
      popover('closed', { open: false }),
      popover('open', {}),
      popover('align-top-start', { align: 'top-start' }),
      popover('align-right-end', { align: 'right-end' }),
      popover('no-caret', { caret: false }),
      popover('no-drop-shadow', { dropShadow: false }),
      popover('high-contrast', { highContrast: true }),
      popover('border', { border: true }),
      popover('background-token', { backgroundToken: 'background' }),
      popover('as-div', { as: 'div' }),
      popover('tab-tip', { isTabTip: true }),
      popover('tab-tip-closed', { isTabTip: true, open: false }),
      popover('auto-align', { autoAlign: true }),
      withFlags({ enableV12Release: true }, popover('v12-release', {})),
      withFlags(
        { enableV12DynamicFloatingStyles: true },
        popover('floating-styles', {}),
      ),
    ],
  },
  {
    name: 'Tooltip',
    variants: [
      tooltip('label', {}),
      tooltip('description', { description: 'Tooltip description' }),
      tooltip('open', { defaultOpen: true }),
      tooltip('align-bottom', { align: 'bottom' }),
      tooltip('align-left-start', { align: 'left-start' }),
      tooltip('no-high-contrast', { highContrast: false }),
      tooltip('drop-shadow', { dropShadow: true }),
      tooltip('auto-align', { autoAlign: true }),
    ],
  },
  {
    name: 'Toggletip',
    variants: [
      toggletip('default', {}),
      toggletip('open', { defaultOpen: true }),
      toggletip('align-right', { align: 'right' }),
      toggletip('button-label', { buttonLabel: 'Additional information' }),
      toggletip('as-div', { as: 'div' }),
      toggletip('auto-align', { autoAlign: true }),
    ],
  },
  {
    name: 'ToggletipLabel',
    variants: [
      toggletipLabel('default', {}),
      toggletipLabel('as-div', { as: 'div' }),
    ],
  },
  {
    name: 'AILabel',
    variants: [
      aiLabel('default', {}),
      aiLabel('open', { defaultOpen: true }),
      ...['mini', '2xs', 'sm', 'md', 'lg', 'xl'].map((size) =>
        aiLabel(`size-${size}`, { size }),
      ),
      aiLabel('inline', { kind: 'inline' }),
      aiLabel('inline-text', { kind: 'inline', textLabel: 'Text goes here' }),
      aiLabel('text-label', { textLabel: 'Text goes here' }),
      aiLabel('ai-text', { aiText: 'IA' }),
      aiLabel('align-bottom', { align: 'bottom' }),
      aiLabel('no-auto-align', { autoAlign: false }),
      aiLabel('class-name', { className: 'custom-class' }),
      aiLabel('revert', { revertActive: true }),
      aiLabel('revert-label', { revertActive: true, revertLabel: 'Undo' }),
    ],
  },
  {
    name: 'Loading',
    variants: [
      {
        name: 'overlay-active',
        props: {
          withOverlay: true,
          active: true,
          description: 'Active loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: true,
            active: true,
            description: 'Active loading indicator',
          }),
      },
      {
        name: 'overlay-active-small',
        props: {
          withOverlay: true,
          active: true,
          small: true,
          description: 'Active loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: true,
            active: true,
            small: true,
            description: 'Active loading indicator',
          }),
      },
      {
        name: 'overlay-inactive',
        props: {
          withOverlay: true,
          active: false,
          description: 'Stopped loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: true,
            active: false,
            description: 'Stopped loading indicator',
          }),
      },
      {
        name: 'overlay-inactive-small',
        props: {
          withOverlay: true,
          active: false,
          small: true,
          description: 'Stopped loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: true,
            active: false,
            small: true,
            description: 'Stopped loading indicator',
          }),
      },
      {
        name: 'plain-active',
        props: {
          withOverlay: false,
          active: true,
          description: 'Active loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: false,
            active: true,
            description: 'Active loading indicator',
          }),
      },
      {
        name: 'plain-active-small',
        props: {
          withOverlay: false,
          active: true,
          small: true,
          description: 'Active loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: false,
            active: true,
            small: true,
            description: 'Active loading indicator',
          }),
      },
      {
        name: 'plain-inactive',
        props: {
          withOverlay: false,
          active: false,
          description: 'Stopped loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: false,
            active: false,
            description: 'Stopped loading indicator',
          }),
      },
      {
        name: 'plain-inactive-small',
        props: {
          withOverlay: false,
          active: false,
          small: true,
          description: 'Stopped loading indicator',
        },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.Loading, {
            withOverlay: false,
            active: false,
            small: true,
            description: 'Stopped loading indicator',
          }),
      },
    ],
  },
  {
    name: 'Copy',
    variants: [
      copy('default', { 'aria-label': 'Copy' }),
      copy('align-top', { 'aria-label': 'Copy', align: 'top' }),
      copy('disabled', { 'aria-label': 'Copy', disabled: true }),
    ],
  },
  {
    name: 'CopyButton',
    variants: [
      copyButton('default', {}),
      copyButton('icon-description', { iconDescription: 'Duplicate' }),
      copyButton('align-top', { align: 'top' }),
      copyButton('disabled', { disabled: true }),
      copyButton('kind-ghost', { kind: 'ghost' }),
      copyButton('size-sm', { size: 'sm' }),
      copyButton('href', { href: '#', kind: 'ghost' }),
      copyButton('is-selected', { kind: 'ghost', isSelected: true }),
      copyButton('danger', {
        kind: 'danger',
        dangerDescription: 'Deletes the copy',
      }),
    ],
  },
  {
    name: 'CodeSnippet',
    variants: [
      codeSnippet('single', {}),
      codeSnippet('multi', { type: 'multi' }, 'line 1\nline 2'),
      codeSnippet('inline', { type: 'inline' }),
      codeSnippet('disabled', { disabled: true }),
      codeSnippet('multi-disabled', { type: 'multi', disabled: true }),
      codeSnippet('inline-disabled', { type: 'inline', disabled: true }),
      codeSnippet('hide-copy-button', { hideCopyButton: true }),
      codeSnippet('inline-hide-copy-button', {
        type: 'inline',
        hideCopyButton: true,
      }),
      codeSnippet('wrap-text', { type: 'multi', wrapText: true }),
      codeSnippet('aria-label', { 'aria-label': 'Install command' }),
      codeSnippet('copy-button-description', {
        copyButtonDescription: 'Copy the command',
      }),
      codeSnippet('align', { type: 'multi', align: 'top' }),
    ],
  },
  {
    name: 'InlineLoading',
    variants: [
      inlineLoading('active', {
        status: 'active',
        description: 'Active loading indicator',
      }),
      inlineLoading('icon-description', {
        status: 'active',
        iconDescription: 'Loading data...',
      }),
      inlineLoading('inactive', { status: 'inactive', description: 'Idle' }),
      inlineLoading('finished', {
        status: 'finished',
        description: 'Submitted!',
      }),
      inlineLoading('error', { status: 'error', description: 'Failed' }),
    ],
  },
  {
    name: 'Link',
    variants: [
      link('default', { href: '/about' }),
      link('disabled', { href: '/about', disabled: true }),
      link('inline', { href: '/about', inline: true }),
      link('visited', { href: '/about', visited: true }),
      link('size-sm', { href: '/about', size: 'sm' }),
      link('size-lg', { href: '/about', size: 'lg' }),
      link('target-blank', { href: '/about', target: '_blank' }),
      link('as-button', { as: 'button', href: '/about' }),
      link('with-icon', { href: '/about', renderIcon: 'Add' }),
    ],
  },
  {
    name: 'UnorderedList',
    variants: [
      unorderedList('default', {}),
      unorderedList('nested', { nested: true }),
      unorderedList('expressive', { isExpressive: true }),
    ],
  },
  {
    name: 'OrderedList',
    variants: [
      orderedList('default', {}),
      orderedList('nested', { nested: true }),
      orderedList('expressive', { isExpressive: true }),
      orderedList('native', { native: true }),
    ],
  },
  {
    // Covered on its own (in addition to as a child of the two list
    // fixtures above) since it's a separately exported component
    // (`ListItem`) with its own DOM shape (`Text`'s `dir='auto'`, see
    // list-item.gts) that a consumer can render outside of a list.
    name: 'ListItem',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.ListItem, {}, 'Item content'),
      },
    ],
  },
  {
    name: 'Grid',
    variants: [
      grid('default', {}),
      grid('condensed', { condensed: true }),
      grid('narrow', { narrow: true }),
      grid('full-width', { fullWidth: true }),
      grid('with-row-gap', { withRowGap: true }),
      grid('align-start', { align: 'start' }),
      grid('align-end', { align: 'end' }),
      grid('columns', {}, (React, Carbon) => [
        React.createElement(
          Carbon.Column,
          { key: 'a', sm: 4, md: { span: 4, offset: 2 }, lg: '75%' },
          'Spans',
        ),
        React.createElement(
          Carbon.Column,
          { key: 'b', lg: { start: 3, end: 9 }, span: 8 },
          'Lines',
        ),
      ]),
      grid('subgrid', {}, (React, Carbon) =>
        React.createElement(
          Carbon.Grid,
          { narrow: true, withRowGap: true },
          'Subgrid content',
        ),
      ),
    ],
  },
  {
    name: 'FlexGrid',
    variants: [
      flexGrid('default', {}),
      flexGrid('condensed', { condensed: true }),
      flexGrid('narrow', { narrow: true }),
      flexGrid('full-width', { fullWidth: true }),
      flexGrid('with-row-gap', { withRowGap: true }),
    ],
  },
  {
    name: 'Row',
    variants: [
      gridRow('default', {}),
      gridRow('condensed', { condensed: true }),
      gridRow('narrow', { narrow: true }),
    ],
  },
  {
    name: 'Column',
    variants: [
      gridColumn('default', {}),
      gridColumn('sm', { sm: 2 }),
      gridColumn('multi-breakpoint', { sm: 4, md: 4, lg: 8 }),
      gridColumn('auto', { lg: true }),
      gridColumn('offset', { lg: { span: 4, offset: 2 } }),
    ],
  },
  {
    name: 'ColumnHang',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.ColumnHang, {}, 'Hang content'),
      },
    ],
  },
  {
    name: 'ToastNotification',
    variants: [
      ...NOTIFICATION_KINDS.map((kind) =>
        toastNotification(kind, {
          kind,
          ...NOTIFICATION_CONTENT,
          caption: 'Notification caption',
        }),
      ),
      toastNotification('low-contrast', {
        lowContrast: true,
        ...NOTIFICATION_CONTENT,
      }),
      toastNotification('hide-close-button', {
        hideCloseButton: true,
        ...NOTIFICATION_CONTENT,
      }),
      toastNotification('title-only', { title: 'Notification title' }),
      toastNotification('labels', {
        ...NOTIFICATION_CONTENT,
        'aria-label': 'Dismiss',
        statusIconDescription: 'Problem',
      }),
    ],
  },
  {
    name: 'InlineNotification',
    variants: [
      ...NOTIFICATION_KINDS.map((kind) =>
        inlineNotification(kind, { kind, ...NOTIFICATION_CONTENT }),
      ),
      inlineNotification('low-contrast', {
        lowContrast: true,
        ...NOTIFICATION_CONTENT,
      }),
      inlineNotification('hide-close-button', {
        hideCloseButton: true,
        ...NOTIFICATION_CONTENT,
      }),
      inlineNotification('title-only', { title: 'Notification title' }),
    ],
  },
  {
    name: 'ActionableNotification',
    variants: [
      actionableNotification('default', {
        actionButtonLabel: 'Action',
        caption: 'Notification caption',
        ...NOTIFICATION_CONTENT,
      }),
      actionableNotification('inline', {
        actionButtonLabel: 'Action',
        inline: true,
        kind: 'success',
        ...NOTIFICATION_CONTENT,
      }),
      actionableNotification('low-contrast', {
        actionButtonLabel: 'Action',
        lowContrast: true,
        kind: 'info',
        ...NOTIFICATION_CONTENT,
      }),
      actionableNotification('hide-close-button', {
        actionButtonLabel: 'Action',
        hideCloseButton: true,
        ...NOTIFICATION_CONTENT,
      }),
      actionableNotification('no-action', NOTIFICATION_CONTENT),
      actionableNotification('subtitle-only', {
        subtitle: 'Notification subtitle',
        role: 'status',
      }),
    ],
  },
  {
    name: 'Callout',
    variants: [
      callout('info', NOTIFICATION_CONTENT),
      callout('warning', { kind: 'warning', ...NOTIFICATION_CONTENT }),
      callout('low-contrast', { lowContrast: true, ...NOTIFICATION_CONTENT }),
      callout('with-action', {
        actionButtonLabel: 'Action',
        titleId: 'callout-title',
        ...NOTIFICATION_CONTENT,
      }),
    ],
  },
  {
    name: 'NotificationButton',
    variants: ['toast', 'inline', 'actionable'].map((notificationType) =>
      notification('NotificationButton')(notificationType, {
        notificationType,
      }),
    ),
  },
  {
    name: 'NotificationActionButton',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.NotificationActionButton, {}, 'Action'),
      },
      {
        name: 'inline',
        props: { inline: true },
        createElement: (React, Carbon) =>
          React.createElement(
            Carbon.NotificationActionButton,
            { inline: true },
            'Action',
          ),
      },
    ],
  },
  {
    name: 'Tile',
    variants: [
      tile('default', {}),
      tile('decorator', {}, { decorator: true }),
      tile(
        'decorator-rounded',
        { hasRoundedCorners: true },
        { decorator: true },
      ),
    ],
  },
  {
    name: 'ClickableTile',
    variants: [
      clickableTile('default', { href: '#' }),
      clickableTile('clicked', { href: '#', clicked: true }),
      clickableTile('disabled', { href: '#', disabled: true }),
      clickableTile('ai-icon', { href: '#', decorator: true }),
      clickableTile('ai-icon-rounded', {
        href: '#',
        decorator: true,
        hasRoundedCorners: true,
      }),
      clickableTile('decorator', { href: '#' }, { decorator: true }),
      clickableTile(
        'decorator-rounded',
        { href: '#', hasRoundedCorners: true },
        { decorator: true },
      ),
      withFlags(
        { enableV12TileDefaultIcons: true },
        clickableTile('default-icons', { href: '#' }),
      ),
      withFlags(
        { enableV12TileDefaultIcons: true },
        clickableTile('default-icons-disabled', { href: '#', disabled: true }),
      ),
    ],
  },
  {
    name: 'RadioTile',
    variants: [
      radioTile('default', { value: 'a' }),
      radioTile('checked', { value: 'a', checked: true }),
      radioTile('disabled', { value: 'a', disabled: true }),
      radioTile('decorator', { value: 'a' }, { decorator: true }),
      radioTile(
        'decorator-rounded',
        { value: 'a', hasRoundedCorners: true },
        { decorator: true },
      ),
      withFlags(
        { enableV12TileRadioIcons: true },
        radioTile('radio-icons', { value: 'a' }),
      ),
      withFlags(
        { enableV12TileRadioIcons: true },
        radioTile('radio-icons-checked', { value: 'a', checked: true }),
      ),
    ],
  },
  {
    name: 'TileGroup',
    variants: [
      tileGroup('default', {
        name: 'tiles',
        legend: 'Choose one',
        defaultSelected: 'a',
      }),
    ],
  },
  {
    name: 'TileAboveTheFoldContent',
    variants: [tileAboveTheFoldContent('default', {})],
  },
  {
    name: 'TileBelowTheFoldContent',
    variants: [tileBelowTheFoldContent('default', {})],
  },
  {
    name: 'SelectableTile',
    variants: [
      selectableTile('default', {}),
      selectableTile('selected', { selected: true }),
      selectableTile('disabled', { disabled: true }),
      selectableTile('decorator', {}, { decorator: true }),
      selectableTile(
        'decorator-rounded',
        { hasRoundedCorners: true },
        { decorator: true },
      ),
    ],
  },
  {
    name: 'ExpandableTile',
    variants: [
      expandableTile('default', {}),
      expandableTile('expanded', { expanded: true }),
      expandableTile('decorator', {}, { decorator: true }),
    ],
  },
  {
    name: 'SkeletonIcon',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.SkeletonIcon, {}),
      },
    ],
  },
  {
    name: 'SkeletonPlaceholder',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.SkeletonPlaceholder, {}),
      },
    ],
  },
  {
    // A real, verified-against-source gap this file's variants can't
    // surface: upstream's multi-line (`paragraph`) branch spreads its
    // `...rest` (any extra HTML attribute beyond `heading`/`lineCount`/
    // `paragraph`/`width`/`className`) onto *every* `<p>` line and gives
    // the wrapping `<div>` nothing at all, while Ember's `isMultiLine`
    // branch puts `...attributes` on the wrapping `<div>` and nothing on
    // the inner `<p>`s (see skeleton-text.gts). None of the variants below
    // pass any such extra attribute, so this never shows up as a diff here
    // - deliberately not exercised (and so not fixed), same as this file's
    // `title`/`text`/`caption` note above; worth its own follow-up.
    name: 'SkeletonText',
    variants: [
      skeletonText('default', {}),
      skeletonText('heading', { heading: true }),
      skeletonText('paragraph', { paragraph: true }),
      skeletonText('paragraph-line-count', { paragraph: true, lineCount: 5 }),
      skeletonText('paragraph-width-px', { paragraph: true, width: '300px' }),
    ],
  },
  {
    name: 'TextAreaSkeleton',
    variants: [
      textAreaSkeleton('default', {}),
      textAreaSkeleton('hide-label', { hideLabel: true }),
    ],
  },
  {
    name: 'SliderSkeleton',
    variants: [
      sliderSkeleton('default', {}),
      sliderSkeleton('hide-label', { hideLabel: true }),
      sliderSkeleton('two-handles', { twoHandles: true }),
      sliderSkeleton('two-handles-labelled', {
        twoHandles: true,
        ariaLabel: 'Lower bound',
        unstable_ariaLabelHandleUpper: 'Upper bound',
      }),
    ],
  },
  {
    name: 'FileUploaderSkeleton',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.FileUploaderSkeleton, {}),
      },
    ],
  },
  {
    // `hideLabel` is a real @carbon/react Checkbox prop (wraps the label
    // text in a `cds--visually-hidden` div) but checkbox.gts has no
    // `@hideLabel` arg at all - out of scope per this file's own scoping
    // rule (unlike RadioButton's `hide-label` variant below, which is a
    // real arg on both sides).
    name: 'Checkbox',
    variants: [
      checkbox('default', {}),
      checkbox('checked', { checked: true }),
      checkbox('indeterminate', { indeterminate: true }),
      checkbox('disabled', { disabled: true }),
      checkbox('read-only', { readOnly: true }),
      checkbox('hide-label', { hideLabel: true }),
      checkbox('helper-text', { helperText: 'Helper text' }),
      checkbox('invalid', { invalid: true, invalidText: 'Invalid selection' }),
      checkbox('warn', { warn: true, warnText: 'Warning message' }),
    ],
  },
  {
    name: 'CheckboxGroup',
    variants: [
      checkboxGroup('default', {}),
      checkboxGroup('horizontal', { orientation: 'horizontal' }),
      checkboxGroup('legend-id', { legendId: 'group-legend' }),
      checkboxGroup('disabled', { disabled: true }),
      checkboxGroup('read-only', { readOnly: true }),
      checkboxGroup('helper-text', { helperText: 'Helper text' }),
      checkboxGroup('invalid', {
        invalid: true,
        invalidText: 'Invalid selection',
      }),
      checkboxGroup('warn', { warn: true, warnText: 'Warning message' }),
      checkboxGroup('decorator', {}, { decorator: true }),
    ],
  },
  {
    name: 'InlineCheckbox',
    variants: [
      inlineCheckbox('default', {}),
      inlineCheckbox('checked', { checked: true }),
      inlineCheckbox('indeterminate', { indeterminate: true }),
      inlineCheckbox('disabled', { disabled: true }),
      inlineCheckbox('title', { title: 'Select this row' }),
    ],
  },
  {
    name: 'RadioButton',
    variants: [
      radioButton('default', {}),
      radioButton('checked', { checked: true }),
      radioButton('disabled', { disabled: true }),
      radioButton('label-position-left', { labelPosition: 'left' }),
      radioButton('hide-label', { hideLabel: true }),
      radioButton('no-value', { value: undefined }),
      radioButton('invalid', { invalid: true, invalidText: 'Invalid value' }),
      radioButton('warn', { warn: true, warnText: 'Warning message' }),
    ],
  },
  {
    name: 'RadioButtonGroup',
    variants: [
      radioButtonGroup('default', {}),
      radioButtonGroup('vertical', { orientation: 'vertical' }),
      radioButtonGroup('label-position-left', { labelPosition: 'left' }),
      radioButtonGroup('disabled', { disabled: true }),
      radioButtonGroup('default-selected', { defaultSelected: 'a' }),
      radioButtonGroup('read-only', { readOnly: true }),
      radioButtonGroup('invalid', {
        invalid: true,
        invalidText: 'Invalid selection',
      }),
      radioButtonGroup('warn', { warn: true, warnText: 'Warning message' }),
      radioButtonGroup('helper-text', { helperText: 'Helper text' }),
    ],
  },
  {
    name: 'Toggle',
    variants: [
      toggle('default', {}),
      toggle('toggled', { toggled: true }),
      toggle('disabled', { disabled: true }),
      toggle('size-sm', { size: 'sm' }),
      toggle('read-only', { readOnly: true }),
      toggle('size-sm-read-only', { size: 'sm', readOnly: true }),
      toggle('hide-label', { hideLabel: true }),
      toggle('state-labels', { labelA: 'No', labelB: 'Yes' }),
      toggle('no-label-text', { labelText: undefined }),
      toggle('aria-labelledby', {
        labelText: undefined,
        hideLabel: true,
        'aria-labelledby': 'external-label',
      }),
    ],
  },
  {
    name: 'TextInput',
    variants: [
      textInput('default', {}),
      textInput('with-value', { value: 'Hello' }),
      textInput('disabled', { disabled: true }),
      textInput('invalid', { invalid: true, invalidText: 'Invalid value' }),
      textInput('warn', { warn: true, warnText: 'Warning message' }),
      textInput('read-only', { readOnly: true }),
      textInput('light', { light: true }),
      textInput('size-sm', { size: 'sm' }),
      textInput('size-lg', { size: 'lg' }),
      textInput('size-xs', { size: 'xs' }),
      textInput('inline', { inline: true }),
      textInput('inline-size-sm', { inline: true, size: 'sm' }),
      textInput('inline-helper-text', {
        inline: true,
        helperText: 'Helper text',
      }),
      textInput('inline-invalid', {
        inline: true,
        invalid: true,
        invalidText: 'Invalid value',
      }),
      textInput('helper-text', { helperText: 'Helper text' }),
      // Far enough from the limit that nothing is announced.
      textInput('counter', { enableCounter: true, maxCount: 100 }),
    ],
  },
  {
    name: 'Breadcrumb',
    variants: [
      breadcrumb('default', {}),
      breadcrumb('no-trailing-slash', { noTrailingSlash: true }),
      breadcrumb('size-sm', { size: 'sm' }),
      breadcrumb('aria-label', { 'aria-label': 'Breadcrumb container' }),
      breadcrumb(
        'aria-current-page',
        {},
        { href: '#b', 'aria-current': 'page' },
      ),
      breadcrumb('custom-link', {}, { link: '#b' }),
      breadcrumb('overflow-menu', {}, { overflowMenu: true }),
    ],
  },
  {
    name: 'Pagination',
    variants: [
      pagination('default', { pageSizes: [10, 20, 30] }),
      pagination('no-page-sizes', {}),
      pagination('page-2', { pageSizes: [10, 20, 30], page: 2 }),
      pagination('last-page', { pageSizes: [10, 20, 30], page: 11 }),
      pagination('page-size-20', { pageSizes: [10, 20, 30], pageSize: 20 }),
      pagination('custom-page-sizes', {
        pageSizes: [
          { text: 'Ten', value: 10 },
          { text: 'Twenty', value: 20 },
        ],
      }),
      pagination('pages-unknown', {
        pageSizes: [10, 20, 30],
        pagesUnknown: true,
        totalItems: undefined,
        page: 2,
      }),
      pagination('is-last-page', {
        pageSizes: [10, 20, 30],
        pagesUnknown: true,
        isLastPage: true,
        totalItems: undefined,
      }),
      pagination('no-items', { totalItems: 0 }),
      pagination('disabled', { pageSizes: [10, 20, 30], disabled: true }),
      pagination('page-input-disabled', {
        pageSizes: [10, 20, 30],
        pageInputDisabled: true,
      }),
      pagination('page-size-input-disabled', {
        pageSizes: [10, 20, 30],
        pageSizeInputDisabled: true,
      }),
      pagination('size-sm', { pageSizes: [10, 20, 30], size: 'sm' }),
      pagination('size-lg', { pageSizes: [10, 20, 30], size: 'lg' }),
      pagination('custom-texts', {
        pageSizes: [10, 20, 30],
        backwardText: 'Back',
        forwardText: 'Forward',
        itemsPerPageText: 'Rows:',
      }),
    ],
  },
  {
    name: 'Select',
    variants: [
      select('default', {}),
      select('default-value', { defaultValue: 'option-2' }),
      select('disabled', { disabled: true }),
      select('invalid', { invalid: true, invalidText: 'Invalid selection' }),
      select('warn', { warn: true, warnText: 'Warning message' }),
      select('read-only', { readOnly: true }),
      select('size-sm', { size: 'sm' }),
      select('size-lg', { size: 'lg' }),
      select('helper-text', { helperText: 'Helper text' }),
      select('hide-label', { hideLabel: true }),
      select('no-label', { noLabel: true }),
      select('inline', { inline: true, helperText: 'Helper text' }),
      select('inline-invalid', {
        inline: true,
        invalid: true,
        invalidText: 'Invalid selection',
      }),
    ],
  },
  {
    name: 'OverflowMenu',
    variants: [
      overflowMenu('default', {}),
      overflowMenu('trigger', {}, { root: 'trigger' }),
      overflowMenu('trigger-size-sm', { size: 'sm' }, { root: 'trigger' }),
      overflowMenu('trigger-size-lg', { size: 'lg' }, { root: 'trigger' }),
      overflowMenu(
        'trigger-icon-description',
        { iconDescription: 'Settings' },
        { root: 'trigger' },
      ),
      overflowMenu(
        'trigger-icon-class',
        { iconClass: 'custom-icon' },
        { root: 'trigger' },
      ),
      overflowMenu('trigger-disabled', { disabled: true }, { root: 'trigger' }),
      overflowMenu('trigger-open', { open: true }, { root: 'trigger' }),
      overflowMenu('open', { open: true }, { root: 'menu' }),
      overflowMenu(
        'open-flipped',
        { open: true, flipped: true },
        { root: 'menu' },
      ),
      overflowMenu(
        'open-top',
        { open: true, direction: 'top' },
        { root: 'menu' },
      ),
      overflowMenu(
        'open-size-sm',
        { open: true, size: 'sm' },
        { root: 'menu' },
      ),
      overflowMenu(
        'open-menu-options-class',
        { open: true, menuOptionsClass: 'custom-menu' },
        { root: 'menu' },
      ),
    ],
  },
  {
    name: 'Menu',
    variants: [
      menu('default', {}),
      menu('size-xs', { size: 'xs' }),
      menu('size-lg', { size: 'lg' }),
      menu('border', { border: true }),
      menu('background-token', { backgroundToken: 'background' }),
      menu('icons', { items: 'icons' }),
      menu('group', { items: 'group' }),
      menu('selectable', { items: 'selectable' }),
      menu('radio-group', { items: 'radio-group' }),
      menu('submenu', { items: 'submenu' }),
    ],
  },
  {
    name: 'Modal',
    variants: [
      modal('default', {
        primaryButtonText: 'Add',
        secondaryButtonText: 'Cancel',
      }),
      modal('label', {
        modalLabel: 'Account resources',
        primaryButtonText: 'Add',
      }),
      modal('passive', { passiveModal: true }),
      modal('danger', {
        danger: true,
        primaryButtonText: 'Delete',
        secondaryButtonText: 'Cancel',
      }),
      modal('size-sm', { size: 'sm', primaryButtonText: 'Add' }),
      modal('full-width', { isFullWidth: true, primaryButtonText: 'Add' }),
      modal('scrolling', {
        hasScrollingContent: true,
        primaryButtonText: 'Add',
      }),
    ],
  },
  {
    name: 'ComposedModal',
    variants: [
      composedModal('default'),
      composedModal('title-only', { header: { label: undefined } }),
      composedModal('passive', { footer: null }),
      composedModal('danger', {
        danger: true,
        footer: { primaryButtonText: 'Delete' },
      }),
      composedModal('three-buttons', {
        footer: {
          secondaryButtons: [
            { buttonText: 'Keep both' },
            { buttonText: 'Cancel' },
          ],
        },
      }),
      composedModal('size-sm', { size: 'sm' }),
      composedModal('full-width', { isFullWidth: true }),
      composedModal('form', { body: { hasForm: true } }),
      composedModal('scrolling', { body: { hasScrollingContent: true } }),
    ],
  },
  {
    name: 'Tearsheet',
    variants: [
      tearsheet('default'),
      tearsheet('narrow', { variant: 'narrow' }),
      tearsheet('class-name', {
        className: 'custom-class',
        containerClassName: 'custom-container',
      }),
      tearsheet('aria-label', { ariaLabel: 'Customer data' }),
      tearsheet('hide-close-button', { header: { hideCloseButton: true } }),
      tearsheet('close-icon-description', {
        header: { closeIconDescription: 'Dismiss' },
      }),
      tearsheet('no-description', {
        headerContent: { description: undefined },
      }),
      tearsheet('no-label', { headerContent: { label: undefined } }),
      tearsheet('title-end', {
        headerContent: { titleEnd: 'End', titleStart: 'Start' },
      }),
      tearsheet('header-actions', { headerActions: 2 }),
      tearsheet('navigation-bar', { navigationBar: true }),
      tearsheet('ai-label', { decorator: true }),
      tearsheet('influencer', { influencer: {} }),
      tearsheet('flush', {
        influencer: { isFlush: true },
        summary: { isFlush: true, main: { isFlush: true } },
      }),
      tearsheet('custom-footer', { customFooter: true }),
      tearsheet('footer-button-size', { footer: { buttonSize: 'lg' } }),
      tearsheet('passive', { footer: null }),
      tearsheet('keep-mounted', { keepMounted: true }),
      withFlags(
        { enableV12Release: true },
        tearsheet('v12-release', { decorator: true }),
      ),
    ],
  },
  {
    name: 'Dialog',
    variants: [
      dialog('closed', { open: false }),
      dialog('non-modal', {}),
      dialog('modal', { modal: true }),
      dialog('alertdialog', { role: 'alertdialog' }),
      dialog('aria-label', { 'aria-label': 'Settings' }),
      dialog('aria-labelledby', { 'aria-labelledby': 'external-heading' }),
      dialog('aria-describedby', { 'aria-describedby': 'external-text' }),
      dialog('class-name', { className: 'custom-class' }),
      dialog('title-only', { header: { subtitle: null } }),
      dialog('custom-ids', {
        header: { subtitleId: 'custom-subtitle', titleId: 'custom-title' },
      }),
      dialog('no-header', { header: null }),
      dialog('scrolling', { body: { hasScrollingContent: true } }),
      dialog('scrolling-with-aria-label', {
        'aria-label': 'Settings',
        body: { hasScrollingContent: true, className: 'custom-body' },
      }),
      dialog('passive', { footer: null }),
      dialog('footer-text', {
        footer: { primaryButtonText: 'Add', secondaryButtonText: 'Back' },
      }),
      dialog('footer-no-secondary', { footer: { secondaryButtonText: '' } }),
      dialog('footer-secondary-buttons', {
        footer: {
          secondaryButtons: [
            { buttonText: 'Keep both' },
            { buttonText: 'Cancel' },
          ],
        },
      }),
      dialog('footer-primary-disabled', {
        footer: { primaryButtonDisabled: true },
      }),
      dialog('footer-danger', {
        footer: { danger: true, primaryButtonText: 'Delete' },
      }),
      dialog('footer-danger-description', {
        footer: {
          danger: true,
          primaryButtonText: 'Delete',
          dangerDescription: 'Deletes the domain',
        },
      }),
      dialog('footer-loading-active', {
        footer: {
          loadingStatus: 'active',
          loadingDescription: 'Saving',
          loadingIconDescription: 'Saving icon',
        },
      }),
      dialog('footer-loading-finished', {
        footer: { loadingStatus: 'finished', loadingDescription: 'Saved' },
      }),
      dialog('footer-loading-error', {
        footer: { loadingStatus: 'error', loadingDescription: 'Failed' },
      }),
      dialog('footer-custom', { footer: { custom: true } }),
    ],
  },
  {
    name: 'TextArea',
    variants: [
      textArea('default', {}),
      textArea('with-value', { value: 'Hello' }),
      textArea('disabled', { disabled: true }),
      textArea('invalid', { invalid: true, invalidText: 'Invalid value' }),
      textArea('warn', { warn: true, warnText: 'Warning message' }),
      textArea('read-only', { readOnly: true }),
      textArea('light', { light: true }),
      textArea('helper-text', { helperText: 'Helper text' }),
      // Far enough from the limit that nothing is announced.
      textArea('counter', {
        enableCounter: true,
        maxCount: 100,
        helperText: 'Helper text',
      }),
      textArea('counter-words', {
        enableCounter: true,
        maxCount: 100,
        counterMode: 'word',
      }),
    ],
  },
  {
    name: 'PasswordInput',
    variants: [
      passwordInput('default', {}),
      passwordInput('disabled', { disabled: true }),
      passwordInput('invalid', { invalid: true, invalidText: 'Invalid value' }),
      passwordInput('warn', { warn: true, warnText: 'Warning message' }),
      passwordInput('read-only', { readOnly: true }),
      passwordInput('size-sm', { size: 'sm' }),
      passwordInput('inline', { inline: true }),
      passwordInput('inline-helper-text', {
        inline: true,
        helperText: 'Helper text',
      }),
      passwordInput('inline-invalid', {
        inline: true,
        invalid: true,
        invalidText: 'Invalid value',
      }),
    ],
  },
  {
    name: 'NumberInput',
    variants: [
      numberInput('default', {}),
      withFlags({ enableV12Release: true }, numberInput('v12-release', {})),
      numberInput('disabled', { disabled: true }),
      numberInput('invalid', { invalid: true, invalidText: 'Invalid value' }),
      numberInput('warn', { warn: true, warnText: 'Warning message' }),
      numberInput('read-only', { readOnly: true }),
      numberInput('light', { light: true }),
      numberInput('hide-steppers', { hideSteppers: true }),
      numberInput('size-sm', { size: 'sm' }),
      numberInput('text', {
        type: 'text',
        locale: 'de-DE',
        defaultValue: 1234.5,
      }),
      numberInput('text-empty', { type: 'text' }),
      numberInput('text-invalid', {
        type: 'text',
        defaultValue: 5,
        min: 10,
        invalidText: 'Number is not valid',
      }),
    ],
  },
  {
    name: 'FluidTextInput',
    variants: [
      fluidTextInput('default', {}),
      fluidTextInput('disabled', { disabled: true }),
      fluidTextInput('invalid', {
        invalid: true,
        invalidText: 'Invalid value',
      }),
      fluidTextInput('warn', { warn: true, warnText: 'Warning message' }),
      fluidTextInput('read-only', { readOnly: true }),
      fluidTextInput('password', {
        isPassword: true,
        labelText: 'Fluid password label',
      }),
      fluidTextInput('password-invalid', {
        isPassword: true,
        labelText: 'Fluid password label',
        invalid: true,
        invalidText: 'Invalid value',
      }),
    ],
  },
  {
    name: 'Search',
    variants: [
      search('default', {}),
      search('with-value', { value: 'Search term' }),
      search('disabled', { disabled: true }),
      search('light', { light: true }),
      search('size-sm', { size: 'sm' }),
      search('size-lg', { size: 'lg' }),
    ],
  },
  {
    name: 'FluidSearch',
    variants: [
      fluidSearch('default', {}),
      fluidSearch('with-value', { value: 'Search term' }),
      fluidSearch('disabled', { disabled: true }),
    ],
  },
  {
    name: 'FluidSearchSkeleton',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.FluidSearchSkeleton, {}),
      },
    ],
  },
  {
    name: 'FluidSelect',
    variants: [
      fluidSelect('default', {}),
      fluidSelect('disabled', { disabled: true }),
      fluidSelect('invalid', {
        invalid: true,
        invalidText: 'Invalid selection',
      }),
      fluidSelect('warn', { warn: true, warnText: 'Warning message' }),
      fluidSelect('read-only', { readOnly: true }),
    ],
  },
  {
    name: 'FluidSelectSkeleton',
    variants: [skeleton('FluidSelectSkeleton')],
  },
  {
    name: 'FluidTextArea',
    variants: [
      fluidTextArea('default', {}),
      fluidTextArea('disabled', { disabled: true }),
      fluidTextArea('invalid', { invalid: true, invalidText: 'Invalid value' }),
      fluidTextArea('warn', { warn: true, warnText: 'Warning message' }),
      fluidTextArea('read-only', { readOnly: true }),
      fluidTextArea('helper-text', { helperText: 'Helper text' }),
      fluidTextArea('hide-label', { hideLabel: true }),
    ],
  },
  {
    name: 'FluidTextAreaSkeleton',
    variants: [skeleton('FluidTextAreaSkeleton')],
  },
  {
    name: 'FluidNumberInput',
    variants: [
      fluidNumberInput('default', {}),
      fluidNumberInput('disabled', { disabled: true }),
      fluidNumberInput('invalid', {
        invalid: true,
        invalidText: 'Invalid value',
      }),
      fluidNumberInput('warn', { warn: true, warnText: 'Warning message' }),
      fluidNumberInput('read-only', { readOnly: true }),
      fluidNumberInput('text', {
        type: 'text',
        locale: 'de-DE',
        defaultValue: 1234.5,
      }),
    ],
  },
  {
    name: 'FluidNumberInputSkeleton',
    variants: [skeleton('FluidNumberInputSkeleton')],
  },
  {
    name: 'FluidPasswordInput',
    variants: [
      fluidPasswordInput('default', {}),
      fluidPasswordInput('invalid', {
        invalid: true,
        invalidText: 'Invalid value',
      }),
      fluidPasswordInput('warn', { warn: true, warnText: 'Warning message' }),
    ],
  },
  {
    name: 'TimePicker',
    variants: [
      timePicker('default', {}),
      timePicker('size-sm', { size: 'sm' }),
      timePicker('size-lg', { size: 'lg' }),
      timePicker('value', { defaultValue: '10:30' }),
      timePicker('hide-label', { hideLabel: true }),
      timePicker('disabled', { disabled: true }),
      timePicker('read-only', { readOnly: true }),
      timePicker('invalid', { invalid: true, invalidText: 'Invalid time' }),
      timePicker('warn', { warning: true, warningText: 'Warning message' }),
      timePicker('light', { light: true }),
      timePicker('class-names', {
        className: 'custom-class',
        inputClassName: 'custom-input',
        pickerClassName: 'custom-picker',
      }),
    ],
  },
  {
    name: 'FluidTimePicker',
    variants: [
      fluidTimePicker('default', {}),
      fluidTimePicker('one-select', { selects: 1 }),
      fluidTimePicker('disabled', { disabled: true }),
      fluidTimePicker('invalid', {
        invalid: true,
        invalidText: 'Invalid time',
      }),
      fluidTimePicker('warn', { warn: true, warnText: 'Warning message' }),
      fluidTimePicker('read-only', { readOnly: true }),
    ],
  },
  {
    name: 'FluidTimePickerSkeleton',
    variants: [
      skeleton('FluidTimePickerSkeleton'),
      skeleton('FluidTimePickerSkeleton', 'only-two', { isOnlyTwo: true }),
    ],
  },
  {
    name: 'FluidForm',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(
            Carbon.FluidForm,
            {},
            React.createElement(Carbon.FluidTextInput, {
              id: 'fluid-form-text-input',
              labelText: 'Name',
            }),
          ),
      },
    ],
  },
  {
    name: 'Dropdown',
    variants: [
      ...listBoxVariants(dropdown, 'initialSelectedItem'),
      ...inlineListBoxVariants(dropdown),
    ],
  },
  {
    name: 'ComboBox',
    variants: [
      ...listBoxVariants(comboBox, 'initialSelectedItem'),
      comboBox('typeahead', { typeahead: true }),
      comboBox('class-name', { className: 'custom-class' }),
    ],
  },
  {
    name: 'MultiSelect',
    variants: multiSelectVariants(multiSelect),
  },
  {
    name: 'FilterableMultiSelect',
    variants: multiSelectVariants(filterableMultiSelect),
  },
  {
    name: 'FluidDropdown',
    variants: [
      ...fluidListBoxVariants(fluidDropdown, 'initialSelectedItem'),
      {
        name: 'selected-item',
        props: { initialSelectedItem: 'Option 2' },
        createElement: (React, Carbon) =>
          React.createElement(Carbon.FluidDropdown, {
            id: 'fluid-dropdown-1',
            titleText: 'Label',
            label: 'Choose an option',
            items: listBoxItems,
            initialSelectedItem: 'Option 2',
            renderSelectedItem: (item) => React.createElement('em', null, item),
          }),
      },
    ],
  },
  {
    name: 'FluidDropdownSkeleton',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.FluidDropdownSkeleton, {}),
      },
    ],
  },
  {
    name: 'FluidComboBox',
    variants: fluidListBoxVariants(fluidComboBox, 'initialSelectedItem'),
  },
  {
    name: 'FluidComboBoxSkeleton',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.FluidComboBoxSkeleton, {}),
      },
    ],
  },
  {
    name: 'FluidMultiSelect',
    variants: [
      ...fluidListBoxVariants(fluidMultiSelect, 'initialSelectedItems'),
      fluidMultiSelect('filterable', { isFilterable: true }),
      fluidMultiSelect('filterable-invalid', {
        isFilterable: true,
        invalid: true,
        invalidText: 'Invalid value',
      }),
      fluidMultiSelect('filterable-input-props', {
        isFilterable: true,
        inputProps: { maxLength: 10, 'data-test': 'filter' },
      }),
      fluidMultiSelect('filterable-selected', {
        isFilterable: true,
        initialSelectedItems: ['Option 2'],
      }),
      withFlags(
        { enableV12DynamicFloatingStyles: true },
        fluidMultiSelect('filterable-floating-styles', { isFilterable: true }),
      ),
      withFlags(
        { enableV12Autoalign: true },
        fluidMultiSelect('filterable-v12-autoalign', { isFilterable: true }),
      ),
    ],
  },
  {
    name: 'FluidMultiSelectSkeleton',
    variants: [
      {
        name: 'default',
        props: {},
        createElement: (React, Carbon) =>
          React.createElement(Carbon.FluidMultiSelectSkeleton, {}),
      },
    ],
  },
  {
    name: 'DatePicker',
    variants: [
      datePicker('simple', 'simple'),
      datePicker('single', 'single'),
      datePicker('range', 'range'),
      datePicker('simple-short', 'simple', { short: true }),
      datePicker('single-light', 'single', { light: true }),
      datePicker('single-size-sm', 'single', { size: 'sm' }),
      datePicker('single-size-lg', 'single', { size: 'lg' }),
      datePicker('single-value', 'single', { value: '01/15/2024' }),
      datePicker('single-helper-text', 'single', { helperText: 'Helper text' }),
      datePicker('single-hide-label', 'single', { hideLabel: true }),
      datePicker('single-invalid', 'single', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      datePicker('single-warn', 'single', {
        warn: true,
        warnText: 'Warning message',
      }),
      datePicker('single-disabled', 'single', { disabled: true }),
      datePicker('single-read-only', 'single', { readOnly: true }),
      datePicker('single-decorator', 'single', { decorator: true }),
      datePicker('range-invalid', 'range', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      datePicker('range-disabled', 'range', { disabled: true }),
      datePickerCalendar('single-calendar', 'single', { value: '01/15/2024' }),
      datePickerCalendar('range-calendar', 'range', {
        value: ['01/15/2024', '01/18/2024'],
      }),
    ],
  },
  {
    name: 'DatePickerInput',
    variants: [
      datePickerInput('default', {}),
      datePickerInput('simple', { datePickerType: 'simple' }),
      datePickerInput('size-sm', { size: 'sm' }),
      datePickerInput('size-lg', { size: 'lg' }),
      datePickerInput('helper-text', { helperText: 'Helper text' }),
      datePickerInput('hide-label', { hideLabel: true }),
      datePickerInput('invalid', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      datePickerInput('warn', { warn: true, warnText: 'Warning message' }),
      datePickerInput('disabled', { disabled: true }),
      datePickerInput('decorator', { decorator: true }),
    ],
  },
  {
    name: 'FluidDatePicker',
    variants: [
      fluidDatePicker('simple', 'simple', {}),
      fluidDatePicker('single', 'single', {}),
      fluidDatePicker('range', 'range', {}),
      fluidDatePicker('simple-invalid', 'simple', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      fluidDatePicker('single-invalid', 'single', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      fluidDatePicker('single-warn', 'single', {
        warn: true,
        warnText: 'Warning message',
      }),
      fluidDatePicker('single-disabled', 'single', { disabled: true }),
      fluidDatePicker('single-read-only', 'single', { readOnly: true }),
      fluidDatePicker('single-read-only-invalid', 'single', {
        readOnly: true,
        invalid: true,
        invalidText: 'Invalid date',
      }),
      fluidDatePicker('single-disabled-invalid', 'single', {
        disabled: true,
        invalid: true,
        invalidText: 'Invalid date',
      }),
      fluidDatePicker('range-invalid', 'range', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      fluidDatePicker('range-warn', 'range', {
        warn: true,
        warnText: 'Warning message',
      }),
    ],
  },
  {
    name: 'FluidDatePickerInput',
    variants: [
      fluidDatePickerInput('default', {}),
      fluidDatePickerInput('invalid', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      fluidDatePickerInput('warn', { warn: true, warnText: 'Warning message' }),
      fluidDatePickerInput('disabled', { disabled: true }),
    ],
  },
  {
    name: 'FluidDatePickerSkeleton',
    variants: [
      fluidDatePickerSkeleton('default', {}),
      fluidDatePickerSkeleton('simple', { datePickerType: 'simple' }),
      fluidDatePickerSkeleton('range', { datePickerType: 'range' }),
    ],
  },
  {
    name: 'PreviewDatePicker',
    variants: [
      previewDatePicker('simple', 'simple'),
      previewDatePicker('single', 'single'),
      previewDatePicker('range', 'range'),
      previewDatePicker('single-light', 'single', { light: true }),
      previewDatePicker('single-short', 'single', { short: true }),
      previewDatePicker('single-class-name', 'single', {
        className: 'custom-class',
      }),
      previewDatePicker('single-input-class-name', 'single', {
        inputClassName: 'custom-class',
      }),
      previewDatePicker('single-hide-icon', 'single', { hideIcon: true }),
      previewDatePicker('single-icon-description', 'single', {
        iconDescription: 'Pick a date',
      }),
      previewDatePicker('single-size-sm', 'single', { size: 'sm' }),
      previewDatePicker('single-size-lg', 'single', { size: 'lg' }),
      previewDatePicker('single-invalid', 'single', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      previewDatePicker('single-warn', 'single', {
        warn: true,
        warnText: 'Warning message',
      }),
      previewDatePicker('single-helper-text', 'single', {
        helperText: 'Helper text',
      }),
      previewDatePicker('single-hide-label', 'single', { hideLabel: true }),
      previewDatePicker('single-required', 'single', { required: true }),
      previewDatePicker('single-disabled', 'single', { disabled: true }),
      previewDatePicker('single-read-only', 'single', { readOnly: true }),
      previewDatePicker('single-decorator', 'single', { decorator: true }),
      previewDatePicker('range-invalid', 'range', {
        invalid: true,
        invalidText: 'Invalid date',
      }),
      previewDatePicker('range-disabled', 'range', { disabled: true }),
      previewDatePicker('range-read-only', 'range', { readOnly: true }),
    ],
  },
  {
    name: 'PreviewDatePickerSkeleton',
    variants: [
      previewDatePickerSkeleton('default', {}),
      previewDatePickerSkeleton('range', { range: true }),
      previewDatePickerSkeleton('class-name', { className: 'custom-class' }),
    ],
  },
  {
    name: 'FileUploaderButton',
    variants: [
      fileUploaderButton('default', {}),
      fileUploaderButton('disabled', { disabled: true }),
      fileUploaderButton('button-kind-secondary', { buttonKind: 'secondary' }),
      fileUploaderButton('size-sm', { size: 'sm' }),
      fileUploaderButton('multiple', { multiple: true }),
    ],
  },
  {
    name: 'FileUploaderDropContainer',
    variants: [
      fileUploaderDropContainer('default', {}),
      fileUploaderDropContainer('disabled', { disabled: true }),
      fileUploaderDropContainer('multiple', { multiple: true }),
    ],
  },
  {
    name: 'FileUploader',
    variants: [
      fileUploader('default', {}),
      fileUploader('with-labels', {
        labelTitle: 'Upload files',
        labelDescription: 'Max file size 500kb',
      }),
      fileUploader('disabled', { disabled: true }),
      fileUploader('button-kind-secondary', { buttonKind: 'secondary' }),
    ],
  },
  {
    name: 'FileUploaderItem',
    variants: [
      fileUploaderItem('uploading', {}),
      fileUploaderItem('edit', { status: 'edit' }),
      fileUploaderItem('complete', { status: 'complete' }),
      fileUploaderItem('icon-description', {
        status: 'edit',
        iconDescription: 'Remove file',
      }),
      fileUploaderItem('size-sm', { status: 'edit', size: 'sm' }),
      fileUploaderItem('size-md', { status: 'edit', size: 'md' }),
      fileUploaderItem('size-lg', { status: 'edit', size: 'lg' }),
      fileUploaderItem('disabled', { status: 'edit', disabled: true }),
      fileUploaderItem('invalid', { status: 'edit', invalid: true }),
      fileUploaderItem('invalid-text', {
        status: 'edit',
        invalid: true,
        errorSubject: 'File is too large',
      }),
      fileUploaderItem('invalid-texts', {
        status: 'edit',
        invalid: true,
        errorSubject: 'File is too large',
        errorBody: 'It must be 500 kB or less.',
      }),
    ],
  },
  {
    name: 'Form',
    variants: [
      form('default', {}),
      form('custom-class', { className: 'custom-class' }),
      form('aria-label', { 'aria-label': 'new project setup' }),
    ],
  },
  {
    name: 'FormGroup',
    variants: [
      formGroup('default', {}),
      formGroup('disabled', { disabled: true }),
      formGroup('invalid', { invalid: true }),
      formGroup('message', { message: true, messageText: 'Helper message' }),
      formGroup('legend-id', { legendId: 'form-group-legend-1' }),
    ],
  },
  {
    name: 'FormItem',
    variants: [formItem('default', {})],
  },
  {
    name: 'FormLabel',
    variants: [
      formLabel('default', {}),
      formLabel('with-id', { id: 'form-label-input-1' }),
    ],
  },
  {
    name: 'MenuButton',
    variants: [
      menuButton('default', {}),
      menuButton('kind-tertiary', { kind: 'tertiary' }),
      menuButton('kind-ghost', { kind: 'ghost' }),
      menuButton('size-sm', { size: 'sm' }),
      menuButton('size-md', { size: 'md' }),
      menuButton('disabled', { disabled: true }),
    ],
  },
  {
    name: 'ComboButton',
    variants: [
      comboButton('default', {}),
      comboButton('size-sm', { size: 'sm' }),
      comboButton('size-md', { size: 'md' }),
      comboButton('disabled', { disabled: true }),
      comboButton('tooltip-alignment', { tooltipAlignment: 'bottom' }),
      comboButton('translate-with-id', {
        translateWithId: () => 'More actions',
      }),
    ],
  },
  {
    name: 'ButtonSet',
    variants: [
      buttonSet('default', {}),
      buttonSet('stacked', { stacked: true }),
      buttonSet('fluid', { fluid: true }),
    ],
  },
  {
    name: 'Stack',
    variants: [
      stack('default', {}),
      stack('horizontal', { orientation: 'horizontal' }),
      stack('gap-number', { gap: 4 }),
      stack('gap-string', { gap: '2rem' }),
    ],
  },
  {
    // No `as` variant here, or on Theme, Stack, Text, Layout,
    // LayoutConstraint or LayoutDirection below, yet.
    name: 'Layer',
    variants: [
      layer('default', {}),
      layer('level-0', { level: 0 }),
      layer('level-2', { level: 2 }),
      layer('with-background', { withBackground: true }),
      // Each Layer inside another is one level up, to the third.
      layer('nested', {}, (React, Carbon) =>
        React.createElement(
          Carbon.Layer,
          null,
          React.createElement(Carbon.Layer, null, 'Layer content'),
        ),
      ),
    ],
  },
  {
    name: 'Theme',
    variants: [
      // Without a theme it keeps the one around it: only `cds--layer-one`.
      theme('default', {}),
      theme('white', { theme: 'white' }),
      theme('g10', { theme: 'g10' }),
      theme('g90', { theme: 'g90' }),
      theme('g100', { theme: 'g100' }),
    ],
  },
  {
    name: 'Text',
    variants: [
      text('default', {}),
      text('dir-ltr', { dir: 'ltr' }),
      text('dir-rtl', { dir: 'rtl' }),
    ],
  },
  {
    name: 'Layout',
    variants: [
      layout('default', {}),
      layout('size-md', { size: 'md' }),
      layout('density-condensed', { density: 'condensed' }),
      layout('size-and-density', { size: 'lg', density: 'normal' }),
    ],
  },
  {
    name: 'LayoutConstraint',
    variants: [
      layoutConstraint('default', {}),
      layoutConstraint('size-constraint', {
        size: { default: 'md', min: 'sm', max: 'lg' },
      }),
      layoutConstraint('density-constraint', {
        density: { default: 'normal', min: 'condensed' },
      }),
    ],
  },
  {
    name: 'LayoutDirection',
    variants: [
      layoutDirection('ltr', { dir: 'ltr' }),
      layoutDirection('rtl', { dir: 'rtl' }),
    ],
  },
  {
    name: 'ProgressBar',
    variants: [
      // No `size` passed - Ember's `size` default matches upstream's own
      // `size = 'big'`, so both sides render `cds--progress-bar--big` with
      // nothing explicit needed here.
      progressBar('default', { value: 50 }),
      withFlags(
        { enableV12Release: true },
        progressBar('v12-release', { value: 50 }),
      ),
      progressBar('size-small', { size: 'small', value: 50 }),
      progressBar('type-inline', { type: 'inline', value: 30 }),
      progressBar('type-indented', { type: 'indented', value: 30 }),
      progressBar('finished', { status: 'finished' }),
      progressBar('error', { status: 'error' }),
      progressBar('indeterminate', {}),
      progressBar('helper-text', {
        value: 40,
        helperText: 'Estimated time left: 2 minutes',
      }),
    ],
  },
  {
    name: 'ProgressIndicator',
    variants: [
      progressIndicator('default', { currentIndex: 1 }),
      progressIndicator('vertical', { currentIndex: 1, vertical: true }),
      progressIndicator('space-equally', {
        currentIndex: 0,
        spaceEqually: true,
      }),
      progressIndicator(
        'secondary-label',
        { currentIndex: 0 },
        { 0: { secondaryLabel: 'Optional' } },
      ),
      progressIndicator(
        'description',
        { currentIndex: 0 },
        { 0: { description: 'Step description' } },
      ),
      progressIndicator(
        'invalid-step',
        { currentIndex: 0 },
        { 0: { invalid: true } },
      ),
      progressIndicator(
        'disabled-step',
        { currentIndex: 2 },
        { 2: { disabled: true } },
      ),
    ],
  },
  {
    name: 'IconIndicator',
    variants: [
      iconIndicator('failed', { kind: 'failed', label: 'Failed' }),
      iconIndicator('caution-major', {
        kind: 'caution-major',
        label: 'Caution major',
      }),
      iconIndicator('caution-minor', {
        kind: 'caution-minor',
        label: 'Caution minor',
      }),
      iconIndicator('undefined', { kind: 'undefined', label: 'Undefined' }),
      iconIndicator('succeeded', { kind: 'succeeded', label: 'Succeeded' }),
      iconIndicator('normal', { kind: 'normal', label: 'Normal' }),
      iconIndicator('in-progress', {
        kind: 'in-progress',
        label: 'In progress',
      }),
      iconIndicator('incomplete', { kind: 'incomplete', label: 'Incomplete' }),
      iconIndicator('not-started', {
        kind: 'not-started',
        label: 'Not started',
      }),
      iconIndicator('pending', { kind: 'pending', label: 'Pending' }),
      iconIndicator('unknown', { kind: 'unknown', label: 'Unknown' }),
      iconIndicator('informative', {
        kind: 'informative',
        label: 'Informative',
      }),
      iconIndicator('size-20', {
        kind: 'succeeded',
        label: 'Succeeded',
        size: 20,
      }),
      iconIndicator('compact', {
        kind: 'succeeded',
        label: 'Succeeded',
        compact: true,
      }),
    ],
  },
  {
    name: 'ShapeIndicator',
    variants: [
      shapeIndicator('failed', { kind: 'failed', label: 'Failed' }),
      shapeIndicator('critical', { kind: 'critical', label: 'Critical' }),
      shapeIndicator('high', { kind: 'high', label: 'High' }),
      shapeIndicator('medium', { kind: 'medium', label: 'Medium' }),
      shapeIndicator('low', { kind: 'low', label: 'Low' }),
      shapeIndicator('cautious', { kind: 'cautious', label: 'Cautious' }),
      shapeIndicator('undefined', { kind: 'undefined', label: 'Undefined' }),
      shapeIndicator('stable', { kind: 'stable', label: 'Stable' }),
      shapeIndicator('informative', {
        kind: 'informative',
        label: 'Informative',
      }),
      shapeIndicator('incomplete', { kind: 'incomplete', label: 'Incomplete' }),
      shapeIndicator('draft', { kind: 'draft', label: 'Draft' }),
      shapeIndicator('text-size-14', {
        kind: 'stable',
        label: 'Stable',
        textSize: 14,
      }),
      shapeIndicator('compact', {
        kind: 'stable',
        label: 'Stable',
        compact: true,
      }),
    ],
  },
  {
    name: 'Slider',
    variants: [
      slider('default', {}),
      slider('disabled', { disabled: true }),
      slider('read-only', { readOnly: true }),
      slider('invalid', { invalid: true, invalidText: 'Invalid value' }),
      slider('warn', { warn: true, warnText: 'Warning message' }),
      slider('hide-label', { hideLabel: true }),
      // `unstable_valueUpper`/`unstable_ariaLabelInputUpper`/`unstable_nameUpper`
      // are upstream's real (still-unstable-prefixed) two-handle prop names -
      // a bare `valueUpper` would land in `...other` and never actually
      // enable two-handle mode on the React side (see this file's top
      // comment, item 5, for the full explanation).
      slider('two-handles', { unstable_valueUpper: 75 }),
      slider('two-handles-labelled', {
        unstable_valueUpper: 75,
        ariaLabelInput: 'Lower bound',
        unstable_ariaLabelInputUpper: 'Upper bound',
      }),
      slider('input-type-text', { inputType: 'text' }),
      slider('hide-text-input', { hideTextInput: true }),
      slider('two-handles-hide-text-input', {
        hideTextInput: true,
        unstable_valueUpper: 75,
        ariaLabelInput: 'Lower bound',
        unstable_ariaLabelInputUpper: 'Upper bound',
      }),
    ],
  },
  {
    name: 'Accordion',
    variants: [
      accordion('default', {}),
      accordion('align-start', { align: 'start' }),
      accordion('disabled', { disabled: true }),
      accordion('open-item', {}, { 0: { open: true } }),
      accordion('disabled-item', {}, { 1: { disabled: true } }),
      accordion('is-flush', { isFlush: true }),
      accordion('is-flush-align-start', { isFlush: true, align: 'start' }),
      accordion('ordered', { ordered: true }),
      accordion('size-sm', { size: 'sm' }),
      accordion(
        'open-disabled-item',
        {},
        { 0: { open: true, disabled: true } },
      ),
      accordion('item-aria-label', {}, { 0: { 'aria-label': 'First' } }),
    ],
  },
  {
    name: 'StructuredList',
    variants: [
      structuredList('default', {}),
      structuredList('condensed', { isCondensed: true }),
      structuredList('flush', { isFlush: true }),
      structuredList('selection', { selection: true }),
      structuredList('selection-initial-row', {
        selection: true,
        selectedInitialRow: 'row-2',
      }),
    ],
  },
  {
    name: 'DataTable',
    variants: [
      dataTable('default'),
      dataTable('sortable', { isSortable: true }),
      dataTable('size-sm-zebra', { size: 'sm', useZebraStyles: true }),
      dataTable('selection', { parts: { select: 'multi' } }),
      dataTable('selection-preselected', {
        parts: { select: 'multi' },
        rows: [
          { id: 'a', name: 'Ada', role: 'Engineer', isSelected: true },
          { id: 'b', name: 'Grace', role: 'Admiral' },
        ],
      }),
      dataTable('radio', { radio: true, parts: { select: 'radio' } }),
      dataTable('expansion', { parts: { expand: true } }),
      dataTable('expansion-expanded', {
        parts: { expand: true },
        rows: [
          { id: 'a', name: 'Ada', role: 'Engineer', isExpanded: true },
          { id: 'b', name: 'Grace', role: 'Admiral' },
        ],
      }),
      dataTable('selection-and-expansion', {
        parts: { select: 'multi', expand: true },
      }),
      dataTable('batch-actions', {
        parts: { select: 'multi', batchActions: true },
        rows: [
          { id: 'a', name: 'Ada', role: 'Engineer', isSelected: true },
          { id: 'b', name: 'Grace', role: 'Admiral' },
        ],
      }),
    ],
  },
  {
    name: 'TableContainer',
    variants: [
      tableContainer('default', {}),
      tableContainer('title', { title: 'Team' }),
      tableContainer('description', { description: 'Who works here' }),
      tableContainer('title-description', {
        title: 'Team',
        description: 'Who works here',
      }),
      tableContainer('sticky-header', { title: 'Team', stickyHeader: true }),
      tableContainer('static-width', { title: 'Team', useStaticWidth: true }),
      tableContainer('ai-enabled', { title: 'Team', aiEnabled: true }),
    ],
  },
  {
    name: 'Table',
    variants: [
      table('default', {}),
      table('size-xs', { size: 'xs' }),
      table('size-sm', { size: 'sm' }),
      table('size-md', { size: 'md' }),
      table('size-lg', { size: 'lg' }),
      table('size-xl', { size: 'xl' }),
      table('zebra', { useZebraStyles: true }),
      table('sortable', { isSortable: true }),
      table('static-width', { useStaticWidth: true }),
      table('sticky-header', { stickyHeader: true }),
      table('overflow-menu-visible', { overflowMenuOnHover: false }),
      table('auto-align', { experimentalAutoAlign: true }),
    ],
  },
  {
    name: 'TableHeader',
    variants: [
      tableHeader('default', {}),
      tableHeader('scope-row', { scope: 'row' }),
      tableHeader('col-span', { colSpan: 2 }),
      tableHeader('sortable', { isSortable: true }),
      tableHeader('sortable-none', {
        isSortable: true,
        isSortHeader: true,
        sortDirection: 'NONE',
      }),
      tableHeader('sortable-ascending', {
        isSortable: true,
        isSortHeader: true,
        sortDirection: 'ASC',
      }),
      tableHeader('sortable-descending', {
        isSortable: true,
        isSortHeader: true,
        sortDirection: 'DESC',
      }),
      tableHeader('decorator', {}, { decorator: true }),
      tableHeader(
        'sortable-decorator',
        { isSortable: true },
        { decorator: true },
      ),
    ],
  },
  {
    name: 'TableRow',
    variants: [
      tableRow('default', {}),
      tableRow('selected', { isSelected: true }),
      tableRow('ai-label', {}, { decorator: true }),
      tableRow('ai-label-selected', { isSelected: true }, { decorator: true }),
    ],
  },
  {
    name: 'TableCell',
    variants: [
      tableCell('default', {}),
      tableCell('col-span', { colSpan: 2 }),
      tableCell('headers', { headers: 'name' }),
    ],
  },
  {
    name: 'TableToolbar',
    variants: [
      tableToolbar('default', {}),
      tableToolbar('size-xs', { size: 'xs' }),
      tableToolbar('size-sm', { size: 'sm' }),
      tableToolbar('size-lg', { size: 'lg' }),
      tableToolbar('aria-label', { 'aria-label': 'Load balancer actions' }),
    ],
  },
  {
    name: 'TableToolbarContent',
    variants: [
      tableToolbarPart(
        'default',
        {},
        { part: 'TableActionList', selector: '.cds--toolbar-content' },
      ),
    ],
  },
  {
    name: 'TableActionList',
    variants: [tableActionList('default', {})],
  },
  {
    name: 'TableToolbarSearch',
    variants: [
      ...[
        ['default', {}],
        ['persistent', { persistent: true }],
        ['expanded', { expanded: true }],
        ['default-expanded', { defaultExpanded: true }],
        ['disabled', { disabled: true }],
        ['default-value', { defaultValue: 'Load' }],
        ['collapsed-value', { expanded: false, defaultValue: 'Load' }],
        ['size-sm', { size: 'sm' }],
        ['label-text', { labelText: 'Filter balancers' }],
        ['placeholder', { placeholder: 'Find a balancer' }],
        ['id', { id: 'filter' }],
        ['search-container-class', { searchContainerClass: 'custom-search' }],
        ['class-name', { className: 'custom-class' }],
      ].map(([name, props]) =>
        tableToolbarPart(name, props, {
          part: 'TableToolbarSearch',
          props,
          selector: '.cds--search',
        }),
      ),
      tableToolbarPart(
        'in-toolbar-size-sm',
        { toolbar: { size: 'sm' } },
        { part: 'TableToolbarSearch', selector: '.cds--search' },
      ),
    ],
  },
  {
    name: 'TableToolbarMenu',
    variants: [
      tableToolbarMenu('trigger', {}),
      tableToolbarMenu('trigger-size-sm', { size: 'sm' }),
      tableToolbarMenu('trigger-icon-description', {
        iconDescription: 'Table settings',
      }),
      tableToolbarMenu('trigger-class-name', { className: 'custom-class' }),
      tableToolbarMenu('trigger-disabled', { disabled: true }),
      tableToolbarMenu('open', { open: true }, { root: 'menu' }),
      tableToolbarMenu(
        'open-menu-options-class',
        { open: true, menuOptionsClass: 'custom-menu' },
        { root: 'menu' },
      ),
    ],
  },
  {
    name: 'TableToolbarAction',
    variants: [tableToolbarMenu('default', { open: true }, { root: 'action' })],
  },
  {
    name: 'TableBatchActions',
    variants: [
      tableBatchActions('default', {}),
      tableBatchActions('active', {
        shouldShowBatchActions: true,
        totalSelected: 2,
      }),
      tableBatchActions('one-selected', {
        shouldShowBatchActions: true,
        totalSelected: 1,
      }),
      tableBatchActions('select-all', {
        shouldShowBatchActions: true,
        totalSelected: 2,
        totalCount: 8,
        onSelectAll: () => {},
      }),
      tableBatchActions('class-name', {
        className: 'custom-class',
        shouldShowBatchActions: true,
        totalSelected: 2,
      }),
    ],
  },
  {
    name: 'TableBatchAction',
    variants: [
      tableBatchAction('default', {}),
      tableBatchAction('kind-secondary', { kind: 'secondary' }),
      tableBatchAction('size-sm', { size: 'sm' }),
      tableBatchAction('disabled', { disabled: true }),
      tableBatchAction('icon-description', {
        hasIconOnly: true,
        iconDescription: 'Add item',
      }),
    ],
  },
  {
    name: 'TableSelectAll',
    variants: [
      tableSelectAll('default', {}),
      tableSelectAll('checked', { checked: true }),
      tableSelectAll('indeterminate', { indeterminate: true }),
      tableSelectAll('disabled', { disabled: true }),
      tableSelectAll('aria-label', { 'aria-label': 'Select every row' }),
      tableSelectAll('class-name', { className: 'mine' }),
    ],
  },
  {
    name: 'TableSelectRow',
    variants: [
      tableSelectRow('default', {}),
      tableSelectRow('checked', { checked: true }),
      tableSelectRow('disabled', { disabled: true }),
      tableSelectRow('aria-label', { 'aria-label': 'Select Ada' }),
      tableSelectRow('class-name', { className: 'mine' }),
      tableSelectRow('radio', { radio: true }),
      tableSelectRow('radio-checked', { radio: true, checked: true }),
      tableSelectRow('radio-aria-label', {
        radio: true,
        'aria-label': 'Select Ada',
      }),
    ],
  },
  {
    name: 'TableExpandHeader',
    variants: [
      tableExpandHeader('default', {}),
      tableExpandHeader('enable-toggle', {
        enableToggle: true,
        isExpanded: false,
        onExpand: () => {},
        'aria-label': 'Expand all rows',
        'aria-controls': 'details',
        expandIconDescription: 'Expand',
      }),
      tableExpandHeader('expanded', {
        enableToggle: true,
        isExpanded: true,
        onExpand: () => {},
        'aria-label': 'Collapse all rows',
      }),
      tableExpandHeader('id', { id: 'toggle' }),
    ],
  },
  {
    name: 'TableExpandRow',
    variants: [
      tableExpandRow('default', {}),
      tableExpandRow('expanded', { isExpanded: true }),
      tableExpandRow('selected', { isSelected: true }),
      tableExpandRow('labelled', {
        'aria-label': 'Expand Ada',
        'aria-controls': 'details',
        expandIconDescription: 'Expand',
      }),
      tableExpandRow('expand-header', { expandHeader: 'toggle' }),
    ],
  },
  {
    name: 'TableExpandedRow',
    variants: [
      tableExpandedRow('default', {}),
      tableExpandedRow('class-name', { className: 'mine' }),
    ],
  },
  {
    name: 'TableDecoratorRow',
    variants: [tableDecoratorRow('ai-label')],
  },
  {
    name: 'Tabs',
    variants: [
      tabs('default', {}),
      tabs('selected-index', {}, { tabsProps: { defaultSelectedIndex: 1 } }),
      tabs('disabled-tab', {}, { tabOverrides: { 1: { disabled: true } } }),
      tabs('size-sm', { size: 'sm' }),
      tabs('manual-activation', { activation: 'manual' }),
      tabs('contained', { contained: true }),
      tabs('contained-size-lg', { contained: true, size: 'lg' }),
      tabs(
        'contained-secondary-label',
        { contained: true },
        {
          tabOverrides: { 0: { secondaryLabel: 'Secondary' } },
        },
      ),
      tabs('contained-full-width', { contained: true, fullWidth: true }),
      tabs(
        'dismissable',
        {},
        { tabsProps: { dismissable: true, onTabCloseRequest: () => {} } },
      ),
      tabs('selected-panel', {}, { pickPanel: 1 }),
    ],
  },
  {
    name: 'IconTab',
    variants: [
      iconTabs('icon-size-default', { iconSize: 'default' }),
      iconTabs('icon-size-lg', { iconSize: 'lg' }),
      iconTabs(
        'badge-indicator',
        { iconSize: 'default' },
        { tabOverrides: { 2: { badgeIndicator: true } } },
      ),
      iconTabs(
        'disabled',
        { iconSize: 'default' },
        { tabOverrides: { 0: { disabled: true } } },
      ),
    ],
  },
  {
    name: 'TabsVertical',
    variants: [
      tabsVertical('default', {}),
      tabsVertical('size-sm', { size: 'sm' }),
      tabsVertical(
        'selected-index',
        {},
        { tabsProps: { defaultSelectedIndex: 1 } },
      ),
      tabsVertical(
        'disabled-tab',
        {},
        { tabOverrides: { 1: { disabled: true } } },
      ),
      tabsVertical('height', {}, { tabsProps: { height: '400px' } }),
    ],
  },
  {
    name: 'TabContent',
    variants: [
      tabContent('selected', { selected: true }),
      tabContent('hidden', { selected: false }),
    ],
  },
  {
    name: 'PageHeader',
    variants: [
      pageHeader('content', ({ h, PageHeader }) =>
        h(
          PageHeader.Root,
          null,
          h(
            PageHeader.Content,
            { title: 'Virtual machine' },
            h(PageHeader.ContentText, { subtitle: 'Subtitle' }, 'Some text'),
          ),
        ),
      ),
      pageHeader('breadcrumb-bar', (parts) => {
        const { h, PageHeader, Carbon } = parts;
        return h(
          PageHeader.Root,
          { fullWidthGrid: 'xl', narrowGrid: true },
          h(
            PageHeader.BreadcrumbBar,
            {
              border: false,
              renderIcon: () => h('svg', { width: 16, height: 16 }),
              pageActionsFlush: true,
              pageActions: h('div', null, 'Page actions'),
            },
            breadcrumbs(
              parts,
              h(
                PageHeader.TitleBreadcrumb,
                { 'data-fixed': true },
                'Virtual machine',
              ),
            ),
          ),
          h(PageHeader.Content, {
            title: 'Virtual machine',
            titleAs: 'h2',
            renderIcon: () => h('svg', { width: 32, height: 32 }),
            contextualActions: h(Carbon.Tag, { type: 'blue' }, 'Tag'),
          }),
        );
      }),
      pageHeader('tab-bar', ({ h, PageHeader }) =>
        h(
          PageHeader.Root,
          null,
          h(PageHeader.Content, { title: 'Virtual machine', titleTruncate: 1 }),
          h(
            PageHeader.TabBar,
            {
              disableStickyTabBar: true,
              tags: h('div', { className: 'tags' }, 'Tags'),
              scroller: h('div', { className: 'scroller' }, 'Scroller'),
            },
            h('div', { className: 'tabs' }, 'Tabs'),
          ),
        ),
      ),
      pageHeader('tab-bar-without-tags', ({ h, PageHeader }) =>
        h(
          PageHeader.Root,
          null,
          h(PageHeader.TabBar, null, h('div', { className: 'tabs' }, 'Tabs')),
        ),
      ),
      pageHeader('hero-image', ({ h, PageHeader }) =>
        h(
          PageHeader.Root,
          null,
          h(
            PageHeader.HeroImage,
            { objectFit: 'contain' },
            h('img', { src: 'hero.jpg', alt: 'Hero' }),
          ),
        ),
      ),
      pageHeader('scroll-button', ({ h, PageHeader }) =>
        h(PageHeader.Root, null, h(PageHeader.ScrollButton, null)),
      ),
      pageHeader('content-page-actions', ({ h, PageHeader }) =>
        h(
          PageHeader.Root,
          null,
          h(PageHeader.Content, {
            title: 'Virtual machine',
            pageActions: h(PageHeader.ContentPageActions, {
              menuButtonLabel: 'Actions',
              actions: ['one', 'two'].map((id) => ({
                id,
                onClick: () => {},
                body: h(
                  'button',
                  { type: 'button', className: 'cds--btn' },
                  id,
                ),
                menuItem: { label: id },
              })),
            }),
          }),
        ),
      ),
      pageHeader('breadcrumb-page-actions', ({ h, PageHeader }) =>
        h(
          PageHeader.Root,
          null,
          h(PageHeader.BreadcrumbBar, {
            pageActions: h(PageHeader.BreadcrumbPageActions, {
              actions: [],
              buttonSize: 'sm',
              overflowMenuLabel: 'More',
            }),
          }),
        ),
      ),
      pageHeader('tag-overflow', ({ h, PageHeader }) =>
        h(
          PageHeader.Root,
          null,
          h(
            PageHeader.TabBar,
            {
              tags: h(
                PageHeader.TagOverflow,
                {
                  renderOverflowTag: (hidden, onClick, open, triggerId) =>
                    h(
                      'button',
                      {
                        id: triggerId,
                        type: 'button',
                        onClick,
                        'aria-expanded': open,
                      },
                      `+${hidden.length}`,
                    ),
                  renderPopoverContent: () => null,
                },
                h('span', { id: 'tag-1' }, 'Tag 1'),
                h('span', { id: 'tag-2' }, 'Tag 2'),
              ),
            },
            h('div', { className: 'tabs' }, 'Tabs'),
          ),
        ),
      ),
    ],
  },
  {
    name: 'TruncatedText',
    variants: [
      { name: 'default', props: { value: 'Virtual machine' } },
      { name: 'lines', props: { value: 'Virtual machine', lines: 3 } },
      {
        name: 'expand',
        props: {
          value: 'Virtual machine',
          type: 'expand',
          expandLabel: 'View more',
          collapseLabel: 'View less',
        },
      },
      {
        name: 'id-and-class',
        props: {
          value: 'Virtual machine',
          id: 'example-id',
          className: 'custom-class',
        },
      },
    ].map((variant) => ({
      ...variant,
      createElement: (React) =>
        React.createElement(CarbonTruncatedText, variant.props),
    })),
  }, // Carbon for IBM Products (`ibmProducts`), rendered from
  // @carbon/ibm-products.
  {
    name: 'EmptyState',
    ibmProducts: true,
    variants: [
      ibmProducts('EmptyState', 'default', {
        title: 'Start by adding data assets',
        subtitle: 'Click Upload assets to upload your data',
      }),
      ibmProducts('EmptyState', 'illustration', {
        title: 'Start by adding data assets',
        illustration: 'empty.svg',
        illustrationDescription: 'Empty',
        illustrationPosition: 'right',
      }),
      ibmProducts('EmptyState', 'small-with-action-and-link', {
        title: 'Start by adding data assets',
        subtitle: 'Click Upload assets to upload your data',
        size: 'sm',
        headingAs: 'h3',
        action: { text: 'Create new', kind: 'secondary', onClick: () => {} },
        link: { text: 'View documentation', href: '/docs' },
      }),
    ],
  },
  ...[
    'ErrorEmptyState',
    'NoDataEmptyState',
    'NoTagsEmptyState',
    'NotFoundEmptyState',
    'NotificationsEmptyState',
    'UnauthorizedEmptyState',
  ].map((name) => ({
    name,
    ibmProducts: true,
    variants: [
      ibmProducts(name, 'light', {
        title: 'Start by adding data assets',
        subtitle: 'Click Upload assets to upload your data',
      }),
      ibmProducts(name, 'dark-small', {
        title: 'Start by adding data assets',
        illustrationTheme: 'dark',
        illustrationPosition: 'left',
        size: 'sm',
      }),
    ],
  })),
  {
    name: 'FullPageError',
    ibmProducts: true,
    // Carbon v12 moves it into Carbon React, which renders it with `cds--`.
    movesToCarbonReact: true,
    variants: ['custom', '403', '404'].map((kind) =>
      ibmProducts('FullPageError', kind, {
        kind,
        label: 'Error 404',
        title: 'Page not found',
        description: 'The page you requested has moved or is unavailable.',
      }),
    ),
  },
  // UI shell, skeletons and AspectRatio.
  {
    name: 'Header',
    variants: [
      part('default', { 'aria-label': 'Platform' }, (h, Carbon, props) =>
        h(Carbon.Header, props, 'Header'),
      ),
    ],
  },
  {
    name: 'HeaderGlobalAction',
    variants: [
      part('default', { 'aria-label': 'Notifications' }, (h, Carbon, props) =>
        h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
      part(
        'active',
        { 'aria-label': 'Notifications', isActive: true },
        (h, Carbon, props) =>
          h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
      part(
        'align-start',
        { 'aria-label': 'Notifications', tooltipAlignment: 'start' },
        (h, Carbon, props) =>
          h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
      part(
        'align-end',
        { 'aria-label': 'Notifications', tooltipAlignment: 'end' },
        (h, Carbon, props) =>
          h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
      part(
        'low-contrast',
        { 'aria-label': 'Notifications', tooltipHighContrast: false },
        (h, Carbon, props) =>
          h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
      part(
        'drop-shadow',
        { 'aria-label': 'Notifications', tooltipDropShadow: true },
        (h, Carbon, props) =>
          h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
      part(
        'badge-dot',
        { 'aria-label': 'Notifications', badgeCount: 0 },
        (h, Carbon, props) =>
          h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
      part(
        'badge-count',
        { 'aria-label': 'Notifications', badgeCount: 4 },
        (h, Carbon, props) =>
          h(Carbon.HeaderGlobalAction, props, h(Notification, { size: 20 })),
      ),
    ],
  },
  {
    name: 'HeaderGlobalBar',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.HeaderGlobalBar, props, 'Actions'),
      ),
    ],
  },
  {
    name: 'HeaderMenu',
    variants: [
      part(
        'default',
        { menuLinkName: 'Menu', 'aria-label': 'Products' },
        (h, Carbon, props) =>
          h(
            Carbon.HeaderMenu,
            { ...props },
            h(Carbon.HeaderMenuItem, { href: '#' }, 'Item'),
          ),
      ),
      part(
        'labelled-by',
        { menuLinkName: 'Menu', 'aria-labelledby': 'Products' },
        (h, Carbon, props) =>
          h(
            Carbon.HeaderMenu,
            { ...props },
            h(Carbon.HeaderMenuItem, { href: '#' }, 'Item'),
          ),
      ),
      part(
        'active',
        { menuLinkName: 'Menu', 'aria-label': 'Products', isActive: true },
        (h, Carbon, props) =>
          h(
            Carbon.HeaderMenu,
            { ...props },
            h(Carbon.HeaderMenuItem, { href: '#' }, 'Item'),
          ),
      ),
      part(
        'current-item',
        { menuLinkName: 'Menu', 'aria-label': 'Products' },
        (h, Carbon, props) =>
          h(
            Carbon.HeaderMenu,
            { ...props },
            h(Carbon.HeaderMenuItem, { href: '#', isActive: true }, 'Item'),
          ),
      ),
      part(
        'menu-content',
        {
          menuLinkName: 'Menu',
          'aria-label': 'Products',
          renderMenuContent: 'Add',
        },
        (h, Carbon, props) =>
          h(
            Carbon.HeaderMenu,
            { ...props, renderMenuContent: Add },
            h(Carbon.HeaderMenuItem, { href: '#' }, 'Item'),
          ),
      ),
    ],
  },
  {
    name: 'HeaderMenuButton',
    variants: [
      part('default', { 'aria-label': 'Open menu' }, (h, Carbon, props) =>
        h(Carbon.HeaderMenuButton, props),
      ),
      part(
        'active',
        { 'aria-label': 'Open menu', isActive: true },
        (h, Carbon, props) => h(Carbon.HeaderMenuButton, props),
      ),
      part(
        'collapsible',
        { 'aria-label': 'Open menu', isCollapsible: true },
        (h, Carbon, props) => h(Carbon.HeaderMenuButton, props),
      ),
      part(
        'menu-icon',
        {
          'aria-label': 'Open menu',
          renderMenuIcon: 'Add',
          renderCloseIcon: 'Chat',
        },
        (h, Carbon, props) =>
          h(Carbon.HeaderMenuButton, {
            ...props,
            renderMenuIcon: h(Add),
            renderCloseIcon: h(Chat),
          }),
      ),
      part(
        'close-icon',
        {
          'aria-label': 'Open menu',
          isActive: true,
          renderMenuIcon: 'Add',
          renderCloseIcon: 'Chat',
        },
        (h, Carbon, props) =>
          h(Carbon.HeaderMenuButton, {
            ...props,
            renderMenuIcon: h(Add),
            renderCloseIcon: h(Chat),
          }),
      ),
    ],
  },
  {
    name: 'HeaderMenuItem',
    variants: [
      part('default', { href: '#' }, (h, Carbon, props) =>
        h(Carbon.HeaderMenuItem, props, 'Link'),
      ),
      part('active', { href: '#', isActive: true }, (h, Carbon, props) =>
        h(Carbon.HeaderMenuItem, props, 'Link'),
      ),
      part(
        'active-aria-current-page',
        { href: '#', isActive: true, 'aria-current': 'page' },
        (h, Carbon, props) => h(Carbon.HeaderMenuItem, props, 'Link'),
      ),
      part(
        'li-class-and-role',
        { href: '#', className: 'custom', role: 'none' },
        (h, Carbon, props) => h(Carbon.HeaderMenuItem, props, 'Link'),
      ),
      part('as-button', { as: 'button' }, (h, Carbon, props) =>
        h(Carbon.HeaderMenuItem, props, 'Link'),
      ),
    ],
  },
  {
    name: 'HeaderName',
    variants: [
      part('default', { href: '#' }, (h, Carbon, props) =>
        h(Carbon.HeaderName, props, 'Platform'),
      ),
      part('prefix', { href: '#', prefix: 'Acme' }, (h, Carbon, props) =>
        h(Carbon.HeaderName, props, 'Platform'),
      ),
      part('no-prefix', { href: '#', prefix: '' }, (h, Carbon, props) =>
        h(Carbon.HeaderName, props, 'Platform'),
      ),
      part('as-button', { as: 'button' }, (h, Carbon, props) =>
        h(Carbon.HeaderName, props, 'Platform'),
      ),
    ],
  },
  {
    name: 'HeaderNavigation',
    variants: [
      part('default', { 'aria-label': 'Platform' }, (h, Carbon, props) =>
        h(
          Carbon.HeaderNavigation,
          props,
          h(Carbon.HeaderMenuItem, { href: '#' }, 'Link'),
        ),
      ),
    ],
  },
  {
    name: 'HeaderPanel',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.HeaderPanel, props, 'Panel'),
      ),
      part('expanded', { expanded: true }, (h, Carbon, props) =>
        h(Carbon.HeaderPanel, props, 'Panel'),
      ),
      part('switcher-expanded', { expanded: true }, (h, Carbon, props) =>
        h(
          Carbon.HeaderPanel,
          props,
          h(
            Carbon.Switcher,
            { 'aria-label': 'Products', ...props },
            h(Carbon.SwitcherItem, { 'aria-label': 'One', href: '#' }, 'One'),
            h(Carbon.SwitcherDivider),
            h(
              Carbon.SwitcherItem,
              { 'aria-label': 'Two', href: '#', isSelected: true },
              'Two',
            ),
          ),
        ),
      ),
    ],
  },
  {
    name: 'HeaderSideNavItems',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(
          Carbon.HeaderSideNavItems,
          props,
          h(Carbon.HeaderMenuItem, { href: '#' }, 'Link'),
        ),
      ),
      part('divider', { hasDivider: true }, (h, Carbon, props) =>
        h(
          Carbon.HeaderSideNavItems,
          props,
          h(Carbon.HeaderMenuItem, { href: '#' }, 'Link'),
        ),
      ),
    ],
  },
  {
    name: 'SkipToContent',
    variants: [
      part('default', {}, (h, Carbon, props) => h(Carbon.SkipToContent, props)),
      part(
        'text-and-href',
        { href: '#content', tabIndex: -1 },
        (h, Carbon, props) => h(Carbon.SkipToContent, props, 'Skip'),
      ),
    ],
  },
  {
    name: 'Content',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.Content, props, 'Content'),
      ),
      part('tag-name', { tagName: 'div' }, (h, Carbon, props) =>
        h(Carbon.Content, props, 'Content'),
      ),
    ],
  },
  {
    name: 'Switcher',
    variants: [
      part('default', { 'aria-label': 'Products' }, (h, Carbon, props) =>
        h(
          Carbon.Switcher,
          props,
          h(Carbon.SwitcherItem, { 'aria-label': 'One', href: '#' }, 'One'),
          h(Carbon.SwitcherDivider),
          h(
            Carbon.SwitcherItem,
            { 'aria-label': 'Two', href: '#', isSelected: true },
            'Two',
          ),
        ),
      ),
      part(
        'expanded',
        { 'aria-label': 'Products', expanded: true },
        (h, Carbon, props) =>
          h(
            Carbon.Switcher,
            props,
            h(Carbon.SwitcherItem, { 'aria-label': 'One', href: '#' }, 'One'),
            h(Carbon.SwitcherDivider),
            h(
              Carbon.SwitcherItem,
              { 'aria-label': 'Two', href: '#', isSelected: true },
              'Two',
            ),
          ),
      ),
    ],
  },
  {
    name: 'SwitcherItem',
    variants: [
      part('default', { 'aria-label': 'One', href: '#' }, (h, Carbon, props) =>
        h(Carbon.SwitcherItem, props, 'One'),
      ),
      part(
        'selected',
        { 'aria-label': 'One', href: '#', isSelected: true },
        (h, Carbon, props) => h(Carbon.SwitcherItem, props, 'One'),
      ),
      part(
        'li-class',
        { 'aria-label': 'One', href: '#', className: 'custom' },
        (h, Carbon, props) => h(Carbon.SwitcherItem, props, 'One'),
      ),
    ],
  },
  {
    name: 'SwitcherDivider',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.SwitcherDivider, props),
      ),
    ],
  },
  {
    name: 'SideNav',
    variants: [
      part('default', { 'aria-label': 'Side navigation' }, (h, Carbon, props) =>
        h(
          'div',
          null,
          h(
            Carbon.SideNav,
            props,
            h(
              Carbon.SideNavItems,
              null,
              h(Carbon.SideNavLink, { href: '#' }, 'Link'),
            ),
          ),
        ),
      ),
      part(
        'expanded',
        { 'aria-label': 'Side navigation', expanded: true },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
      part(
        'default-expanded',
        { 'aria-label': 'Side navigation', defaultExpanded: true },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
      part(
        'fixed',
        { 'aria-label': 'Side navigation', isFixedNav: true },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
      part(
        'fixed-expanded',
        { 'aria-label': 'Side navigation', isFixedNav: true, expanded: true },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
      part(
        'rail',
        { 'aria-label': 'Side navigation', isRail: true },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
      part(
        'rail-expanded',
        { 'aria-label': 'Side navigation', isRail: true, expanded: true },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
      part(
        'not-child-of-header',
        { 'aria-label': 'Side navigation', isChildOfHeader: false },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
      part(
        'not-persistent',
        { 'aria-label': 'Side navigation', isPersistent: false },
        (h, Carbon, props) =>
          h(
            'div',
            null,
            h(
              Carbon.SideNav,
              props,
              h(
                Carbon.SideNavItems,
                null,
                h(Carbon.SideNavLink, { href: '#' }, 'Link'),
              ),
            ),
          ),
      ),
    ],
  },
  {
    name: 'SideNavItems',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(
          Carbon.SideNavItems,
          props,
          h(Carbon.SideNavLink, { href: '#' }, 'Link'),
        ),
      ),
      part('expanded', { isSideNavExpanded: true }, (h, Carbon, props) =>
        h(
          Carbon.SideNavItems,
          props,
          h(Carbon.SideNavLink, { href: '#' }, 'Link'),
        ),
      ),
    ],
  },
  {
    name: 'SideNavLink',
    variants: [
      part('default', { href: '#' }, (h, Carbon, props) =>
        h(Carbon.SideNavLink, props, 'Link'),
      ),
      part(
        'expanded',
        { href: '#', isSideNavExpanded: true },
        (h, Carbon, props) => h(Carbon.SideNavLink, props, 'Link'),
      ),
      part('active', { href: '#', isActive: true }, (h, Carbon, props) =>
        h(Carbon.SideNavLink, props, 'Link'),
      ),
      part('large', { href: '#', large: true }, (h, Carbon, props) =>
        h(Carbon.SideNavLink, props, 'Link'),
      ),
      part('icon', { href: '#', renderIcon: 'Add' }, (h, Carbon, props) =>
        h(Carbon.SideNavLink, { ...props, renderIcon: Add }, 'Link'),
      ),
      part('as-button', { as: 'button' }, (h, Carbon, props) =>
        h(Carbon.SideNavLink, props, 'Link'),
      ),
    ],
  },
  {
    name: 'SideNavMenu',
    variants: [
      part('default', { title: 'Menu' }, (h, Carbon, props) =>
        h(
          Carbon.SideNavMenu,
          { ...props },
          h(Carbon.SideNavMenuItem, { href: '#' }, 'Item'),
        ),
      ),
      part(
        'side-nav-expanded',
        { title: 'Menu', isSideNavExpanded: true },
        (h, Carbon, props) =>
          h(
            Carbon.SideNavMenu,
            { ...props },
            h(Carbon.SideNavMenuItem, { href: '#' }, 'Item'),
          ),
      ),
      part(
        'open',
        { title: 'Menu', defaultExpanded: true },
        (h, Carbon, props) =>
          h(
            Carbon.SideNavMenu,
            { ...props },
            h(Carbon.SideNavMenuItem, { href: '#' }, 'Item'),
          ),
      ),
      part('active', { title: 'Menu', isActive: true }, (h, Carbon, props) =>
        h(
          Carbon.SideNavMenu,
          { ...props },
          h(Carbon.SideNavMenuItem, { href: '#' }, 'Item'),
        ),
      ),
      part('large', { title: 'Menu', large: true }, (h, Carbon, props) =>
        h(
          Carbon.SideNavMenu,
          { ...props },
          h(Carbon.SideNavMenuItem, { href: '#' }, 'Item'),
        ),
      ),
      part('icon', { title: 'Menu', renderIcon: 'Add' }, (h, Carbon, props) =>
        h(
          Carbon.SideNavMenu,
          { ...props, renderIcon: Add },
          h(Carbon.SideNavMenuItem, { href: '#' }, 'Item'),
        ),
      ),
      part('tab-index', { title: 'Menu', tabIndex: 0 }, (h, Carbon, props) =>
        h(
          Carbon.SideNavMenu,
          { ...props },
          h(Carbon.SideNavMenuItem, { href: '#' }, 'Item'),
        ),
      ),
      part('current-item', { title: 'Menu' }, (h, Carbon, props) =>
        h(
          Carbon.SideNavMenu,
          { ...props },
          h(Carbon.SideNavMenuItem, { href: '#', isActive: true }, 'Item'),
        ),
      ),
      part('aria-current-item', { title: 'Menu' }, (h, Carbon, props) =>
        h(
          Carbon.SideNavMenu,
          { ...props },
          h(
            Carbon.SideNavMenuItem,
            { href: '#', 'aria-current': 'page' },
            'Item',
          ),
        ),
      ),
    ],
  },
  {
    name: 'SideNavMenuItem',
    variants: [
      part('default', { href: '#' }, (h, Carbon, props) =>
        h(Carbon.SideNavMenuItem, props, 'Item'),
      ),
      part('active', { href: '#', isActive: true }, (h, Carbon, props) =>
        h(Carbon.SideNavMenuItem, props, 'Item'),
      ),
      part('li-class', { href: '#', className: 'custom' }, (h, Carbon, props) =>
        h(Carbon.SideNavMenuItem, props, 'Item'),
      ),
      part('as-button', { as: 'button' }, (h, Carbon, props) =>
        h(Carbon.SideNavMenuItem, props, 'Item'),
      ),
      part(
        'aria-current',
        { href: '#', 'aria-current': 'page' },
        (h, Carbon, props) => h(Carbon.SideNavMenuItem, props, 'Item'),
      ),
    ],
  },
  {
    name: 'SideNavDetails',
    variants: [
      part('default', { title: 'Title' }, (h, Carbon, props) =>
        h(Carbon.SideNavDetails, props, 'Details'),
      ),
    ],
  },
  {
    name: 'SideNavDivider',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.SideNavDivider, props),
      ),
    ],
  },
  {
    name: 'SideNavFooter',
    variants: [
      part('collapsed', { expanded: false }, (h, Carbon, props) =>
        h(Carbon.SideNavFooter, props),
      ),
      part('expanded', { expanded: true }, (h, Carbon, props) =>
        h(Carbon.SideNavFooter, props),
      ),
      part(
        'assistive-text',
        { expanded: false, assistiveText: 'Toggle navigation' },
        (h, Carbon, props) => h(Carbon.SideNavFooter, props),
      ),
    ],
  },
  {
    name: 'SideNavHeader',
    variants: [
      part('default', { renderIcon: 'Add' }, (h, Carbon) =>
        h(Carbon.SideNavHeader, { renderIcon: Add }, 'Header'),
      ),
    ],
  },
  {
    name: 'SideNavIcon',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.SideNavIcon, props, h(Add)),
      ),
      part('small', { small: true }, (h, Carbon, props) =>
        h(Carbon.SideNavIcon, props, h(Add)),
      ),
    ],
  },
  {
    name: 'SideNavItem',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.SideNavItem, props, 'Item'),
      ),
      part('large', { large: true }, (h, Carbon, props) =>
        h(Carbon.SideNavItem, props, 'Item'),
      ),
    ],
  },
  {
    name: 'SideNavLinkText',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.SideNavLinkText, props, 'Text'),
      ),
    ],
  },
  {
    name: 'SideNavSwitcher',
    variants: [
      part(
        'default',
        { labelText: 'Switcher', options: ['One', 'Two'] },
        (h, Carbon, props) => h(Carbon.SideNavSwitcher, props),
      ),
    ],
  },
  {
    name: 'AccordionSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.AccordionSkeleton, props),
      ),
      part('align-start', { align: 'start' }, (h, Carbon, props) =>
        h(Carbon.AccordionSkeleton, props),
      ),
      part('flush', { isFlush: true }, (h, Carbon, props) =>
        h(Carbon.AccordionSkeleton, props),
      ),
      part(
        'flush-align-start',
        { isFlush: true, align: 'start' },
        (h, Carbon, props) => h(Carbon.AccordionSkeleton, props),
      ),
      part('closed', { open: false }, (h, Carbon, props) =>
        h(Carbon.AccordionSkeleton, props),
      ),
      part('count', { count: 2 }, (h, Carbon, props) =>
        h(Carbon.AccordionSkeleton, props),
      ),
      part('ordered', { ordered: true }, (h, Carbon, props) =>
        h(Carbon.AccordionSkeleton, props),
      ),
    ],
  },
  {
    name: 'AISkeletonIcon',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.AISkeletonIcon, props),
      ),
    ],
  },
  {
    name: 'AISkeletonPlaceholder',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.AISkeletonPlaceholder, props),
      ),
    ],
  },
  {
    name: 'AISkeletonText',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.AISkeletonText, props),
      ),
      part('heading', { heading: true }, (h, Carbon, props) =>
        h(Carbon.AISkeletonText, props),
      ),
      part('paragraph', { paragraph: true }, (h, Carbon, props) =>
        h(Carbon.AISkeletonText, props),
      ),
      part(
        'paragraph-line-count',
        { paragraph: true, lineCount: 5 },
        (h, Carbon, props) => h(Carbon.AISkeletonText, props),
      ),
      part('width', { width: '300px' }, (h, Carbon, props) =>
        h(Carbon.AISkeletonText, props),
      ),
    ],
  },
  {
    name: 'BreadcrumbSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.BreadcrumbSkeleton, props),
      ),
      part('items', { items: 2 }, (h, Carbon, props) =>
        h(Carbon.BreadcrumbSkeleton, props),
      ),
      part('no-trailing-slash', { noTrailingSlash: true }, (h, Carbon, props) =>
        h(Carbon.BreadcrumbSkeleton, props),
      ),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.BreadcrumbSkeleton, props),
      ),
    ],
  },
  {
    name: 'ButtonSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.ButtonSkeleton, props),
      ),
      part('size-xs', { size: 'xs' }, (h, Carbon, props) =>
        h(Carbon.ButtonSkeleton, props),
      ),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.ButtonSkeleton, props),
      ),
      part('size-md', { size: 'md' }, (h, Carbon, props) =>
        h(Carbon.ButtonSkeleton, props),
      ),
      part('size-xl', { size: 'xl' }, (h, Carbon, props) =>
        h(Carbon.ButtonSkeleton, props),
      ),
      part('size-2xl', { size: '2xl' }, (h, Carbon, props) =>
        h(Carbon.ButtonSkeleton, props),
      ),
      part('href', { href: '#' }, (h, Carbon, props) =>
        h(Carbon.ButtonSkeleton, props),
      ),
    ],
  },
  {
    name: 'CheckboxSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.CheckboxSkeleton, props),
      ),
    ],
  },
  {
    name: 'CodeSnippetSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.CodeSnippetSkeleton, props),
      ),
      part('multi', { type: 'multi' }, (h, Carbon, props) =>
        h(Carbon.CodeSnippetSkeleton, props),
      ),
    ],
  },
  {
    name: 'DataTableSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.DataTableSkeleton, props),
      ),
      part(
        'headers',
        { headers: [{ header: 'Name' }, { header: 'Status' }], rowCount: 1 },
        (h, Carbon, props) => h(Carbon.DataTableSkeleton, props),
      ),
      part(
        'column-and-row-count',
        { columnCount: 2, rowCount: 3 },
        (h, Carbon, props) => h(Carbon.DataTableSkeleton, props),
      ),
      part('no-header', { showHeader: false }, (h, Carbon, props) =>
        h(Carbon.DataTableSkeleton, props),
      ),
      part('no-toolbar', { showToolbar: false }, (h, Carbon, props) =>
        h(Carbon.DataTableSkeleton, props),
      ),
      part(
        'toolbar-label',
        { toolbarLabel: 'Team toolbar' },
        (h, Carbon, props) => h(Carbon.DataTableSkeleton, props),
      ),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.DataTableSkeleton, props),
      ),
      part('zebra', { zebra: true }, (h, Carbon, props) =>
        h(Carbon.DataTableSkeleton, props),
      ),
    ],
  },
  {
    name: 'DatePickerSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.DatePickerSkeleton, props),
      ),
      part('range', { range: true }, (h, Carbon, props) =>
        h(Carbon.DatePickerSkeleton, props),
      ),
      part('hide-label', { hideLabel: true }, (h, Carbon, props) =>
        h(Carbon.DatePickerSkeleton, props),
      ),
    ],
  },
  {
    name: 'DropdownSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.DropdownSkeleton, props),
      ),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.DropdownSkeleton, props),
      ),
      part('size-lg', { size: 'lg' }, (h, Carbon, props) =>
        h(Carbon.DropdownSkeleton, props),
      ),
      part('hide-label', { hideLabel: true }, (h, Carbon, props) =>
        h(Carbon.DropdownSkeleton, props),
      ),
    ],
  },
  {
    name: 'FluidTextInputSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.FluidTextInputSkeleton, props),
      ),
    ],
  },
  {
    name: 'NumberInputSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.NumberInputSkeleton, props),
      ),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.NumberInputSkeleton, props),
      ),
      part('size-lg', { size: 'lg' }, (h, Carbon, props) =>
        h(Carbon.NumberInputSkeleton, props),
      ),
      part('hide-label', { hideLabel: true }, (h, Carbon, props) =>
        h(Carbon.NumberInputSkeleton, props),
      ),
    ],
  },
  {
    name: 'PaginationSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.PaginationSkeleton, props),
      ),
    ],
  },
  {
    name: 'ProgressIndicatorSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.ProgressIndicatorSkeleton, props),
      ),
      part('vertical', { vertical: true }, (h, Carbon, props) =>
        h(Carbon.ProgressIndicatorSkeleton, props),
      ),
    ],
  },
  {
    name: 'RadioButtonSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.RadioButtonSkeleton, props),
      ),
    ],
  },
  {
    name: 'SearchSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.SearchSkeleton, props),
      ),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.SearchSkeleton, props),
      ),
      part('size-md', { size: 'md' }, (h, Carbon, props) =>
        h(Carbon.SearchSkeleton, props),
      ),
      part('size-lg', { size: 'lg' }, (h, Carbon, props) =>
        h(Carbon.SearchSkeleton, props),
      ),
    ],
  },
  {
    name: 'SelectSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.SelectSkeleton, props),
      ),
      part('hide-label', { hideLabel: true }, (h, Carbon, props) =>
        h(Carbon.SelectSkeleton, props),
      ),
    ],
  },
  {
    name: 'StructuredListSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.StructuredListSkeleton, props),
      ),
      part('row-count', { rowCount: 2 }, (h, Carbon, props) =>
        h(Carbon.StructuredListSkeleton, props),
      ),
    ],
  },
  {
    name: 'TabsSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) => h(Carbon.TabsSkeleton, props)),
      part('contained', { contained: true }, (h, Carbon, props) =>
        h(Carbon.TabsSkeleton, props),
      ),
    ],
  },
  {
    name: 'TagSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) => h(Carbon.TagSkeleton, props)),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.TagSkeleton, props),
      ),
      part('size-md', { size: 'md' }, (h, Carbon, props) =>
        h(Carbon.TagSkeleton, props),
      ),
      part('size-lg', { size: 'lg' }, (h, Carbon, props) =>
        h(Carbon.TagSkeleton, props),
      ),
    ],
  },
  {
    name: 'TextInputSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.TextInputSkeleton, props),
      ),
      part('size-sm', { size: 'sm' }, (h, Carbon, props) =>
        h(Carbon.TextInputSkeleton, props),
      ),
      part('size-lg', { size: 'lg' }, (h, Carbon, props) =>
        h(Carbon.TextInputSkeleton, props),
      ),
      part('hide-label', { hideLabel: true }, (h, Carbon, props) =>
        h(Carbon.TextInputSkeleton, props),
      ),
    ],
  },
  {
    name: 'ToggleSkeleton',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.ToggleSkeleton, props),
      ),
    ],
  },
  {
    name: 'AspectRatio',
    variants: [
      part('default', {}, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-1x1', { ratio: '1x1' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-2x3', { ratio: '2x3' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-3x2', { ratio: '3x2' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-3x4', { ratio: '3x4' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-4x3', { ratio: '4x3' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-1x2', { ratio: '1x2' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-2x1', { ratio: '2x1' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-9x16', { ratio: '9x16' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('ratio-16x9', { ratio: '16x9' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
      part('as', { as: 'article' }, (h, Carbon, props) =>
        h(Carbon.AspectRatio, props, 'Content'),
      ),
    ],
  },
];
