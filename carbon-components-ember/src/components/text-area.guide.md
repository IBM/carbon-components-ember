# TextArea

## Translations

With `@maxCount`, TextArea tells screen reader users how much they have left as they near the limit, and with `@enableCounter` too, the limit describes the field. `@counterMode` picks the messages about characters or about words:

| Message id | English | `count` |
| --- | --- | --- |
| `carbon.text-area.counter.characters.remaining` | 1 character left. / 5 characters left. | What's left |
| `carbon.text-area.counter.characters.max-reached` | Maximum characters reached. | The limit |
| `carbon.text-area.counter.characters.limit` | Character limit 500 | The limit |
| `carbon.text-area.counter.words.remaining` | 1 word left. / 5 words left. | What's left |
| `carbon.text-area.counter.words.max-reached` | Maximum words reached. | The limit |
| `carbon.text-area.counter.words.limit` | Word limit 500 | The limit |

To translate them for the whole app, use the `carbon.i18n` service, as the [README](https://github.com/IBM/carbon-components-ember/blob/main/README.md#translations) shows. `@translateWithId` does it for one TextArea. It gets the id and an object with `count` and `maxCount`: pick the plural form by `count`.
