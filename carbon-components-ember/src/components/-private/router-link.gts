/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { getOwner } from '@ember/owner';
import { getEngineParent } from '@ember/engine';
import { LinkTo } from '@ember/routing';

import type EngineInstance from '@ember/engine/instance';
import type Owner from '@ember/owner';
import type RouterService from '@ember/routing/router-service';

/** The arguments that link a component to one of the app's routes. */
export interface RouteArgs {
  /**
   * Links to this route through the Ember router, in place of `@href`, as
   * Ember's `LinkTo`: the link navigates without reloading the page.
   */
  route?: string;
  /**
   * Links out of an ember-engines engine to one of its `externalRoutes`, by
   * the name the engine gives it, as ember-engines' `LinkToExternal`.
   * Outside an engine it's a route of the app.
   */
  externalRoute?: string;
  /** The models for the route's dynamic segments, in order. */
  models?: unknown[];
  /** Query params for the route. */
  query?: Record<string, unknown>;
}

export interface RouterLinkSignature {
  Element: HTMLAnchorElement;
  Args: RouteArgs & {
    href?: string;
    /**
     * The class of the current link, in place of LinkTo's `active`: a link
     * to the current route, or one given `@isActive`.
     */
    activeClass?: string;
    /** The `aria-current` of the current link. */
    ariaCurrent?: string;
    /** Makes it the current link, whatever the route. */
    isActive?: boolean;
    /**
     * Only the route itself is current, not while one of its child routes
     * is.
     */
    exact?: boolean;
  };
  Blocks: {
    default: [];
  };
}

// What ember-engines adds to an engine instance, which we don't depend on.
interface EngineOwner {
  mountPoint?: string;
  _getExternalRoute?: (name: string) => string;
}

// LinkTo asserts that @models is an array whenever it's passed.
const NO_MODELS: unknown[] = [];

// The service LinkTo links with, which engines share with the app. Unlike
// `service:router`, it takes query params by the names the route's controller
// gives them, as `@query` does, whatever they're called in the URL.
interface RoutingService {
  currentState: object | null | undefined;
  generateURL(
    route: string,
    models: unknown[],
    query: object,
  ): string | undefined;
  transitionTo(route: string, models: unknown[], query: object): unknown;
  isActiveForRoute(
    models: unknown[],
    query: object,
    route: string,
    state: object,
  ): boolean;
}

const routingService = (owner: object) =>
  (owner as Owner).lookup('service:-routing') as unknown as RoutingService;

// The application's router, which takes full route names, also from an
// engine, where `service:router` may not exist or may name its routes
// relative to the engine.
function rootRouter(owner: object): RouterService {
  let root = owner as EngineInstance;

  for (let parent = getEngineParent(root); parent;) {
    root = parent;
    parent = getEngineParent(root);
  }

  return root.lookup('service:router');
}

// The full name of the route linked to: an engine's own routes sit under
// its mount point, as LinkTo names them, and its external ones map to the
// app's.
function fullRouteName(owner: object, { route, externalRoute }: RouteArgs) {
  const engine = owner as EngineOwner;
  const { mountPoint, _getExternalRoute } = engine;

  if (externalRoute) {
    return mountPoint && _getExternalRoute
      ? _getExternalRoute.call(engine, externalRoute)
      : externalRoute;
  }

  if (!route || !mountPoint) {
    return route;
  }

  return route === 'application' ? mountPoint : `${mountPoint}.${route}`;
}

// As LinkTo, a link whose models haven't loaded yet goes nowhere.
function isLoading({ models = NO_MODELS }: RouteArgs) {
  return models.some((model) => model == null);
}

/**
 * Whether these arguments link to the current route, as `RouterLink` marks
 * its link, for a component that marks something else with it.
 */
export function isCurrentRoute(
  owner: object,
  args: RouteArgs & { exact?: boolean },
): boolean {
  const name = fullRouteName(owner, args);

  if (!name || isLoading(args)) {
    return false;
  }

  const router = rootRouter(owner);
  const { currentRouteName } = router;

  if (
    args.exact &&
    currentRouteName !== name &&
    currentRouteName !== `${name}.index`
  ) {
    return false;
  }

  // As in LinkTo, the state changes once a transition is done, so while the
  // next route loads the link to this one stays current.
  const { models = NO_MODELS, query = {} } = args;
  const routing = routingService(owner);
  const { currentState } = routing;

  return (
    !!currentState &&
    routing.isActiveForRoute(models, query, name, currentState)
  );
}

