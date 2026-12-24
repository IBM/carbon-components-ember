# DataTable sorting

## Custom sorting

`@sortRow` replaces how two rows compare. It gets their values in the sorted column, and an object with the `sortDirection`, the `sortStates` to compare it with, the `locale`, the column's `key` and the default `compare`. Return a negative number to put the first row first, as `Array.prototype.sort` does:

```ts
const bySeverity: SortRowFn = (a, b, { sortDirection, sortStates }) =>
  sortDirection === sortStates.DESC ? rank(b) - rank(a) : rank(a) - rank(b);
```

It has to handle both directions itself.
