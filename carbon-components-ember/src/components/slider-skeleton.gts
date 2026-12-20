import Component from '@glimmer/component';
import { LowerHandle, UpperHandle } from './slider/-handles.gts';
import { textDefaults } from '../utils/translator.ts';

export interface SliderSkeletonSignature {
  Args: {
    /** Labels the lower handle's icon. Defaults to "slider handle". */
    ariaLabel?: string;
    /** Labels the upper handle's icon with two handles. Defaults to "upper slider handle". */
    unstable_ariaLabelHandleUpper?: string;
    hideLabel?: boolean;
    twoHandles?: boolean;
  };
  Element: HTMLDivElement;
}

export default class SliderSkeleton extends Component<SliderSkeletonSignature> {
  defaultText = textDefaults(this, 'slider-skeleton', {
    'aria-label': 'slider handle',
    'unstable-aria-label-handle-upper': 'upper slider handle',
  });

  get ariaLabel() {
    return this.args.ariaLabel ?? this.defaultText('aria-label');
  }

  get ariaLabelHandleUpper() {
    return (
      this.args.unstable_ariaLabelHandleUpper ??
      this.defaultText('unstable-aria-label-handle-upper')
    );
  }

  <template>
    <div class="cds--form-item" ...attributes>
      {{#unless @hideLabel}}
        <span class="cds--label cds--skeleton"></span>
      {{/unless}}
      <div
        class="cds--slider-container cds--skeleton
          {{if @twoHandles 'cds--slider-container--two-handles'}}"
      >
        <span class="cds--slider__range-label"></span>
        <div class="cds--slider">
          <div class="cds--slider__track"></div>
          <div class="cds--slider__filled-track"></div>
          <div
            class="cds--slider__thumb-wrapper
              {{if @twoHandles 'cds--slider__thumb-wrapper--lower'}}"
          >
            <div
              class="cds--slider__thumb
                {{if @twoHandles 'cds--slider__thumb--lower'}}"
            >
              {{~#if @twoHandles~}}
                <LowerHandle aria-label={{this.ariaLabel}} />
              {{~/if~}}
            </div>
          </div>
          {{#if @twoHandles}}
            <div
              class="cds--slider__thumb-wrapper cds--slider__thumb-wrapper--upper"
            >
              <div
                class="cds--slider__thumb cds--slider__thumb--upper"
              ><UpperHandle aria-label={{this.ariaLabelHandleUpper}} /></div>
            </div>
          {{/if}}
        </div>
        <span class="cds--slider__range-label"></span>
      </div>
    </div>
  </template>
}
