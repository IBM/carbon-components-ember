# UI Shell/SideNav

The UI Shell's `SideNav` is the application's side navigation, in the `Header` or beside it, built from Carbon React's parts, each imported from `carbon-components-ember/components`. It yields `SideNavItems`, which yields `SideNavLink` and `SideNavMenu`: they follow whether the side nav is open, and leave the tab order while it's closed, except from the `lg` breakpoint up, where a persistent side nav shows without being expanded. A `SideNavMenu` yields its `SideNavMenuItem`. `SideNavDivider`, `SideNavItem` and `HeaderSideNavItems` (the header's links, for small screens) go in `SideNavItems` too. `SideNavHeader`, `SideNavDetails`, `SideNavSwitcher` and `SideNavFooter` are exported as in Carbon React, but Carbon's stylesheet no longer styles them.

`@isFixedNav` keeps it beside the content, `@isRail` shows only its icons until the pointer or focus opens it, and `@large` makes an item taller. Links take `@href`, or one of the app's routes with `@route` (plus `@models` and `@query`), which marks the link to the current route as current, and the menu holding it while it's closed; `@as` renders another element, such as a `button`.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/ui-shell/side-nav.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/UI-shell-header/usage) | [Accessibility](https://www.carbondesignsystem.com/components/UI-shell-header/accessibility)

```js
import { SideNav } from 'carbon-components-ember/components';
```

## Arguments

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `@addFocusListeners` | `boolean` | `true` | Closes it when focus leaves it and on Escape, and opens a rail when focus enters it. |
| `@addMouseListeners` | `boolean` | `true` | Opens a rail while the pointer is over it. |
| `@defaultExpanded` | `boolean` | `false` | Whether it starts open, when `@expanded` isn't given. |
| `@enterDelayMs` | `number` | `100` | How long, in milliseconds, it waits to open or close after a focus or pointer change. |
| `@expanded` | `boolean` |  | Whether it's open. When given, it wins over the side nav's own state; follow it with `@onToggle`. |
| `@href` | `string` |  | Where Escape sends the page, such as `#main-content`. |
| `@isChildOfHeader` | `boolean` | `true` | Whether it sits under a `Header`, which shows it at the `lg` breakpoint and up. |
| `@isFixedNav` | `boolean` | `false` | Keeps it in place beside the content, without an overlay. |
| `@isPersistent` | `boolean` | `true` | Keeps it shown from the `lg` breakpoint up; `false` hides it there too until it's opened. |
| `@isRail` | `boolean` |  | Shows only its icons until the pointer or focus opens it. |
| `@onOverlayClick` | `(event: MouseEvent) => void` |  | Called on a click on the overlay behind it, below `lg`. |
| `@onSideNavBlur` | `() => void` |  | Called when focus leaves it while it's open, unless it's fixed. |
| `@onToggle` | `(event: boolean \| KeyboardEvent \| FocusEvent, value: boolean) => void` |  | Called with the event, or `true` for a pointer, and whether it should now be open. |

## Blocks

- default block
  - yields `SideNavItems` (component)

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Fixed Side Nav

```gts
import {
  Header,
  HeaderName,
  SideNav,
  SkipToContent,
} from 'carbon-components-ember/components';
import { StoryContent } from '../fixtures/ui-shell.gts';

<template>
  <div class="fixtures-ui-shell-story__frame">

    <Header aria-label="IBM Platform Name">
      <SkipToContent />
      <HeaderName @href="#" @prefix="IBM">
        [Platform]
      </HeaderName>
    </Header>
    <SideNav
      @isFixedNav={{true}}
      @expanded={{true}}
      @isChildOfHeader={{false}}
      aria-label="Side navigation"
      as |SideNavItems|
    >
      <SideNavItems as |SideNavLink SideNavMenu|>
        <SideNavMenu @title="L0 menu" as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavMenu @title="L0 menu" @isActive={{true}} as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem
            @ariaCurrent="page"
            @href="https://www.carbondesignsystem.com/"
          >
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavMenu @title="L0 menu" as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavLink @href="https://www.carbondesignsystem.com/">
          L0 link
        </SideNavLink>
        <SideNavLink @href="https://www.carbondesignsystem.com/">
          L0 link
        </SideNavLink>
      </SideNavItems>
    </SideNav>
    <StoryContent @useResponsiveOffset={{false}} />

  </div>
</template>

// app/fixtures/ui-shell.gts
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { Button, Content, Modal } from 'carbon-components-ember/components';

interface StoryContentSignature {
  Args: {
    /** Leaves room on the left for a side nav from `lg`. Defaults to `true`. */
    useResponsiveOffset?: boolean;
  };
}

export class StoryContent extends Component<StoryContentSignature> {
  @tracked open = false;

  get offset() {
    return this.args.useResponsiveOffset !== false;
  }

  openModal = () => (this.open = true);
  closeModal = () => (this.open = false);

  <template>
    <Content
      id="main-content"
      class="fixtures-ui-shell-story__content
        {{if this.offset 'fixtures-ui-shell-story__content--offset'}}"
    >
      <h2 class="fixtures-ui-shell-story__heading">Purpose and function</h2>
      <p>
        The shell is perhaps the most crucial piece of any UI built with
        <a href="https://www.carbondesignsystem.com/">Carbon</a>. It contains
        the shared navigation framework for the entire design system and ties
        the products in IBM’s portfolio together in a cohesive and elegant way.
        The shell is the home of the topmost navigation, where users can quickly
        and dependably gain their bearings and move between pages.
      </p>
      <h2 class="fixtures-ui-shell-story__heading">Header responsive behavior</h2>
      <p>
        As a header scales down to fit smaller screen sizes, headers with
        persistent side nav menus should have the side nav collapse into
        “hamburger” menu. See the example to better understand responsive
        behavior of the header.
      </p>
      <h2 class="fixtures-ui-shell-story__heading">Secondary navigation</h2>
      <p>
        The side-nav contains secondary navigation and fits below the header. It
        can be configured to be either fixed-width or flexible, with only one
        level of nested items allowed. Both links and category lists can be used
        in the side-nav and may be mixed together.
      </p>
      <Button {{on "click" this.openModal}}>Launch modal</Button>
      <Modal
        @modalHeading="Add a custom domain"
        @modalLabel="Account resources"
        @primaryButtonText="Add"
        @secondaryButtonText="Cancel"
        @open={{this.open}}
        @onRequestClose={{this.closeModal}}
      >
        <p class="fixtures-ui-shell-story__modal-text">
          Custom domains direct requests for your apps in this Cloud Foundry
          organization to a URL that you own. A custom domain can be a shared
          domain, a shared subdomain, or a shared domain and host.
        </p>
      </Modal>
    </Content>
  </template>
}
```

### Fixed Side Nav with Icons

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import {
  Header,
  HeaderName,
  SideNav,
  SkipToContent,
} from 'carbon-components-ember/components';
import Fade from 'carbon-components-ember/components/icons/fade';
import { StoryContent } from '../fixtures/ui-shell.gts';

<template>
  <div class="fixtures-ui-shell-story__frame">

    <Header aria-label="IBM Platform Name">
      <SkipToContent />
      <HeaderName @href="#" @prefix="IBM">
        [Platform]
      </HeaderName>
    </Header>
    <SideNav
      @isFixedNav={{true}}
      @expanded={{true}}
      @isChildOfHeader={{false}}
      aria-label="Side navigation"
      as |SideNavItems|
    >
      <SideNavItems as |SideNavLink SideNavMenu|>
        <SideNavMenu
          @renderIcon={{Fade}}
          @title="Category title"
          as |SideNavMenuItem|
        >
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavMenu
          @renderIcon={{Fade}}
          @title="Category title"
          @isActive={{true}}
          as |SideNavMenuItem|
        >
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
          <SideNavMenuItem
            @ariaCurrent="page"
            @href="https://www.carbondesignsystem.com/"
          >
            Link
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavMenu
          @renderIcon={{Fade}}
          @title="Category title"
          as |SideNavMenuItem|
        >
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Link
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavLink
          @renderIcon={{Fade}}
          @href="https://www.carbondesignsystem.com/"
        >
          Link
        </SideNavLink>
        <SideNavLink
          @renderIcon={{Fade}}
          @href="https://www.carbondesignsystem.com/"
        >
          Link
        </SideNavLink>
      </SideNavItems>
    </SideNav>
    <StoryContent @useResponsiveOffset={{false}} />

  </div>
</template>
```

### Fixed Side Nav with Divider

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import {
  Header,
  HeaderName,
  SideNav,
  SideNavDivider,
  SkipToContent,
} from 'carbon-components-ember/components';
import { StoryContent } from '../fixtures/ui-shell.gts';

<template>
  <div class="fixtures-ui-shell-story__frame">

    <Header aria-label="IBM Platform Name">
      <SkipToContent />
      <HeaderName @href="#" @prefix="IBM">
        [Platform]
      </HeaderName>
    </Header>
    <SideNav
      @isFixedNav={{true}}
      @expanded={{true}}
      @isChildOfHeader={{false}}
      aria-label="Side navigation"
      as |SideNavItems|
    >
      <SideNavItems as |SideNavLink SideNavMenu|>
        <SideNavMenu @title="L0 menu" as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavMenu @title="L0 menu" @isActive={{true}} as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem
            @ariaCurrent="page"
            @href="https://www.carbondesignsystem.com/"
          >
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavMenu @title="L0 menu" as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            L0 menu item
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavDivider />
        <SideNavLink @href="https://www.carbondesignsystem.com/">
          L0 link
        </SideNavLink>
        <SideNavLink @href="https://www.carbondesignsystem.com/">
          L0 link
        </SideNavLink>
      </SideNavItems>
    </SideNav>
    <StoryContent @useResponsiveOffset={{false}} />

  </div>
</template>
```

### Fixed Side Nav with Mixed Buttons and Links

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import {
  Header,
  HeaderName,
  SideNav,
  SideNavDivider,
  SkipToContent,
} from 'carbon-components-ember/components';
import { StoryContent } from '../fixtures/ui-shell.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div class="fixtures-ui-shell-story__frame">

    <Header aria-label="IBM Platform Name">
      <SkipToContent />
      <HeaderName @href="/" @prefix="IBM">
        [Platform]
      </HeaderName>
    </Header>
    <SideNav
      @isFixedNav={{true}}
      @expanded={{true}}
      @isChildOfHeader={{false}}
      aria-label="Side navigation"
      as |SideNavItems|
    >
      <SideNavItems as |SideNavLink SideNavMenu|>
        <SideNavLink @href="https://www.carbondesignsystem.com/">
          Overview
        </SideNavLink>
        <SideNavLink @as="button" type="button" {{on "click" onAction}}>
          Release notes
        </SideNavLink>
        <SideNavMenu @title="Resources" as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Documentation
          </SideNavMenuItem>
          <SideNavMenuItem @as="button" type="button" {{on "click" onAction}}>
            Version details
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Support
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavDivider />
        <SideNavLink
          @href="https://www.carbondesignsystem.com/"
          @isActive={{true}}
        >
          Settings
        </SideNavLink>
        <SideNavLink @as="button" type="button" {{on "click" onAction}}>
          Send feedback
        </SideNavLink>
      </SideNavItems>
    </SideNav>
    <StoryContent @useResponsiveOffset={{false}} />

  </div>
</template>
```

### Side Nav Rail with Header

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import {
  Header,
  HeaderContainer,
  HeaderGlobalAction,
  HeaderGlobalBar,
  HeaderMenu,
  HeaderMenuButton,
  HeaderMenuItem,
  HeaderName,
  HeaderNavigation,
  HeaderSideNavItems,
  SideNav,
  SkipToContent,
} from 'carbon-components-ember/components';
import Fade from 'carbon-components-ember/components/icons/fade';
import Notification from 'carbon-components-ember/components/icons/notification';
import Search from 'carbon-components-ember/components/icons/search';
import SwitcherIcon from 'carbon-components-ember/components/icons/switcher';
import { StoryContent } from '../fixtures/ui-shell.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div class="fixtures-ui-shell-story__frame">

    <HeaderContainer as |container|>
      <Header aria-label="IBM Platform Name">
        <SkipToContent />
        <HeaderMenuButton
          @ariaLabel={{if container.isSideNavExpanded "Close menu" "Open menu"}}
          @isActive={{container.isSideNavExpanded}}
          aria-expanded={{if container.isSideNavExpanded "true" "false"}}
          {{on "click" container.onClickSideNavExpand}}
        />
        <HeaderName @href="#" @prefix="IBM">
          [Platform]
        </HeaderName>
        <HeaderNavigation aria-label="IBM Platform Name">
          <HeaderMenuItem @href="#">Link 1</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 2</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 3</HeaderMenuItem>
          <HeaderMenu
            @ariaLabel="Link 4"
            @menuLinkName="Link 4"
            as |HeaderMenuItem|
          >
            <HeaderMenuItem @href="#">Sub-link 1</HeaderMenuItem>
            <HeaderMenuItem @href="#">Sub-link 2</HeaderMenuItem>
            <HeaderMenuItem @href="#">Sub-link 3</HeaderMenuItem>
          </HeaderMenu>
        </HeaderNavigation>
        <HeaderGlobalBar>
          <HeaderGlobalAction @ariaLabel="Search" {{on "click" onAction}}>
            <Search @size={{20}} />
          </HeaderGlobalAction>
          <HeaderGlobalAction
            @ariaLabel="Notifications"
            {{on "click" onAction}}
          >
            <Notification @size={{20}} />
          </HeaderGlobalAction>
          <HeaderGlobalAction
            @ariaLabel="App Switcher"
            @tooltipAlignment="end"
            {{on "click" onAction}}
          >
            <SwitcherIcon @size={{20}} />
          </HeaderGlobalAction>
        </HeaderGlobalBar>
        <SideNav
          aria-label="Side navigation"
          @expanded={{container.isSideNavExpanded}}
          @onOverlayClick={{container.onClickSideNavExpand}}
          @href="#main-content"
          @onSideNavBlur={{container.onClickSideNavExpand}}
          @isRail={{true}}
          @isFixedNav={{false}}
          @enterDelayMs={{100}}
          as |SideNavItems|
        >
          <SideNavItems as |SideNavLink SideNavMenu|>
            {{#if container.isSideNavExpanded}}
              <HeaderSideNavItems @hasDivider={{true}}>
                <HeaderMenuItem @href="#">Link 1</HeaderMenuItem>
                <HeaderMenuItem @href="#">Link 2</HeaderMenuItem>
                <HeaderMenuItem @href="#">Link 3</HeaderMenuItem>
                <HeaderMenu
                  @ariaLabel="Link 4"
                  @menuLinkName="Link 4"
                  as |HeaderMenuItem|
                >
                  <HeaderMenuItem @href="#">Sub-link 1</HeaderMenuItem>
                  <HeaderMenuItem @href="#">Sub-link 2</HeaderMenuItem>
                  <HeaderMenuItem @href="#">Sub-link 3</HeaderMenuItem>
                </HeaderMenu>
              </HeaderSideNavItems>
            {{/if}}
            <SideNavMenu
              @renderIcon={{Fade}}
              @title="Category title"
              as |SideNavMenuItem|
            >
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
            </SideNavMenu>
            <SideNavMenu
              @renderIcon={{Fade}}
              @title="Category title"
              as |SideNavMenuItem|
            >
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
              <SideNavMenuItem
                @ariaCurrent="page"
                @href="https://www.carbondesignsystem.com/"
              >
                Link
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
            </SideNavMenu>
            <SideNavMenu
              @renderIcon={{Fade}}
              @title="Category title"
              as |SideNavMenuItem|
            >
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link
              </SideNavMenuItem>
            </SideNavMenu>
            <SideNavLink
              @renderIcon={{Fade}}
              @href="https://www.carbondesignsystem.com/"
            >
              Link
            </SideNavLink>
            <SideNavLink
              @renderIcon={{Fade}}
              @href="https://www.carbondesignsystem.com/"
            >
              Link
            </SideNavLink>
          </SideNavItems>
        </SideNav>
      </Header>
      <StoryContent />
    </HeaderContainer>

  </div>
</template>
```

### Side Nav with Large Side Nav Items

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import {
  Header,
  HeaderName,
  SideNav,
  SkipToContent,
} from 'carbon-components-ember/components';
import Fade from 'carbon-components-ember/components/icons/fade';
import { StoryContent } from '../fixtures/ui-shell.gts';

<template>
  <div class="fixtures-ui-shell-story__frame">

    <Header aria-label="IBM Platform Name">
      <SkipToContent />
      <HeaderName @href="#" @prefix="IBM">
        [Platform]
      </HeaderName>
    </Header>
    <SideNav
      @expanded={{true}}
      @isChildOfHeader={{false}}
      aria-label="Side navigation"
      as |SideNavItems|
    >
      <SideNavItems as |SideNavLink SideNavMenu|>
        <SideNavMenu @title="Large menu" @large={{true}} as |SideNavMenuItem|>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Menu 1
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Menu 2
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Menu 3
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavLink
          @href="https://www.carbondesignsystem.com/"
          @large={{true}}
        >
          Large link
        </SideNavLink>
        <SideNavMenu
          @renderIcon={{Fade}}
          @title="Large menu with icon"
          @large={{true}}
          as |SideNavMenuItem|
        >
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Menu 1
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Menu 2
          </SideNavMenuItem>
          <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
            Menu 3
          </SideNavMenuItem>
        </SideNavMenu>
        <SideNavLink
          @renderIcon={{Fade}}
          @href="https://www.carbondesignsystem.com/"
          @large={{true}}
        >
          Large link with icon
        </SideNavLink>
      </SideNavItems>
    </SideNav>
    <StoryContent />

  </div>
</template>
```
