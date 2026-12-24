# FlexGrid

## Gutter modes

The [gutter](https://carbondesignsystem.com/elements/2x-grid/overview/#gutters) between columns is 32px wide by default. With `@narrow={{true}}`, columns hang 16px into it, which lines their text up with the text of components such as tiles. With `@condensed={{true}}`, it's 1px wide. The same arguments on a `Row` change that row only, so one grid can mix them, as [Mixed Gutter Modes](#anchor--elements-flexgrid--mixed-gutter-modes) does.

## FAQ

### How can I hide columns at a certain breakpoint?

Give the `Column` a span of `0` there, such as `@sm={{0}}`.

### Can I nest FlexGrid components?

No. Use the CSS `Grid`, which has subgrids.

### Why are the FlexGrid styles not working?

Carbon's compiled stylesheet leaves them out, so they're in this package's: check that the app imports `carbon-components-ember/styles.css` too.
