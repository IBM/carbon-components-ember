# Modal

## Opening/closing modal

Your component keeps whether the modal is open. The modal never closes by itself: it calls `@onRequestClose` or `@onRequestSubmit`, and you clear `@open` there.

The close button, <kbd>Escape</kbd> and the button with `@secondaryButtonText` (unless it has `@onSecondarySubmit`) call `@onRequestClose`. So does a click outside a passive modal, but not one outside a modal with action buttons, so that a stray click doesn't lose what the user filled in. Carbon's guidelines say the same of [passive](https://www.carbondesignsystem.com/components/modal/usage/#dismissing-a-passive-modal) and [transactional](https://www.carbondesignsystem.com/components/modal/usage/#dismissing-a-transactional-modal) modals. `@preventCloseOnClickOutside` changes it: `true` keeps a passive modal open, and `false` lets one with action buttons close, which Carbon advises against.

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

## Showing progress

When the action takes time, set `@loadingStatus` to `active` and `@loadingDescription` to what's happening, such as "Deleting...". They replace the primary button's text, and it's disabled meanwhile, as is the one with `@secondaryButtonText`. The close button isn't, nor are the buttons of `@secondaryButtons`, so `@onRequestClose` and their own `onClick` decide whether the user can leave.

Once it's done, set the status to `finished`, and close the modal in `@onLoadingSuccess`, which follows 1.5 seconds later. If it fails, set it back to `inactive` so the user can try again, and say what went wrong in the body. [With Inline Loading](#anchor--components-modal--with-inline-loading) shows the status.

## Using modal title as message

When the message is one short sentence, make it the `@modalHeading` and leave out the block, rather than repeat it in the body.

## Focus management

While the modal is open, the rest of the page is inert: <kbd>Tab</kbd> can't reach it, and screen readers skip it. Menus and toasts of this addon render into the open modal, so they stay usable.

When it opens, focus goes to the first of these that it has:

1. the element that `@selectorPrimaryFocus` or `data-modal-primary-focus` marks
2. in a `@danger` modal, the secondary button, so that <kbd>Enter</kbd> doesn't run the dangerous action by accident
3. the primary button, or a passive modal's close button

When it closes, focus goes back to the element that had it before. If that element is gone by then, such as a button in a popover that closed as the modal opened, give `@launcherButtonRef` the element to focus instead: the popover's trigger, for example.

A button in a list goes too when its action refreshes the list with new objects, as `{{#each}}` then renders every row again. Give the `{{#each}}` a `key`, such as `key="id"`, and the row and its focused button stay.

When its content changes while it's open, from a form to the result for example, the focused element may go with the old content. Move focus to the new content then, such as its heading with `tabindex="-1"`.

### Specifying a query selector to the target element

Put `data-modal-primary-focus` on the element to focus, such as the first field of a form. Where you can't, give `@selectorPrimaryFocus` a CSS selector that matches it, such as `#domain`.
