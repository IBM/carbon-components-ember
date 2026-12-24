/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

/**
 * What an app builds `PromptLine`'s `@extensions` and reads its documents
 * with, under upstream's names. It's apart from `ai-chat.ts` because it
 * imports Tiptap, which a chat without `@rich` never loads.
 */
export { buildCarbonExtensions } from '../components/ai-chat/-prompt-line/tiptap/build-extensions.ts';
export { carbonAutocomplete } from '../components/ai-chat/-prompt-line/tiptap/carbon-autocomplete.ts';
export {
  carbonCommand,
  carbonMention,
} from '../components/ai-chat/-prompt-line/tiptap/carbon-mention.ts';
export { carbonStarterTrigger } from '../components/ai-chat/-prompt-line/tiptap/carbon-starter-trigger.ts';
export {
  isHostOrigin,
  setHostOriginMeta,
} from '../components/ai-chat/-prompt-line/tiptap/origin-meta.ts';
export {
  getRawText,
  textToDoc,
} from '../components/ai-chat/-prompt-line/text-utils.ts';

export type { BuildCarbonExtensionsConfig } from '../components/ai-chat/-prompt-line/tiptap/build-extensions.ts';
export type {
  AutocompleteConfig,
  BaseSuggestionConfig,
  StartersConfig,
  SuggestionItem,
  SuggestionItemGroup,
  TriggerChangeEventDetail,
  TriggerSuggestionConfig,
} from '../components/ai-chat/-prompt-line/tiptap/types.ts';
