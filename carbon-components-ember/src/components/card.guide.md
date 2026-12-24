# Card

## Subcomponents

| Part | What it's for |
| --- | --- |
| `Header` | The title, with media above it and actions beside it |
| `Title` | The heading, with an optional `@label` above and `@description` below |
| `Actions` | The buttons in the header, each in an `Action` |
| `Media` | An image or a video: in a fixed aspect ratio, or as tall as the content in a `@horizontal` card |
| `Body` | The content |
| `Footer` | The buttons along the bottom, each in an `Action` |
| `Content` | The header, body and footer of a `@horizontal` card, beside its media |

## Clickable cards

A clickable card is one control: a press anywhere on it does its one action. Name it with `aria-label` or `aria-labelledby`, as its content is a lot to read out for a name. It has a footer of its own, with an icon that shows it can be pressed, so it renders no `Footer`. `@renderFooterIcon` changes the icon.

### Action card

For an action on the page, such as opening a modal, set `@clickable={{true}}` and handle `{{on "click"}}`. <kbd>Enter</kbd> and <kbd>Space</kbd> click it too.

### Navigation card

To go to another page, link the card with `@route`, or `@href` outside the app. It's then an `<a>`, so users can open it in a new tab. [Clickable](#anchor--preview-preview-card--clickable) shows both.
