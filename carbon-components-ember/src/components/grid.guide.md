# Grid

## Debugging

The browser's developer tools can draw a CSS Grid's columns and gaps over the page, which shows at once whether a column or a gutter is off: see the guides for [Chrome](https://developer.chrome.com/docs/devtools/css/grid/), [Firefox](https://firefox-source-docs.mozilla.org/devtools-user/page_inspector/how_to/examine_grid_layouts/index.html) and [Safari](https://webkit.org/blog/11588/introducing-css-grid-inspector/).

## Gutter modes

The [gutter](https://carbondesignsystem.com/elements/2x-grid/overview/#gutters) between columns is 32px wide by default, 16px with `@narrow={{true}}` and 1px with `@condensed={{true}}`. `@withRowGap={{true}}` puts the same gap between rows, where there is none otherwise.

## FAQ

### How can I hide columns at a certain breakpoint?

Give the `Column` a span of `0` there, such as `@sm={{0}}`.

### Can I nest grid components?

Yes: put the `Grid` that your grid yields in a `Column`. It's a subgrid, whose columns line up with the outer grid's. It has as many as the `Column` spans, and can have its own gutter mode. An imported `Grid` starts a new grid there instead. [Subgrid](#anchor--elements-grid--subgrid) shows it.
