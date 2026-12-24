# DataTable filtering

## Multiple filters with batch updates

The table filters by one search. For filters that [apply together](https://carbondesignsystem.com/patterns/filtering/#multiple-filters-with-batch-updates), such as checkboxes in a popover with an Apply button, keep the applied ones in your own component and give `@rows` only the rows that match. The search then looks through those.
