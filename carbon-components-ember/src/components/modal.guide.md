# Modal

## Opening/closing modal

Your component keeps whether the modal is open. The modal never closes by itself: it calls `@onRequestClose` or `@onRequestSubmit`, and you clear `@open` there.

[With State Manager](#anchor--components-modal--with-state-manager) shows it with a button that opens the modal.

Render it wherever suits your component, next to the button that opens it, for example. An open modal is in the browser's top layer, so it needs no portal, and no ancestor's `overflow` or `z-index` affects it.

## Modal sizes

There are four responsive [sizes](https://www.carbondesignsystem.com/components/modal/usage/#modal-sizes), each a share of the window's width: `xs`, `sm`, `md` (the default) and `lg`. Set one with `@size`.

### Alignment

A paragraph directly in the modal leaves the last 20% of its line empty in most sizes, which keeps long text readable, while fields and other content take the full width. Put `cds--modal-content__regular-content` on text deeper in your markup to line it up with those paragraphs.

### Overflow content

Content taller than the modal scrolls, and fades out at the bottom to show there is more. The modal measures its content, so this needs no argument; `@hasScrollingContent={{true}}` turns it on whatever the content's height.

## Modal button variants

| Buttons | Arguments |
| --- | --- |
| None, a [passive modal](https://www.carbondesignsystem.com/components/modal/usage#passive-modal) | `@passiveModal={{true}}` |
| One | `@primaryButtonText` |
| Two | `@primaryButtonText` and `@secondaryButtonText` |
| Three | `@primaryButtonText`, and `@secondaryButtons` with two buttons |
| A dangerous primary action | `@danger={{true}}` with any of the above |

`ComposedModal` takes buttons of your own in its footer.

## Using modal title as message

When the message is one short sentence, make it the `@modalHeading` and leave out the block, rather than repeat it in the body.

## Focus management

While the modal is open, the rest of the page is inert: <kbd>Tab</kbd> can't reach it, and screen readers skip it. Menus and toasts of this addon render into the open modal, so they stay usable.

When it opens, focus goes to the first of these that it has:

1. the element that `@selectorPrimaryFocus` or `data-modal-primary-focus` marks
2. in a `@danger` modal, the secondary button, so that <kbd>Enter</kbd> doesn't run the dangerous action by accident
3. the primary button, or a passive modal's close button

When it closes, focus goes back to the element that had it before.

### Specifying a query selector to the target element

Put `data-modal-primary-focus` on the element to focus, such as the first field of a form. Where you can't, give `@selectorPrimaryFocus` a CSS selector that matches it, such as `#domain`.
