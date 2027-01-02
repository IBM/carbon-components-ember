# FullPageError

A whole page telling people the page they asked for isn't available, as Carbon React's `FullPageError`, which it exports from v12: usually a wrong URL (`@kind="404"`) or missing permissions (`@kind="403"`); `custom`, the default, fits any other error. Import it from `carbon-components-ember/components`. It takes a `@label`, `@title` and `@description`, and its block goes under them, for links back into the app.

```js
import { FullPageError } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@description` (required) | `string` |  | What went wrong, under the title. |
| `@kind` | `"custom" \| "403" \| "404"` | `'custom'` | Picks the illustration. |
| `@label` (required) | `string` |  | The error, above the title, such as `Error 404`. |
| `@title` (required) | `string` |  | The page's heading, such as `Page not found`. |

## Blocks

- default block: Content under the description, such as links back into the app.

## Element

`...attributes` are applied to `HTMLDivElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Default

`@kind="custom"`, the default, fits any error that isn't a 403 or a 404. `@label`, `@title` and `@description` set its text.

```gts
import { FullPageError, Link } from 'carbon-components-ember/components';

<template>
  <div class="full-page-error-story__viewport">
    <FullPageError
      @kind="custom"
      @label="Error ###"
      @title="[Error title]"
      @description="Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam."
    >
      <Link @size="lg" @href="/">– Forwarding Link 1</Link>
      <br />
      <Link @size="lg" @href="/">– Forwarding Link 2</Link>
    </FullPageError>
  </div>
</template>
```

### 403

```gts
import { FullPageError, Link } from 'carbon-components-ember/components';

<template>
  <div class="full-page-error-story__viewport">
    <FullPageError
      @kind="403"
      @label="Error 403"
      @title="Access denied"
      @description="You are not authorized to access the requested page. Please verify that you are logged in to the hosting environment and your access permissions are correct."
    >
      <Link @size="lg" @href="/">– Forwarding Link 1</Link>
      <br />
      <Link @size="lg" @href="/">– Forwarding Link 2</Link>
    </FullPageError>
  </div>
</template>
```

### 404

```gts
import { FullPageError, Link } from 'carbon-components-ember/components';

<template>
  <div class="full-page-error-story__viewport">
    <FullPageError
      @kind="404"
      @label="Error 404"
      @title="Page not found"
      @description="The page you requested has moved or is unavailable, or the specified URL is not valid. Please check the URL or search the site for the requested content."
    >
      <Link @size="lg" @href="/">– Forwarding Link 1</Link>
      <br />
      <Link @size="lg" @href="/">– Forwarding Link 2</Link>
    </FullPageError>
  </div>
</template>
```
