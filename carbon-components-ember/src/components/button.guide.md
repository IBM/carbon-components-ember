# Button

## Radius

Buttons have square corners in Carbon v11 and fully rounded ones in v12. The corners are no argument of the component: they follow CSS custom properties, which a button takes from any element around it. These work in v11 too:

| Custom property | Corner |
| --- | --- |
| `--cds-button-radius` | All of them |
| `--cds-button-radius-ss` | Start-start |
| `--cds-button-radius-se` | Start-end |
| `--cds-button-radius-es` | End-start |
| `--cds-button-radius-ee` | End-end |

The corners follow the writing direction, so they need no other rules for right to left. In Sass, the `radius` mixin of `@carbon/styles/scss/components/button` sets the same properties.

### Flatten a region

Set `--cds-button-radius` on an element to change every button in it:

```css
.my-toolbar {
  --cds-button-radius: 0;
}
```

### Per-corner

A corner's own property wins over `--cds-button-radius`. To join two buttons, round them both and square the corners that meet:

```css
.my-split-primary {
  --cds-button-radius: 0.5rem;
  --cds-button-radius-se: 0;
  --cds-button-radius-ee: 0;
}

.my-split-trigger {
  --cds-button-radius: 0.5rem;
  --cds-button-radius-ss: 0;
  --cds-button-radius-es: 0;
}
```

### Nested regions

A region inside another can set `--cds-button-radius` again for its own buttons. A corner's property set further out still wins there, so set that one again too.

## Danger Button

Pick the danger kind by how much the destructive action stands out in the task. When it's the main or a required step, use `danger`. When it's one of several actions to choose from, use `danger--tertiary` or `danger--ghost`. `@dangerDescription` tells screen reader users that the action is a dangerous one.
