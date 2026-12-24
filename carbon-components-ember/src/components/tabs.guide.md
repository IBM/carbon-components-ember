# Tabs

## Activation modes

By default, a tab is selected as soon as an arrow key moves focus to it. With `@activation="manual"` on `TabList`, the arrow keys only move focus, and <kbd>Enter</kbd> or <kbd>Space</kbd> selects the tab. Use it when showing a panel is slow, such as one that loads its data. [Manual](#anchor--components-tabs--manual) shows it.

## Tabs and the grid

A tab is as wide as its label, so tabs don't line up with a grid. `@fullWidth={{true}}` on a `TabList` with `@contained={{true}}` makes them share its width equally. It applies from the `lg` breakpoint up, and to at most 8 tabs.

To have each tab take whole columns, put the tabs in a `Column` whose span is a multiple of their number. Five tabs of two columns each:

```gts
<Grid @condensed={{true}} as |grid|>
  <grid.Column @lg={{10}}>
    <Tabs as |TabList TabPanels|>
      <TabList aria-label="Sections" @contained={{true}} @fullWidth={{true}} as |Tab|>…</TabList>
      <TabPanels as |TabPanel|>…</TabPanels>
    </Tabs>
  </grid.Column>
</Grid>
```

[Contained Full Width](#anchor--components-tabs--contained-full-width) shows them in a grid.
