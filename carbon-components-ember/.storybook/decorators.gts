import { RenderStory } from 'ember-storybook';

import FeatureFlags from '../src/components/feature-flags.gts';
import Chemistry from '../src/components/icons/chemistry.ts';
import Layer from '../src/components/layer.gts';

import '#storybook/styles/decorators.css';

import type { Decorator } from 'ember-storybook';

// Renders the story on the background and on two nested layers, like
// Carbon React's `WithLayer` story template.
export const withLayer: Decorator = (Story, context) => <template>
  <div class="decorators-story__padded">
    <RenderStory @story={{Story}} @args={{context.args}} />
  </div>
  <Layer @withBackground={{true}} class="decorators-story__padded">
    <RenderStory @story={{Story}} @args={{context.args}} />
    <Layer @withBackground={{true}} class="decorators-story__next-layer">
      <RenderStory @story={{Story}} @args={{context.args}} />
    </Layer>
  </Layer>
</template>;

// Renders the story with every flag `FeatureFlags` takes turned on, under a
// note that says so, like Carbon React's `WithFeatureFlags` story template.
export const withFeatureFlags: Decorator = (Story, context) => <template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >all available feature flags</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableV12Release={{true}}
        @enableTreeviewControllable={{true}}
        @enableDialogElement={{true}}
        @enableEnhancedFileUploader={{true}}
        @enablePresence={{true}}
      >
        <RenderStory @story={{Story}} @args={{context.args}} />
      </FeatureFlags>
    </div>
  </div>
</template>;
