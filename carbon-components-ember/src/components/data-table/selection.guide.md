# DataTable selection

## Programmatic selection

To select rows from a control of your own, call the yielded `table.selectRow` with a row's id, which selects or unselects it, or only selects it in a table with `@radio`. `table.selectAll` selects every row the filter shows except disabled ones, or unselects them when any row is selected. A row with `isSelected: true` in `@rows` starts selected.
