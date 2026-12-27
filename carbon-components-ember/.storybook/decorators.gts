import { RenderStory } from 'ember-storybook';

import FeatureFlags from '../src/components/feature-flags.gts';
import Chemistry from '../src/components/icons/chemistry.ts';
import Layer from '../src/components/layer.gts';
import TextDirection from '../src/components/text-direction.gts';
import { isRightToLeft } from './direction.ts';

import '#storybook/styles/decorators.css';

import type { TOC } from '@ember/component/template-only';
import type { Decorator } from 'ember-storybook';

const rightToLeft = () => 'rtl' as const;

// Every story's, as Carbon React's Storybook has. Right to left, its texts follow
// the toolbar too, and its components render again as that changes, since they
// read the direction when they render.
export const withDirection: Decorator = (Story, context) => {
  // Run here, not by `RenderStory`: Ember tracks what runs as it renders, so a
  // change to any state the story's `render` reads would start it again.
  const story = Story();
  const run = () => story;

  return <template>
    {{~#if (isRightToLeft)~}}
      <TextDirection @getTextDirection={{rightToLeft}}>
        <RenderStory @story={{run}} @args={{context.args}} />
      </TextDirection>
    {{~else~}}
      <RenderStory @story={{run}} @args={{context.args}} />
    {{~/if~}}
  </template>;
};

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

// The same three layers, yielding each one's number, for a story whose ids
// and names must differ per layer, like React's `WithLayer` render prop.
export const WithLayers: TOC<{ Blocks: { default: [layer: number] } }> =
  <template>
    <div class="decorators-story__padded">{{yield 1}}</div>
    <Layer @withBackground={{true}} class="decorators-story__padded">
      {{yield 2}}
      <Layer @withBackground={{true}} class="decorators-story__next-layer">
        {{yield 3}}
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

// Renders the story with the one flag its `featureFlag` parameter names
// turned on, under a note that says so, like Carbon React's Modal and
// ComposedModal Feature Flags stories.
export const withFeatureFlag: Decorator = (Story, context) => <template>
  <div class="decorators-story__annotation">
    <div class="decorators-story__annotation-label cds--type-code-01">
      <Chemistry />
      <span>
        This story is rendered with
        <a
          href="./?path=/docs/getting-started-feature-flags--docs"
          target="_top"
        >{{context.parameters.featureFlag}}</a>
        enabled
      </span>
    </div>
    <div class="decorators-story__annotation-content">
      <FeatureFlags
        @enableDialogElement={{if
          (eq context.parameters.featureFlag "enable-dialog-element")
          true
        }}
        @enableFocusWrapWithoutSentinels={{if
          (eq
            context.parameters.featureFlag "enable-focus-wrap-without-sentinels"
          )
          true
        }}
        @enablePresence={{if
          (eq context.parameters.featureFlag "enable-presence")
          true
        }}
      >
        <RenderStory @story={{Story}} @args={{context.args}} />
      </FeatureFlags>
    </div>
  </div>
</template>;
