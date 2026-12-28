# DataTable with batch actions

## Keyboard and screen readers

The batch bar covers the toolbar's search and buttons, and both stay on the page. Give each of their controls a `tabindex` that depends on `table.batchActionProps.shouldShowBatchActions`, so <kbd>Tab</kbd> reaches only the ones that show, and hide the toolbar's `Content` from screen readers with `aria-hidden` while the bar is over it. [Default](#anchor--components-datatable-batch-actions--default) does both.

## Rows a search hides

A selected row stays selected when a search hides it, and `table.selectedRows` still has it, so say how many rows an action is about to change.
