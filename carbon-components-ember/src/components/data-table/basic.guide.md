# DataTable

## Render function

Like Carbon React's render function, the block gets everything it needs in one object, `table`.

### State

| Name | What it is |
| --- | --- |
| `table.rows` | The rows to show, sorted and filtered, each with its `cells` |
| `table.headers` | The columns |
| `table.selectedRows` | The selected rows, leaving out disabled ones |
| `table.batchActionProps` | Whether the batch actions show, and the number of selected and of all rows |

### Actions

| Name | What it does |
| --- | --- |
| `table.sortBy` | Sorts by a header's key: ascending, then descending, then not at all |
| `table.selectRow` | Selects or unselects a row, by its id; with `@radio`, only selects it |
| `table.selectAll` | Selects every row the filter shows except disabled ones, or unselects them when any row is selected |
| `table.expandRow` | Expands or collapses a row, by its id |
| `table.expandAll` | Expands or collapses every row |
| `table.onInputChange` | Filters the rows: give it to `TableToolbarSearch` as `@onChange` |

### Prop getters

There are none to spread. The parts that need the table's state come connected to it instead, such as `table.TableHeader` for `getHeaderProps` and `table.TableRow` for `getRowProps`: give each one its `@header`, `@row` or `@cell`.

## Accessible Name

Name the table for screen reader users: give `table.Table` an `aria-label`, or `aria-labelledby` with the id of its title.

## Text Wrapping Alignment

Cells are centered vertically in their row. With `@experimentalAutoAlign={{true}}`, they all line up at the top as soon as the text of one cell or header wraps. It measures the cells, so keep it to small tables.
