import type { TOC } from '@ember/component/template-only';

export interface ListSkeletonSignature {
  Element: HTMLElement;
}

const ListSkeleton: TOC<ListSkeletonSignature> = <template>
  <section class="cds--structured-list cds--skeleton" ...attributes>
    <div class="cds--structured-list-thead">
      <div
        class="cds--structured-list-row cds--structured-list-row--header-row"
      >
        {{! Carbon React's StructuredListSkeleton: Carbon styles these spans as placeholders. }}
        <div class="cds--structured-list-th"><span></span></div>
        <div class="cds--structured-list-th"><span></span></div>
      </div>
    </div>
    <div class="cds--structured-list-tbody">
      <div class="cds--structured-list-row">
        <div
          class="cds--structured-list-td cds--structured-list-content--nowrap"
        >
          <div class="cds--skeleton__text"></div>
        </div>
        <div
          class="cds--structured-list-td cds--structured-list-content--nowrap"
        >
          <div class="cds--skeleton__text"></div>
        </div>
      </div>
    </div>
  </section>
</template>;

export default ListSkeleton;
