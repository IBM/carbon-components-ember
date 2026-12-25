/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { modifier } from 'ember-modifier';
import Button from '../button.gts';
import { afterRender } from '../../utils/after-render.ts';
import { ContextBridge } from '../../utils/context.ts';
import { RenderedValue } from '../../utils/rendered-value.ts';

import type Owner from '@ember/owner';
import type ButtonSet from '../button-set.gts';
import type { ButtonSignature } from '../button.gts';

export interface ButtonSetButtonSignature {
  Element: ButtonSignature['Element'];
  Args: ButtonSignature['Args'] & {
    /** The set it's in. */
    set: ButtonSet;
  };
  Blocks: ButtonSignature['Blocks'];
}

/**
 * A Button in a ButtonSet. In a fluid set it renders in the set's inner
 * element, which sorts it by kind.
 */
export default class ButtonSetButton extends Component<ButtonSetButtonSignature> {
  // What it renders in a fluid set: the button, or an icon-only button's
  // tooltip. The set sorts the buttons by it, and moves their `nodes`.
  @tracked node?: Element;
  kind = new RenderedValue<ButtonSignature['Args']['kind']>();
  // Where the caller wrote it: buttons of a kind keep that order. There's
  // no document to make it in on the server, where a fluid set renders none.
  readonly marker = globalThis.document?.createComment('');
  // In a fluid set, what it renders is in the set's inner element.
  readonly bridge = new ContextBridge(this.marker);

  constructor(owner: Owner, args: ButtonSetButtonSignature['Args']) {
    super(owner, args);
    afterRender(this, () => {
      this.args.set.register(this);
      registerDestructor(this, () => this.args.set.unregister(this));
    });
  }

  // Where a fluid set sorts it. Until the set has it, and on the server, the
  // button renders where it's written.
  get inner() {
    return this.args.set.fluid ? this.args.set.fluidInner : undefined;
  }

  // What it renders in a fluid set, which the set moves together: Glimmer
  // removes a block from its first node to its last.
  get nodes(): Node[] {
    const { first, last } = this.bridge;
    const nodes: Node[] = [];

    for (
      let node: Node | null | undefined = first;
      node;
      node = node.nextSibling
    ) {
      nodes.push(node);

      if (node === last) {
        break;
      }
    }

    return nodes;
  }

  captureNode = modifier((element: Element, [inner]: [Element]) => {
    let node = element;

    while (node.parentElement && node.parentElement !== inner) {
      node = node.parentElement;
    }

    return afterRender(this, () => (this.node = node));
  });

  <template>
    {{#let
      (component
        Button
        as=@as
        autoAlign=@autoAlign
        badgeCount=@badgeCount
        dangerDescription=@dangerDescription
        disabled=@disabled
        externalRoute=@externalRoute
        hasIconOnly=@hasIconOnly
        href=@href
        iconDescription=@iconDescription
        isExpressive=@isExpressive
        isSelected=@isSelected
        kind=@kind
        models=@models
        query=@query
        renderIcon=@renderIcon
        route=@route
        size=@size
        tooltipAlignment=@tooltipAlignment
        tooltipDropShadow=@tooltipDropShadow
        tooltipHighContrast=@tooltipHighContrast
        tooltipPosition=@tooltipPosition
      )
      as |SetButton|
    ~}}
      {{~#if this.inner~}}
        {{~this.marker~}}
        {{~#in-element this.inner insertBefore=null~}}
          {{~(this.bridge.start)~}}
          <SetButton
            ...attributes
            {{this.captureNode this.inner}}
            {{this.kind.follow @kind}}
          >{{yield}}</SetButton>
          {{~(this.bridge.end)~}}
        {{~/in-element~}}
      {{~else~}}
        <SetButton ...attributes>{{yield}}</SetButton>
      {{~/if~}}
    {{~/let}}
  </template>
}
