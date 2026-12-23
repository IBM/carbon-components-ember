/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import { DOMUtils } from '@carbon/charts';
import { observeResize } from '../../../utils/resize-observer.ts';

import type { Chart } from '@carbon/charts';

type ChartArgs = ConstructorParameters<typeof Chart>;

/**
 * Creates a chart whose `destroy()` also stops what its `DOMUtils` starts.
 * `@carbon/charts` leaves its `fullscreenchange` listener and ResizeObserver
 * running, which keep every removed chart and its data in memory.
 * https://github.com/carbon-design-system/carbon-charts/pull/2140
 */
export function createChart(
  ChartClass: typeof Chart,
  ...args: ChartArgs
): Chart {
  const teardowns: (() => void)[] = [];

  // Its constructor calls these, before it could have fields of its own.
  class StoppableDOMUtils extends DOMUtils {
    override handleFullscreenChange() {
      const toggle = () =>
        (this.getHolder() as HTMLElement).classList.toggle('fullscreen');

      document.addEventListener('fullscreenchange', toggle);
      teardowns.push(() =>
        document.removeEventListener('fullscreenchange', toggle),
      );
    }

    override addResizeListener() {
      const holder = this.getHolder() as HTMLElement;
      let { clientWidth: width, clientHeight: height } = holder;

      teardowns.push(
        observeResize(holder, () => {
          const { clientWidth, clientHeight } = holder;

          if (
            Math.abs(width - clientWidth) > 1 ||
            Math.abs(height - clientHeight) > 1
          ) {
            width = clientWidth;
            height = clientHeight;
            this.services.events?.dispatchEvent('chart-resize');
          }
        }),
      );
    }
  }

  /* eslint-disable ember/classic-decorator-hooks -- the chart's, not Ember's */
  class StoppableChart extends ChartClass {
    override init(...initArgs: ChartArgs) {
      (this.services as Record<string, unknown>)['domUtils'] =
        StoppableDOMUtils;
      super.init(...initArgs);
    }

    override destroy() {
      teardowns.splice(0).forEach((teardown) => teardown());
      super.destroy();
    }
  }
  /* eslint-enable ember/classic-decorator-hooks */

  return new StoppableChart(...args);
}