/**
 * The `<a>` of a link-like component: Ember's `LinkTo` given `@route`, which
 * navigates with the router and marks a link to the current route `active`;
 * a link through the app's router given `@externalRoute`; else a plain link
 * to `@href`. Given `@activeClass` or `@ariaCurrent`, it marks the current
 * link with them instead.
 */
export default class RouterLink extends Component<RouterLinkSignature> {
  @tracked isCancelled = false;

  get routing() {
    return routingService(getOwner(this)!);
  }

  get routeName() {
    return fullRouteName(getOwner(this)!, this.args);
  }

  get isLoading() {
    return isLoading(this.args);
  }

  get externalHref() {
    if (this.isLoading) {
      return '#';
    }

    // Reading the URL recomputes the href on navigation, as LinkTo's does: a
    // dynamic segment without a model takes the current route's.
    void rootRouter(getOwner(this)!).currentURL;

    const { models = NO_MODELS, query = {} } = this.args;

    return this.routing.generateURL(this.routeName!, models, query);
  }

  get isCurrent() {
    return isCurrentRoute(getOwner(this)!, this.args);
  }

  get isActive() {
    if (this.args.isActive) {
      return true;
    }

    if (!(this.args.activeClass || this.args.ariaCurrent)) {
      return false;
    }

    return this.isCurrent;
  }

  // As LinkTo, an external link is `active` unless given `@activeClass`, and
  // `loading` while its models load.
  get externalClass() {
    if (this.isLoading) {
      return 'loading';
    }

    if (!(this.args.isActive || this.isCurrent)) {
      return undefined;
    }

    return this.args.activeClass ?? 'active';
  }

  // As LinkTo: a plain left click navigates; one with a modifier key, or on
  // a link that opens elsewhere, is the browser's.
  navigate = (event: MouseEvent) => {
    if (event.defaultPrevented) {
      return;
    }

    if (this.isLoading) {
      event.preventDefault();

      return;
    }

    if (event.button !== 0) {
      return;
    }

    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) {
      return;
    }

    const target = (event.currentTarget as HTMLAnchorElement).target;

    if (target && target !== '_self') {
      return;
    }

    event.preventDefault();

    const { models = NO_MODELS, query = {} } = this.args;

    this.routing.transitionTo(this.routeName!, models, query);
  };

  // LinkTo navigates even when a click handler called preventDefault(); as in
  // React Router, that cancels it. This runs after the caller's handlers and
  // before LinkTo's own, which does nothing while it's `@disabled`.
  cancelIfPrevented = (event: MouseEvent) => {
    if (this.isCancelled !== event.defaultPrevented) {
      this.isCancelled = event.defaultPrevented;
    }
  };

  <template>
    {{#if @externalRoute~}}
      <a
        href={{this.externalHref}}
        class={{this.externalClass}}
        aria-current={{if this.isActive @ariaCurrent}}
        ...attributes
        {{on "click" this.navigate}}
      >{{yield}}</a>
    {{~else if @route~}}
      <LinkTo
        @route={{@route}}
        @models={{if @models @models NO_MODELS}}
        @query={{@query}}
        @activeClass={{if (eq @activeClass undefined) undefined ""}}
        @disabled={{this.isCancelled}}
        {{! @glint-expect-error: its type leaves this argument out }}
        @disabledClass=""
        class={{if this.isActive @activeClass}}
        aria-current={{if this.isActive @ariaCurrent}}
        ...attributes
        {{on "click" this.cancelIfPrevented}}
      >{{yield}}</LinkTo>
    {{else~}}
      <a
        href={{@href}}
        class={{if this.isActive @activeClass}}
        aria-current={{if this.isActive @ariaCurrent}}
        ...attributes
      >{{yield}}</a>
    {{~/if}}
  </template>
}
