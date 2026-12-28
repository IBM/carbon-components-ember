/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Component from '@glimmer/component';
import './tool-call-data.scss';
import { textDefaults } from '../../utils/translator.ts';

export interface ToolCallDataSignature {
  Element: HTMLDivElement;
  Args: {
    /** Plain text name of the tool. */
    toolName?: string;
    /**
     * Labels the step's input.
     * @default 'Input'
     */
    inputLabelText?: string;
    /**
     * Labels the step's output.
     * @default 'Output'
     */
    outputLabelText?: string;
    /**
     * Labels the tool's name.
     * @default 'Tool'
     */
    toolLabelText?: string;
  };
  Blocks: {
    /** What the tool call is for. */
    description: [];
    /** What the tool was called with. */
    input: [];
    /** What the tool returned. */
    output: [];
  };
}

/**
 * A tool call's details, for the body of a `ChainOfThought` step: what it's
 * for, the tool's name, and its input and output. Renders nothing inside
 * without any of them.
 *
 * Ember port of `@carbon/ai-chat-components`' `cds-aichat-tool-call-data`.
 * Without a `toolName`, upstream renders nothing, as its slots only exist
 * once it has content; this port shows the blocks it's given.
 */
export default class ToolCallData extends Component<ToolCallDataSignature> {
  defaultText = textDefaults(this, 'ai-chat.tool-call-data', {
    'input-label-text': 'Input',
    'output-label-text': 'Output',
    'tool-label-text': 'Tool',
  });

  get inputLabelText() {
    return this.args.inputLabelText ?? this.defaultText('input-label-text');
  }

  get outputLabelText() {
    return this.args.outputLabelText ?? this.defaultText('output-label-text');
  }

  get toolLabelText() {
    return this.args.toolLabelText ?? this.defaultText('tool-label-text');
  }

  <template>
    <div class="cds-aichat-tool-call-data" ...attributes>
      {{#if
        (or
          @toolName
          (has-block "description")
          (has-block "input")
          (has-block "output")
        )
      }}
        <div
          class="cds-aichat-tool-call-data__section cds-aichat-tool-call-data__description"
          hidden={{unless (has-block "description") true}}
        >
          {{~yield to="description"~}}
        </div>
        {{#if @toolName}}
          <div
            class="cds-aichat-tool-call-data__section cds-aichat-tool-call-data__tool-name"
          >
            <div class="cds-aichat-tool-call-data__label">
              {{~this.toolLabelText~}}
            </div>
            {{~@toolName~}}
          </div>
        {{/if}}
        <div
          class="cds-aichat-tool-call-data__section cds-aichat-tool-call-data__input"
          hidden={{unless (has-block "input") true}}
        >
          <div class="cds-aichat-tool-call-data__label">
            {{~this.inputLabelText~}}
          </div>
          {{~yield to="input"~}}
        </div>
        <div
          class="cds-aichat-tool-call-data__section cds-aichat-tool-call-data__output"
          hidden={{unless (has-block "output") true}}
        >
          <div class="cds-aichat-tool-call-data__label">
            {{~this.outputLabelText~}}
          </div>
          {{~yield to="output"~}}
        </div>
      {{/if}}
    </div>
  </template>
}
