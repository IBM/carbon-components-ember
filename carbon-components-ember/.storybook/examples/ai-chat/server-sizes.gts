import Component from '@glimmer/component';

import Card from '../../../src/components/ai-chat/card.gts';
import CardFooter from '../../../src/components/ai-chat/card-footer.gts';
import Carousel from '../../../src/components/ai-chat/carousel.gts';

import type { TOC } from '@ember/component/template-only';
import type { ServerSize } from './backend.ts';

// Its places in a drawing of 160 by 64, as tall as the busiest day or a third
// more than the server can do.
const chart = (load: number[]) => {
  const scale = 64 / Math.max(133, ...load);

  return {
    limit: 64 - 100 * scale,
    bars: load.map((percent, index) => ({
      x: index * 24,
      y: 64 - percent * scale,
      height: percent * scale,
      isOver: percent > 100,
    })),
  };
};

const description = (load: number[]) =>
  `Its busiest day would use ${Math.max(...load)}% of it.`;

const LoadChart: TOC<{
  Element: SVGSVGElement;
  Args: { load: number[] };
}> = <template>
  <svg
    viewBox="0 0 160 64"
    role="img"
    aria-label={{description @load}}
    class="ai-chat-example__load"
    ...attributes
  >
    {{#let (chart @load) as |drawing|}}
      {{#each drawing.bars key="x" as |bar|}}
        <rect
          x={{bar.x}}
          y={{bar.y}}
          width="16"
          height={{bar.height}}
          class={{if bar.isOver "ai-chat-example__load-over"}}
        />
      {{/each}}
      <line x1="0" x2="160" y1={{drawing.limit}} y2={{drawing.limit}} />
    {{/let}}
  </svg>
</template>;

export interface ServerSizesSignature {
  Element: HTMLDivElement;
  Args: {
    sizes: ServerSize[];
    /** Called with the size the user chooses. */
    onChoose: (size: ServerSize) => void;
  };
}

/** Cards to choose from, one at a time. */
export default class ServerSizes extends Component<ServerSizesSignature> {
  actions = (size: ServerSize) => [
    {
      id: size.name,
      label: `Choose ${size.name}`,
      kind: 'primary' as const,
      onClick: () => this.args.onChoose(size),
    },
  ];

  <template>
    <Carousel
      @previousBtnText="Previous size"
      @nextBtnText="Next size"
      class="ai-chat-example__card"
      ...attributes
    >
      {{#each @sizes key="name" as |size|}}
        <Card @isFlush={{true}}>
          <:media><LoadChart @load={{size.load}} /></:media>
          <:body>
            <div class="ai-chat-example__card-body">
              <h3 class="ai-chat-example__card-title">{{size.name}}</h3>
              <p class="ai-chat-example__card-text">{{size.text}}
                {{description size.load}}</p>
            </div>
          </:body>
          <:footer>
            <CardFooter @size="md" @actions={{this.actions size}} />
          </:footer>
        </Card>
      {{/each}}
    </Carousel>
  </template>
}
