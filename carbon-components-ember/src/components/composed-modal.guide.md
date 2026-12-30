# ComposedModal

## Opening/closing modal

Set `@open` to open the modal, and clear it in `@onClose`, so that you can set it again. The modal closes itself on the close button, <kbd>Escape</kbd> and the footer's secondary button, and on a click outside it when it has no footer, unless `@onClose` returns `false`. One of `@secondaryButtons` with an `onClick` only calls that. The primary button only calls the footer's `@onRequestSubmit`: clear `@open` yourself once its work is done.

[With State Manager](#anchor--components-composedmodal--with-state-manager) shows it with a button that opens the modal.

Render it wherever suits your component, next to the button that opens it, for example. An open modal is in the browser's top layer, so it needs no portal, and no ancestor's `overflow` or `z-index` affects it.

## Modal sizes

There are four responsive [sizes](https://www.carbondesignsystem.com/components/modal/usage/#modal-sizes), each a share of the window's width: `xs`, `sm`, `md` (the default) and `lg`. Set one with `@size`.

### Alignment

A paragraph directly in `ModalBody` leaves the last 20% of its line empty in most sizes, which keeps long text readable. Fields should take the full width: set `@hasForm={{true}}` on a `ModalBody` that has them, and put `cds--modal-content__regular-content` on text deeper in your markup to line it up with those paragraphs.

### Overflow content

Content taller than the modal scrolls, and fades out at the bottom to show there is more. `ModalBody` measures its content, so this needs no argument; `@hasScrollingContent={{true}}` turns it on whatever the content's height.

## Modal button variants

| Buttons | `ModalFooter` |
| --- | --- |
| None, a [passive modal](https://www.carbondesignsystem.com/components/modal/usage#passive-modal) | Leave it out |
| One | `@primaryButtonText` |
| Two | `@primaryButtonText` and `@secondaryButtonText` |
| Three | `@primaryButtonText`, and `@secondaryButtons` with two buttons |
| A dangerous primary action | `@danger={{true}}` on `ComposedModal`, with any of the above |
| Your own | Its block |

Buttons in the footer's block are yours to handle, closing the modal included:

```gts
<ModalFooter>
  <Button @kind="secondary" {{on "click" this.hide}}>Cancel</Button>
  <Button {{on "click" this.save}}>Save</Button>
</ModalFooter>
```

## Using modal title as message

When the message is one short sentence, make it `ModalHeader`'s `@title` and leave out `ModalBody`, rather than repeat it there.

## Focus management

While the modal is open, the rest of the page is inert: <kbd>Tab</kbd> can't reach it, and screen readers skip it. Menus and toasts of this addon render into the open modal, so they stay usable.

When it opens, focus goes to the first of these that it has:

1. in a `@danger` modal, the secondary button, so that <kbd>Enter</kbd> doesn't run the dangerous action by accident; in any other, the element that `@selectorPrimaryFocus` or `data-modal-primary-focus` marks
2. the footer's primary button
3. the close button

When it closes, focus goes back to the element that had it before. If that element is gone by then, such as a button in a popover that closed as the modal opened, give `@launcherButtonRef` the element to focus instead: the popover's trigger, for example.

### Specifying a query selector to the target element

Put `data-modal-primary-focus` on the element to focus, such as the first field of a form. Where you can't, give `@selectorPrimaryFocus` a CSS selector that matches it, such as `#domain`.
