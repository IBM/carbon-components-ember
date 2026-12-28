/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import Button from '../button.gts';
import Close from '../icons/close.ts';
import RecentlyViewed from '../icons/recently-viewed.ts';

import type { TOC } from '@ember/component/template-only';
import type SessionShell from './session-shell.gts';

export interface SessionShellActionsSignature {
  Args: {
    shell: SessionShell;
    hasHistory: boolean;
  };
}

/** The buttons `SessionShell` puts at the end of its header. */
const SessionShellActions: TOC<SessionShellActionsSignature> = <template>
  {{! Only ChatHeader renders these, and passes them no attributes. }}
  {{! eslint-disable ember/template-require-splattributes }}
  {{~#if @hasHistory~}}
    <Button
      @kind="ghost"
      @hasIconOnly={{true}}
      @autoAlign={{true}}
      @tooltipPosition="bottom"
      @size="md"
      @iconDescription={{@shell.defaultText "chat-history"}}
      class="cds-aichat-session-shell__history-button"
      {{on "click" @shell.session.toggleHistory}}
    >
      <RecentlyViewed @size={{16}} />
    </Button>
  {{~/if~}}
  <Button
    @kind="ghost"
    @hasIconOnly={{true}}
    @autoAlign={{true}}
    @tooltipPosition="bottom"
    @size="md"
    @iconDescription={{@shell.defaultText "close-chat"}}
    class="cds-aichat-session-shell__close-button"
    {{on "click" @shell.close}}
  >
    <Close @size={{16}} />
  </Button>
</template>;

export default SessionShellActions;
