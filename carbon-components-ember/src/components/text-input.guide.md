# TextInput

## Password Input

For a password or another secret, use `PasswordInput`, which hides what's typed and has a button that shows it. List what the value must have, such as its length and the characters allowed, in its helper text.

## Translations

With `@maxCount`, TextInput tells screen reader users how much they have left as they near the limit:

| Message id | English | `count` |
| --- | --- | --- |
| `carbon.text-input.counter.characters.remaining` | 1 character left. / 5 characters left. | What's left |
| `carbon.text-input.counter.characters.max-reached` | Maximum characters reached. | The limit |

To translate them for the whole app, use the `carbon.i18n` service, as the [README](https://github.com/IBM/carbon-components-ember/blob/main/README.md#translations) shows. `@translateWithId` does it for one TextInput. It gets the id and an object with `count` and `maxCount`: pick the plural form by `count`.
