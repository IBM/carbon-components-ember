# PageHeader

Put the header first on the page, right under your app's own header. Its bars stick at the height where it starts, so a space above it stays there as the page scrolls, and the title shows through it.

## Observer Callbacks

The header watches what scrolls out of view, and calls `@onContentFullyCollapsed`, `@onTitleClipped` and `@onContentActionsClipped` with whether it's out of view, each time that changes. Use them to change something outside the header.

Inside it, the blocks that take actions get the same state, as `fullyCollapsed`, `titleClipped` and `contentActionsClipped`. [Custom Render With Callbacks](#anchor--components-pageheader--custom-render-with-callbacks) shows both.

## BreadcrumbBar

The bar takes a `Breadcrumb`, whose last item can be a `TitleBreadcrumb`, which shows the title once the page's own scrolls out of view. Its `<:contentActions>` and `<:pageActions>` blocks take the buttons at its end.

### BreadcrumbPageActions

It renders icon buttons from its `@actions`, each an object with an `id`, a `label`, a `renderIcon` and an `onClick`, and moves those that don't fit into a menu named by `@overflowMenuLabel`.

## TabBar

Put a `TabList` in the bar and its `TabPanels` after the header, with one `Tabs` around them both. The `<:tags>` block takes tags beside the tabs: in a `TagOverflow`, those that don't fit move into a popover. [Tab Bar With Tabs And Tags](#anchor--components-pageheader--tab-bar-with-tabs-and-tags) shows it.

### TabBar With scroller button

Put a `ScrollButton` in the `<:scroller>` block, for a button that collapses and expands the header.
