# UI Shell/Header

The UI Shell's `Header` is the application's top bar, built from Carbon React's parts, each imported from `carbon-components-ember/components`: `SkipToContent`, a `HeaderMenuButton` that opens the `SideNav` below `lg`, the `HeaderName`, `HeaderNavigation` with `HeaderMenuItem`s and `HeaderMenu`s, a `HeaderGlobalBar` of `HeaderGlobalAction`s, and a `HeaderPanel` they open. `HeaderContainer` yields `isSideNavExpanded` and `onClickSideNavExpand` for the menu button and the side nav, and the page goes in `Content`.

A `HeaderMenu` yields its `HeaderMenuItem`, and a `HeaderPanel` yields a `Switcher`, which yields its `SwitcherItem`. The name and the items link to `@href`, or to one of the app's routes with `@route` (plus `@models` and `@query`), which marks the link to the current route as current, and the menu holding it while it's closed.

[Source code](https://github.com/IBM/carbon-components-ember/blob/main/carbon-components-ember/src/components/ui-shell/header.gts) | [Usage guidelines](https://www.carbondesignsystem.com/components/UI-shell-header/usage) | [Accessibility](https://www.carbondesignsystem.com/components/UI-shell-header/accessibility)

```js
import { Header } from 'carbon-components-ember/components';
```

## Blocks

- default block

## Element

`...attributes` are applied to `HTMLElement`.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### Header with Navigation

```gts
import {
  Header,
  HeaderContainer,
  HeaderMenu,
  HeaderMenuButton,
  HeaderMenuItem,
  HeaderName,
  HeaderNavigation,
  HeaderSideNavItems,
  SideNav,
  SkipToContent,
} from 'carbon-components-ember/components';
import { StoryContent } from '../fixtures/ui-shell.gts';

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
        <HeaderNavigation aria-label="IBM [Platform]">
          <HeaderMenuItem @href="#">Link 1</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 2</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 3</HeaderMenuItem>
          <HeaderMenu
            @ariaLabel="Link 4"
            @menuLinkName="Link 4"
            as |HeaderMenuItem|
          >
            <HeaderMenuItem @href="#">Sub-link 1</HeaderMenuItem>
            <HeaderMenuItem @isActive={{true}} @href="#">Sub-link 2</HeaderMenuItem>
            <HeaderMenuItem @href="#">Sub-link 3</HeaderMenuItem>
          </HeaderMenu>
        </HeaderNavigation>
        <SideNav
          aria-label="Side navigation"
          @expanded={{container.isSideNavExpanded}}
          @isPersistent={{false}}
          @onSideNavBlur={{container.onClickSideNavExpand}}
          as |SideNavItems|
        >
          <SideNavItems>
            <HeaderSideNavItems>
              <HeaderMenuItem @href="#">Link 1</HeaderMenuItem>
              <HeaderMenuItem @href="#">Link 2</HeaderMenuItem>
              <HeaderMenuItem @href="#">Link 3</HeaderMenuItem>
              <HeaderMenu
                @ariaLabel="Link 4"
                @menuLinkName="Link 4"
                as |HeaderMenuItem|
              >
                <HeaderMenuItem @href="#">Sub-link 1</HeaderMenuItem>
                <HeaderMenuItem @isActive={{true}} @href="#">Sub-link 2</HeaderMenuItem>
                <HeaderMenuItem @href="#">Sub-link 3</HeaderMenuItem>
              </HeaderMenu>
            </HeaderSideNavItems>
          </SideNavItems>
        </SideNav>
      </Header>
      <StoryContent />
    </HeaderContainer>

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

### Header with Navigation and Actions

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
        <HeaderNavigation aria-label="IBM [Platform]">
          <HeaderMenuItem @href="#">Link 1</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 2</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 3</HeaderMenuItem>
          <HeaderMenu
            @isActive={{true}}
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
          @isPersistent={{false}}
          @onSideNavBlur={{container.onClickSideNavExpand}}
          as |SideNavItems|
        >
          <SideNavItems>
            <HeaderSideNavItems>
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
          </SideNavItems>
        </SideNav>
      </Header>
      <StoryContent />
    </HeaderContainer>

  </div>
</template>
```

### Header with Navigation, Actions and Side Nav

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
        <HeaderNavigation aria-label="IBM [Platform]">
          <HeaderMenuItem @href="#">Link 1</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 2</HeaderMenuItem>
          <HeaderMenuItem @href="#">Link 3</HeaderMenuItem>
          <HeaderMenu
            @ariaLabel="Link 4"
            @menuLinkName="Link 4"
            as |HeaderMenuItem|
          >
            <HeaderMenuItem @href="#one">Sub-link 1</HeaderMenuItem>
            <HeaderMenuItem @href="#two">Sub-link 2</HeaderMenuItem>
            <HeaderMenuItem @href="#three">Sub-link 3</HeaderMenuItem>
          </HeaderMenu>
        </HeaderNavigation>
        <HeaderGlobalBar>
          <HeaderGlobalAction
            @ariaLabel="Search"
            @tooltipAlignment="start"
            {{on "click" onAction}}
          >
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
          @onSideNavBlur={{container.onClickSideNavExpand}}
          @href="#main-content"
          as |SideNavItems|
        >
          <SideNavItems as |SideNavLink SideNavMenu|>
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
            <SideNavMenu
              @renderIcon={{Fade}}
              @title="Category title"
              @tabIndex={{0}}
              as |SideNavMenuItem|
            >
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 5
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 6
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 7
              </SideNavMenuItem>
            </SideNavMenu>
            <SideNavMenu
              @renderIcon={{Fade}}
              @title="Category title"
              @tabIndex={{0}}
              as |SideNavMenuItem|
            >
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 8
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 9
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 10
              </SideNavMenuItem>
            </SideNavMenu>
            <SideNavMenu
              @renderIcon={{Fade}}
              @title="Category title"
              @isActive={{true}}
              @tabIndex={{0}}
              as |SideNavMenuItem|
            >
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 11
              </SideNavMenuItem>
              <SideNavMenuItem
                @ariaCurrent="page"
                @href="https://www.carbondesignsystem.com/"
              >
                Link 12
              </SideNavMenuItem>
              <SideNavMenuItem @href="https://www.carbondesignsystem.com/">
                Link 13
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

### Header with Side Nav

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import {
  Header,
  HeaderContainer,
  HeaderMenuButton,
  HeaderName,
  SideNav,
  SkipToContent,
} from 'carbon-components-ember/components';
import Fade from 'carbon-components-ember/components/icons/fade';
import { StoryContent } from '../fixtures/ui-shell.gts';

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
        <SideNav
          aria-label="Side navigation"
          @expanded={{container.isSideNavExpanded}}
          @onSideNavBlur={{container.onClickSideNavExpand}}
          @href="#main-content"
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
      </Header>
      <StoryContent />
    </HeaderContainer>

  </div>
</template>
```

### Header with Actions and Right Panel

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import { trackedObject } from '@ember/reactive/collections';
import {
  Header,
  HeaderGlobalAction,
  HeaderGlobalBar,
  HeaderName,
  HeaderPanel,
} from 'carbon-components-ember/components';
import Notification from 'carbon-components-ember/components/icons/notification';
import Search from 'carbon-components-ember/components/icons/search';
import SwitcherIcon from 'carbon-components-ember/components/icons/switcher';
import { StoryContent } from '../fixtures/ui-shell.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

const state = trackedObject({ expanded: false });
const toggle = () => (state.expanded = !state.expanded);
const close = () => (state.expanded = false);

const closeOnEscape = (event: KeyboardEvent) => {
  if (event.key === 'Escape') {
    close();
  }
};

<template>
  <div class="fixtures-ui-shell-story__frame">

    <Header aria-label="IBM Platform Name">
      <HeaderName @href="#" @prefix="IBM">
        [Platform]
      </HeaderName>
      <HeaderGlobalBar>
        <HeaderGlobalAction @ariaLabel="Search" {{on "click" onAction}}>
          <Search @size={{20}} />
        </HeaderGlobalAction>
        <HeaderGlobalAction
          @ariaLabel="Notifications"
          @badgeCount={{4}}
          @isActive={{state.expanded}}
          @tooltipAlignment="center"
          id="notification-button"
          {{on "click" toggle}}
          {{on "blur" close}}
          {{on "keydown" closeOnEscape}}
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
      <HeaderPanel
        @expanded={{state.expanded}}
        @href="#notification-button"
        data-test-header-panel
      />
    </Header>
    <StoryContent />

  </div>
</template>
```

### Header with Actions and Switcher

```gts
// As in an example above: app/fixtures/ui-shell.gts.

import {
  Header,
  HeaderContainer,
  HeaderGlobalAction,
  HeaderGlobalBar,
  HeaderName,
  HeaderPanel,
  SwitcherDivider,
} from 'carbon-components-ember/components';
import Notification from 'carbon-components-ember/components/icons/notification';
import Search from 'carbon-components-ember/components/icons/search';
import SwitcherIcon from 'carbon-components-ember/components/icons/switcher';
import { StoryContent } from '../fixtures/ui-shell.gts';

const onAction = (...values: unknown[]) => console.log('onAction', ...values);

<template>
  <div class="fixtures-ui-shell-story__frame">

    <HeaderContainer as |container|>
      <Header aria-label="IBM Platform Name">
        <HeaderName @href="#" @prefix="IBM">
          [Platform]
        </HeaderName>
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
            @ariaLabel={{if
              container.isSideNavExpanded
              "Close switcher"
              "Open switcher"
            }}
            @isActive={{container.isSideNavExpanded}}
            @tooltipAlignment="end"
            aria-expanded={{if container.isSideNavExpanded "true" "false"}}
            id="switcher-button"
            {{on "click" container.onClickSideNavExpand}}
          >
            <SwitcherIcon @size={{20}} />
          </HeaderGlobalAction>
        </HeaderGlobalBar>
        <HeaderPanel
          @expanded={{container.isSideNavExpanded}}
          @onHeaderPanelFocus={{container.onClickSideNavExpand}}
          @href="#switcher-button"
          as |Switcher|
        >
          <Switcher
            aria-label="Switcher Container"
            @expanded={{container.isSideNavExpanded}}
            as |SwitcherItem|
          >
            <SwitcherItem aria-label="Link 1" @href="#">Link 1</SwitcherItem>
            <SwitcherDivider />
            <SwitcherItem @href="#" aria-label="Link 2">Link 2</SwitcherItem>
            <SwitcherItem @href="#" aria-label="Link 3">Link 3</SwitcherItem>
            <SwitcherItem @href="#" aria-label="Link 4">Link 4</SwitcherItem>
            <SwitcherItem @href="#" aria-label="Link 5">Link 5</SwitcherItem>
            <SwitcherDivider />
            <SwitcherItem @href="#" aria-label="Link 6">Link 6</SwitcherItem>
          </Switcher>
        </HeaderPanel>
      </Header>
      <StoryContent />
    </HeaderContainer>

  </div>
</template>
```
