# Tearsheet

## Main Anatomy

A tearsheet has a header, a footer and, between them, a body with the main content and an optional summary. The optional influencer goes beside the body, at its start, for navigation or steps.

```gts
<Tearsheet @open={{this.open}} @onClose={{this.close}} @ariaLabel="Create a cluster">
  <:header as |Header|>
    <Header as |HeaderContent NavigationBar|>…</Header>
  </:header>
  <:influencer as |Influencer|><Influencer>…</Influencer></:influencer>
  <:body as |Body|>
    <Body as |MainContent SummaryContent|>
      <MainContent>…</MainContent>
      <SummaryContent>…</SummaryContent>
    </Body>
  </:body>
  <:footer as |Footer|><Footer @actions={{this.actions}} /></:footer>
</Tearsheet>
```

On a small screen, and in a `narrow` tearsheet, the influencer and the summary are hidden. Give users a button that opens each as a side panel: it sets `@influencerPanelOpen` or `@summaryPanelOpen`, which you clear in `@onInfluencerPanelClose` or `@onSummaryPanelClose`. [Narrow Tearsheet](#anchor--components-tearsheet--narrow-tearsheet) shows it.

## Header

`HeaderContent` holds the label, title and description, and the actions beside them, before the AI label and the close button. Put each action in a `HeaderActionItem` with an `@overflowItemLabel`, its name in the menu it moves to when there's no room.

`NavigationBar` sits at the bottom of the header, for tabs or tags. Its `<:scroller>` block takes a `ScrollButton`, which collapses and expands the header.

### Collapsed header

The header collapses to 40px as the main content scrolls. The buttons in your `HeaderActionItem`s should then shrink to `xs`: `Header`'s `@onHeaderCollapse` is called with whether it's collapsed. The overflow menu's button shrinks by itself.

## Footer

Give the footer its buttons as `@actions`, each with a `label`, a `kind` and an `onClick`. It orders them and sizes them for the screen and the variant. Its block takes your own buttons instead, for a layout of your own, as [With Custom Footer Actions](#anchor--components-tearsheet--with-custom-footer-actions) does.

### Trigger button

Put `aria-haspopup="dialog"` on the button that opens the tearsheet, so screen readers say so before it's pressed.

### Landmark regions

Put the fields of a tearsheet with a form in a `<form>`, inside `MainContent`. For other content, use elements such as `<section>` with a name, so screen reader users can move between its parts.

## Stacking

Render the tearsheets of a flow in one `StackProvider`: each one behind the last opened shrinks and dims. `@stackStepSize` sets how far each sits behind the next, `sm` (0.5rem), `md` (0.75rem) or `lg` (1rem, the default). [Stacking Tearsheet](#anchor--components-tearsheet--stacking-tearsheet) shows three.
