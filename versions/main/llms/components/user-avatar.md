# Message item shell/User avatar

`UserAvatar` shows a person as a profile image, the first letter of their name, or a default user icon. A missing or failed image falls back to the initial, and a name with no usable initial (any character outside U+0020 to U+00FE, or no name) falls back to the icon. `@label` names the avatar for assistive technology; without it the avatar is hidden from it.

```js
import { UserAvatar } from 'carbon-components-ember/ai-chat';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@name` | `string` |  | The user's name. Its first character is the fallback initial when the name only has characters from U+0020 to U+00FE. Any other name, or no name, shows the user icon. |
| `@image` | `string` |  | URL of the profile image. If it fails to load, the avatar shows the initial or icon. Changing the URL, even back to one that failed, tries it again. |
| `@label` | `string` |  | Accessible label for the avatar. Without one it is hidden from assistive technology. |
| `@width` | `string` | `'2rem'` | Width as a CSS length, such as `48px`. |
| `@height` | `string` | `'2rem'` | Height as a CSS length, such as `48px`. |

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

```gts
import { UserAvatar } from 'carbon-components-ember/ai-chat';
import { profileImage } from '../fixtures/user-avatar.ts';

<template>
  <UserAvatar
    @name="Alice"
    @image={{profileImage}}
    @label="Agent avatar"
    @width=""
    @height=""
  />
</template>

// app/fixtures/user-avatar.ts
// A small SVG portrait, inlined so the stories need no network access.
export const profileImage = `data:image/svg+xml;utf8,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">' +
    '<rect width="64" height="64" fill="#0f62fe"/>' +
    '<circle cx="32" cy="24" r="12" fill="#ffffff"/>' +
    '<path d="M10 64c0-14 10-24 22-24s22 10 22 24z" fill="#ffffff"/>' +
    '</svg>',
)}`;
```

### With Initial

```gts
import { UserAvatar } from 'carbon-components-ember/ai-chat';

<template>
  <UserAvatar
    @name="Alice"
    @image=""
    @label="Agent avatar"
    @width=""
    @height=""
  />
</template>
```

### With Icon

```gts
import { UserAvatar } from 'carbon-components-ember/ai-chat';

<template>
  <UserAvatar @name="" @image="" @label="Agent avatar" @width="" @height="" />
</template>
```
