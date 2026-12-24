# Tooltip

## Toggletips vs Tooltips

They look alike, but open and close differently. A tooltip shows on hover or focus, for a short hint with nothing in it to interact with. A `Toggletip` opens on a click, or <kbd>Enter</kbd>, and stays open, so its content can have links and buttons.

## Customizing the content of a tooltip

Pick between `@label` and `@description` by what else names the trigger. When the tooltip is all there is, as for a button with only an icon, use `@label`. When the trigger has a name of its own and the tooltip adds to it, use `@description`.

The `<:content>` block takes markup, but nothing to interact with: the tooltip is read as the trigger's name or description, so screen reader users couldn't get to it.
