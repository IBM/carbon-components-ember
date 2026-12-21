import type { TOC } from '@ember/component/template-only';

// A caller's icon that draws the `@size` it's given as `data-size`, `none`
// when it gets none.
export const SizeProbe: TOC<{
  Element: SVGSVGElement;
  Args: { size?: number | string; svgClass?: string };
}> = <template>
  <svg
    data-size={{if @size @size "none"}}
    class={{@svgClass}}
    ...attributes
  ></svg>
</template>;
