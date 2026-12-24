# Toggletip

## Toggletips vs Tooltips

They look alike, but open and close differently. A `Tooltip` shows on hover or focus, for a short hint with nothing in it to interact with. A toggletip opens on a click, or <kbd>Enter</kbd>, and stays open, so its content can have links and buttons.

## Alignment

`@align` says which side of the button the content opens on. Add `-start` or `-end`, as in `top-start`, to line it up with one end of the button. [Alignment](#anchor--components-toggletip--alignment) shows them.

## Customizing content

The yielded `Content` takes any markup or components.

## Actions

Put links and buttons in a `ToggletipActions` at the end of the content, one or two at most, with `sm` buttons:

```gts
<Toggletip as |toggletip|>
  <toggletip.Button @label="Show information"><Information /></toggletip.Button>
  <toggletip.Content>
    <p>Backups run every night.</p>
    <ToggletipActions>
      <Link @href="/backups">See backups</Link>
      <Button @size="sm">Back up now</Button>
    </ToggletipActions>
  </toggletip.Content>
</Toggletip>
```
