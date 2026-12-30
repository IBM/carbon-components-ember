# Carbon Components Ember

An Ember implementation of IBM's [Carbon Design System](https://carbondesignsystem.com), kept in parity with [`@carbon/react`](https://react.carbondesignsystem.com): the same components, arguments and behaviour, written as idiomatic Ember with fully typed Glint signatures.

**[Browse the components →](https://ibm.github.io/carbon-components-ember/)** Every component has live stories, a generated API table and copyable code.

## Install

```sh
pnpm add carbon-components-ember @carbon/styles
```

It needs Ember 7.4, the current LTS, or later. It's a v2 addon for strict-mode templates (`.gts` and `.gjs`). Embroider and Vite apps work as they are; classic ember-cli apps need `ember-auto-import` 2 and `ember-template-imports`. CI tests it against the LTS, the latest Ember, and the beta and alpha channels.

pnpm 12 stops the first install at dependencies' build scripts. Carbon's packages (`@carbon/*` and `@ibm/plex*`) only send IBM's install telemetry, so deny them with [`pnpm approve`](https://pnpm.io/cli/permissions) or [`allowBuilds`](https://pnpm.io/settings/build#allowbuilds).

## Set Up

Load Carbon's styles (`@carbon/styles` 1.121 or later), then the addon's own, once in your app's entry point:

```ts
import '@carbon/styles/css/styles.css';
import 'carbon-components-ember/styles.css';
```

Besides the components' styles, `styles.css` has what your own markup uses from Carbon that its compiled stylesheet leaves out: the type classes, such as `cds--type-body-01`, and the spacing tokens on `:root`, such as `var(--cds-spacing-05)`. So your app needs no Sass for them. The components are sized in rem against the browser's root font size, 16px unless the user changes it, so don't set one: it would scale all of them.

Carbon defines its colours only under a theme's class, which the `carbon.theme` service, Carbon React's `GlobalTheme`, puts on `<html>`. Configure it when the app starts, in the application route:

```ts
import Route from '@ember/routing/route';
import { service } from '@ember/service';

import type ThemeService from 'carbon-components-ember/services/theme';

export default class ApplicationRoute extends Route {
  @service('carbon.theme') declare carbonTheme: ThemeService;

  beforeModel() {
    this.carbonTheme.configure({ light: 'white', dark: 'g100', preference: 'system' });
  }
}
```

Those are the defaults: it follows the system's light or dark mode until the user picks one. A theme switcher sets `preference` to `'light'`, `'dark'` or `'system'`, and the service saves it in local storage. An app with only one theme puts its class on `<html>` in `index.html` and sets `theme` (`this.carbonTheme.theme = 'g10'`) instead of configuring it.

So a dark theme doesn't flash light while the app loads, an app that configures the service puts this in `index.html`'s `<head>`. Before the page first paints, it applies the saved theme, or on a first visit the defaults on its second line, which have to match the app's `configure()`. Under a strict CSP, allow it by its `'sha256-…'` hash in `script-src`, or give it the page's nonce: Vite adds a placeholder for one when you set `html.cspNonce`, which your server fills in for each response.

```html
<script>
try {
  const { light = 'white', dark = 'g100', preference = 'system' } =
    JSON.parse(localStorage.getItem('cds-theme')) ?? {};
  const isDark = preference === 'dark' ||
    (preference === 'system' && matchMedia('(prefers-color-scheme: dark)').matches);
  const theme = isDark ? dark : light;
  if (['white', 'g10', 'g90', 'g100'].includes(theme)) {
    const { classList } = document.documentElement;
    classList.remove('cds--white', 'cds--g10', 'cds--g90', 'cds--g100');
    classList.add('cds--' + theme);
  }
} catch {}
</script>
```

### In an App With Its Own Styles

Carbon's compiled stylesheet resets every element and styles `<body>`, headings and links. That suits an app that's all Carbon, but in one that moves to Carbon page by page it changes the other pages too. There, build Carbon's styles from its Sass, with those rules kept to Carbon's components:

```scss
@use "@carbon/styles/scss/config" with (
  $css--body: false,
  $css--default-type: false,
  $css--font-face: false,
  $css--reset: false
);
@use "@carbon/styles/scss/reset";
@use "@carbon/styles/scss/type";
@use "@carbon/styles";

// The reset for each component's own elements. `<html>` has the theme's class.
:where([class*="cds--"]:not(button, dialog, hr, input, optgroup, option, select, svg, svg *, textarea)):not(html) {
  padding: 0;
  border: 0;
  margin: 0;
  font: inherit;
  vertical-align: baseline;
}

:is(button, input, select, textarea):where([class*="cds--"]) {
  border-radius: 0;
  font-family: inherit;
}

:is(ol, ul):where([class*="cds--"]) {
  list-style: none;
}

// The reset and default type for what's inside them, except in `Content`,
// which holds the app's pages.
:where([class*="cds--"]:not(html, .cds--content)) {
  box-sizing: border-box;

  &::before,
  &::after {
    box-sizing: inherit;
  }

  @include reset.reset;
  @include type.default-type;
}
```

Load it in place of `@carbon/styles/css/styles.css`, after the app's own styles. The app needs `sass` installed. `carbon-components-ember/styles.css` stays as it is: all it sets for the whole page is custom properties on `:root`.

- The components take the page's font, line height and text color, which Carbon sets on `<body>`. If the page's font is IBM Plex, set `$use-akamai-cdn: true` in place of `$css--font-face: false`, which loads it from IBM's CDN, as the compiled stylesheet does.
- Your own markup inside a component, such as a Modal or a Tile, gets the reset too. If another component than `Content` holds your pages, add its class beside `.cds--content`.
- Your app's rules for elements still reach Carbon's components where they're more specific than an element's name (`a:hover`, `:any-link`) or set something the reset leaves alone (`button { text-transform: uppercase; }`). Add `:not([class*="cds--"])` to those.

## Use

Import components into your `.gts` templates, from the package or from each component's own module. In a classic ember-cli build, use the modules (`carbon-components-ember/components/button`): ember-auto-import bundles everything `carbon-components-ember/components` exports, whichever components you use.

```gts
import { Button, TextInput } from 'carbon-components-ember/components';
import Add from 'carbon-components-ember/components/icons/add';

<template>
  <TextInput @labelText="Name" />
  <Button @kind="primary">Save</Button>
  <Button @hasIconOnly={{true}} @renderIcon={{Add}} @iconDescription="Add" />
</template>
```

Icons are components too: import each one from `carbon-components-ember/components/icons/<name>`, which the [icon library](https://ibm.github.io/carbon-components-ember/versions/main/?path=/story/elements-icon-library--default) finds by what it shows. They're 16px unless given a `@size`, as in `@carbon/icons-react`. The [Carbon AI Chat](https://github.com/carbon-design-system/carbon-ai-chat) components come from `carbon-components-ember/ai-chat`, under upstream's names (`ChatShell`, `CodeSnippet`), and what builds `PromptLine`'s `@extensions` (`buildCarbonExtensions`) from `carbon-components-ember/ai-chat/prompt-line`, which loads Tiptap. The charts come from `carbon-components-ember/charts`, under [`@carbon/charts-react`](https://charts.carbondesignsystem.com/react)'s names (`SimpleBarChart`, `LineChart`, `PieChart`), and [Carbon for IBM Products](https://github.com/carbon-design-system/ibm-products)' components from `carbon-components-ember/ibm-products`, under its names (`EmptyState`, `NoDataEmptyState`). Their styles are in `styles.css` too. The ones Carbon v12 moves into Carbon React, such as `PageHeader` and `FullPageError`, come from `carbon-components-ember/components`.

> [!IMPORTANT]
> **Strict mode only.** Import components, icons and modifiers as above. Loose-mode `.hbs` templates can't resolve them by name: `<Carbon::TextInput>` and `{{component "carbon/text-input"}}` don't work. Write the templates that use them as `.gts` or `.gjs`.

Components forward `...attributes` to their main element, so `class`, `id`, ARIA attributes and modifiers work on them, and Glint type-checks every argument, block and attribute.

Components don't render `style` attributes, which a Content Security Policy without `'unsafe-inline'` blocks. They set inline styles through CSSOM instead, with the `{{style}}` modifier from [ember-style-modifier](https://github.com/jelhan/ember-style-modifier), and their tests run under `style-src-attr 'none'`. Under such a policy, style them with classes rather than `style="..."`, and set values you compute with `{{style}}` (add ember-style-modifier to your app's dependencies). Modifiers don't run on a server, so with server-side rendering these styles, such as ProgressBar's fill, apply once the app starts in the browser.

AI Chat's `CodeSnippet` adds the editor's styles as `<style>` elements, which a policy without `'unsafe-inline'` only allows with its nonce. Put the nonce in a `<meta property="csp-nonce" nonce="…">` tag, the one Vite emits when you set `html.cspNonce`; in a classic build, add the tag to `app/index.html`. Either way, your server fills in each response's nonce. The tests run under `style-src-elem 'self' 'nonce-…'` too.

### Services

Unlike components, services are looked up by name, under `carbon.`:

```ts
import Component from '@glimmer/component';
import { service } from '@ember/service';

import type NotificationService from 'carbon-components-ember/services/notifications';

class Save extends Component {
  @service('carbon.notifications') declare notifications: NotificationService;

  saved = () => this.notifications.success({ title: 'Saved' });
}
```

That service shows toasts in a `ToastNotificationList`, which you render once in the application template. While a `Modal` is open, the list moves into it, so its toasts can be used over the modal. A toast's `attributes` go on its element, such as an `id` your tests find it by, and its `content` is a component rendered in it: rich text, or a link in a toast with an action.

An [ember-engines](https://ember-engines.com) engine shares them with its host, as it does the router: list them in the engine's `dependencies` and in the host's `engines` entry for it. `serviceNames` names them all, so an upgrade that adds one needs no change:

```ts
import { serviceNames } from 'carbon-components-ember/services';

// The engine
export default class Admin extends Engine {
  dependencies = { services: ['router', ...serviceNames] };
}

// The host app
export default class App extends Application {
  engines = {
    admin: { dependencies: { services: ['router', ...serviceNames] } },
  };
}
```

An app whose resolver sees only `App#modules`, without Embroider's compat layer, doesn't get the services from the package's app tree, so add them to `modules` with `serviceModules`:

```ts
import Application from '@ember/application';
import { serviceModules } from 'carbon-components-ember/services';

export default class App extends Application {
  modules = {
    // …the app's own modules
    ...serviceModules,
  };
}
```

## Test

Menus, portals and DatePicker calendars render into `document.body`, outside your tests' root, so `click`, `find` and `assert.dom` don't find them. Call `setupCarbon` in the `setupRenderingTest` and `setupApplicationTest` of `tests/helpers/index.ts`, after they call ember-qunit's own, and it renders them in the test root:

```ts
import { setupRenderingTest as upstreamSetupRenderingTest } from 'ember-qunit';
import { setupCarbon } from 'carbon-components-ember/test-support';

export function setupRenderingTest(hooks: NestedHooks) {
  upstreamSetupRenderingTest(hooks);
  setupCarbon(hooks);
}
```

`selectItem` picks an item by its text in a Dropdown, ComboBox, MultiSelect or FilterableMultiSelect, fluid or not, opening its menu first. It fails when the menu doesn't open or the item is missing or disabled:

```ts
import { selectItem } from 'carbon-components-ember/test-support';

await selectItem('[data-test-region]', 'Europe');
```

## Use with AI agents

The package ships an [agent skill](https://agentskills.io) for coding agents. It tells them to look each component up rather than guess, how Carbon's docs and Figma designs, written for React, carry over to Ember, and to type-check what they write with Glint. It also carries every component's import, guidance, arguments, blocks and examples. All of it comes with the version your app has installed, so it updates with the package and works offline.

Install it with one of these. We recommend pnpm, which needs no other tool:

- **pnpm 12.11 or later:** run `pnpm approve carbon-components-ember` once, and name the skills folders of the agents you use in `pnpm-workspace.yaml`:

  ```yaml
  skills:
    dirs:
      - .claude/skills
  ```

  Commit `pnpm-workspace.yaml` and the `.gitignore` your next install adds to each folder; every install then links the skill there. Without `skills.dirs`, pnpm links only into skills folders that already exist and that of an agent running the install. With neither, as in CI or a Docker build, it leaves the skill out, and some 12.x versions fail the install. See pnpm's [Agent Skills](https://pnpm.io/agent-skills).

- **[TanStack Intent](https://tanstack.com/intent/latest/docs/getting-started/quick-start-consumers),** with any package manager: once it's set up, agents load the skill as `carbon-components-ember#carbon-components-ember`.
- **[`skills`](https://github.com/vercel-labs/skills),** for npm and Yarn: add it as a dev dependency, and `"postinstall": "skills sync -y"` to the scripts in your `package.json`. It links the skill on every install. Yarn 2 and later need `nodeLinker: node-modules`.
- **No tool:** tell your agent, in your `AGENTS.md`, to read `node_modules/carbon-components-ember/skills/carbon-components-ember/SKILL.md` before working on the UI.

[`carbon-components-ember-mcp`](https://github.com/IBM/carbon-components-ember/tree/main/carbon-components-ember-mcp#readme) serves the same docs over MCP, searches Carbon's icons and design tokens, and gives agents the skill's instructions when they connect. Install it in your app, so it only changes when you update it, and add it from your app's directory, for example in Claude Code:

```sh
pnpm add -D carbon-components-ember-mcp
claude mcp add carbon-components-ember -- node node_modules/carbon-components-ember-mcp/bin.mjs
```

The server's README covers VS Code and Cursor.

If your app has its own Storybook, compose ours into it, in its `main.ts`:

```ts
refs: {
  carbon: {
    title: 'Carbon',
    url: 'https://ibm.github.io/carbon-components-ember/versions/v4.0.0-carbon-components-ember',
  },
},
```

Our pages join its sidebar and, with [`@storybook/addon-mcp`](https://github.com/storybookjs/mcp/tree/main/packages/addon-mcp#readme), its MCP endpoint serves our components' docs beside your own. Use the version you have installed, or `versions/main`.

Tools that read documentation from the web can start from [`llms.txt`](https://ibm.github.io/carbon-components-ember/versions/main/llms.txt), which lists the same pages for `main`, or [`llms-full.txt`](https://ibm.github.io/carbon-components-ember/versions/main/llms-full.txt), which has them all in one file.

## Feature flags

Carbon's feature flags for the whole app are the `carbon.feature-flags` service's. The `enable-v12-*` flags preview Carbon v12's behaviour, and `enable-v12-release` turns them all on. Set them before the app renders, in the application route:

```ts
import Route from '@ember/routing/route';
import { service } from '@ember/service';

import type FeatureFlagsService from 'carbon-components-ember/services/feature-flags';

export default class ApplicationRoute extends Route {
  @service('carbon.feature-flags') declare featureFlags: FeatureFlagsService;

  beforeModel() {
    this.featureFlags.enable('enable-v12-release');
  }
}
```

`<FeatureFlags>` sets flags for part of the page, as in Carbon React, over the flags around it:

```gjs
import { FeatureFlags, Tooltip } from 'carbon-components-ember/components';

<template>
  <FeatureFlags @enableV12Autoalign={{true}}>
    <Tooltip @label="Copied">…</Tooltip>
  </FeatureFlags>
</template>
```

With server-side rendering, the components in it get the app's flags.

The service also has `disable()` and `merge()`. It starts as Carbon React does, with `enable-css-grid` and `enable-css-custom-properties` on, which only the service's `disable()` turns off, and takes the other flags from `@carbon/feature-flags`' global scope, so ones set there before it's first used apply too. Some flags change Carbon's styles too, and `@carbon/styles/css/styles.css` has them compiled in at their defaults: for those, build Carbon's styles from its Sass with the same flags (with the prebuilt stylesheet, `enable-v12-release` leaves ProgressBar's bar empty and the select-all divider of MultiSelect and FilterableMultiSelect unstyled), as [`@carbon/feature-flags`' README](https://github.com/carbon-design-system/carbon/tree/main/packages/feature-flags#readme) shows.

## Translations

The components' text is Carbon's English until you translate it. As in Carbon React, a component's `@translateWithId` and text arguments change it for that component. The `carbon.i18n` service changes it for the whole app: configure it in the application route with your app's locale and a function that translates Carbon's messages, such as ember-intl's:

```ts
import Route from '@ember/routing/route';
import { service } from '@ember/service';

import type I18nService from 'carbon-components-ember/services/i18n';
import type { IntlService } from 'ember-intl';

export default class ApplicationRoute extends Route {
  @service('carbon.i18n') declare carbonI18n: I18nService;
  @service declare intl: IntlService;

  beforeModel() {
    this.carbonI18n.configure({
      locale: () => this.intl.primaryLocale,
      translate: (id, values) =>
        this.intl.exists(id) ? this.intl.t(id, values) : undefined,
    });
  }
}
```

`translate` gets each message's id, such as `carbon.number-input.increment.number`, its values, such as a counter's `count`, and its English text. A text argument's default is a message too, named after the component and the argument, such as `carbon.modal.close-button-label`; an argument the caller passes still wins. Text that isn't an argument is named after what it is, such as `carbon.tab-list.scroll-left`. AI Chat's ids start with `carbon.ai-chat`, as `carbon.ai-chat.feedback.title` does. Returning `undefined` keeps the English, and returning the English pseudo-localized shows what isn't translatable yet. `carbon-components-ember/translations/en.json` lists every message with its English as an ICU message and a description, in formatjs's extracted format, to translate from. The components call both functions as they render, so they follow a change of locale. DatePicker's calendar and the order MultiSelect, FilterableMultiSelect, DataTable and AI Chat's Table sort in follow the locale too, unless their `@locale` sets one.

## Versioning

Releases follow [semver](https://semver.org), and [Carbon's guide](https://github.com/carbon-design-system/carbon/blob/main/docs/guides/versioning.md) says which change is which. The public API is the entry points above, each component's, icon's and service's own module, and `carbon-components-ember/modifiers/copy-to-clipboard`. A path with a part that starts with a dash, such as `components/-private`, is private and can change in any release. So can everything else in the package, which apps can't import.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). [AGENTS.md](AGENTS.md) holds the conventions the codebase follows, for people and AI agents alike.

## License

[Apache License 2.0](LICENSE.md).
