# Resizer

## A11y

The handle is a `separator` that takes focus. Name it with `aria-label`, after what it resizes, such as "Resize the side panel".

It tells screen reader users its position, `aria-valuenow`, as the first panel's share of the two from 0 to 100. With `@onResize`, where you size the panels, set `aria-valuenow` yourself if that share isn't what counts.
