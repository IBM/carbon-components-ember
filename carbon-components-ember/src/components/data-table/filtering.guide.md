# DataTable filtering

## Multiple filters with batch updates

The table filters by one search. For filters that [apply together](https://carbondesignsystem.com/patterns/filtering/#multiple-filters-with-batch-updates), such as checkboxes in a popover with an Apply button, keep the applied ones in your own component and give `@rows` only the rows that match. The search then looks through those, as in [Default](#anchor--components-datatable-filtering--default), whose [filter menu](https://github.com/IBM/carbon-components-ember/tree/main/carbon-components-ember/.storybook/examples/table-toolbar-filter) you can copy into your app.
