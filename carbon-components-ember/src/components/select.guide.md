# Select

## Default state

Carbon recommends a select that starts empty. If one option is a sensible default, start with that one instead: the first in the list, or the one people choose most.

### Empty default option

Make the first `SelectItem` an empty one, with `@value=""` and `@text=""`.

### First option default

Without an empty option, the first one is selected. Carbon's guidance is to list options in alphabetical order, so that's rarely the best default.

### Custom option default

To start with another option, set `@defaultValue` to its value.
