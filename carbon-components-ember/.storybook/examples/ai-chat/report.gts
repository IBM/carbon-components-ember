import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { guidFor } from '@ember/object/internals';

import Card from '../../../src/components/ai-chat/card.gts';
import CardFooter from '../../../src/components/ai-chat/card-footer.gts';
import Markdown from '../../../src/components/ai-chat/markdown.gts';
import Toolbar from '../../../src/components/ai-chat/toolbar.gts';
import WorkspaceShell from '../../../src/components/ai-chat/workspace-shell.gts';
import WorkspaceShellBody from '../../../src/components/ai-chat/workspace-shell-body.gts';
import Button from '../../../src/components/button.gts';
import Close from '../../../src/components/icons/close.ts';
import Maximize from '../../../src/components/icons/maximize.ts';
import View from '../../../src/components/icons/view.ts';
import Tag from '../../../src/components/tag.gts';

import type { TOC } from '@ember/component/template-only';
import type { Report } from './backend.ts';

/** A report, and whether the team can read it. */
export class ReportDraft {
  report: Report;
  /** The id of its title in the chat, which has the focus as it closes. */
  titleId = `${guidFor(this)}-title`;
  @tracked isPublished = false;

  constructor(report: Report) {
    this.report = report;
  }

  get status() {
    return this.isPublished ? 'Published' : 'Draft';
  }

  focusTitle() {
    document.getElementById(this.titleId)?.focus({ preventScroll: true });
  }
}

const ReportStatus: TOC<{
  Element: HTMLDivElement;
  Args: { draft: ReportDraft };
}> = <template>
  <div role="status" ...attributes>
    <Tag
      @size="sm"
      @type={{if @draft.isPublished "green" "gray"}}
    >{{@draft.status}}</Tag>
  </div>
</template>;

export interface ReportCardSignature {
  Element: HTMLDivElement;
  Args: {
    draft: ReportDraft;
    /** Whether the workspace shows it. */
    isOpen: boolean;
    /** Called when the user asks for all of it. */
    onOpen: (draft: ReportDraft) => void;
  };
}

/** A report in an answer, which opens in the workspace. */
export class ReportCard extends Component<ReportCardSignature> {
  get actions() {
    const { isOpen } = this.args;

    return [
      {
        id: 'open',
        label: isOpen ? 'Viewing' : 'View details',
        kind: 'ghost' as const,
        icon: isOpen ? View : Maximize,
        isViewing: isOpen,
        onClick: this.open,
      },
    ];
  }

  open = () => {
    // The button is disabled while the report is open.
    this.args.draft.focusTitle();
    this.args.onOpen(this.args.draft);
  };

  <template>
    <Card @isFlush={{true}} class="ai-chat-example__card" ...attributes>
      <:body>
        <div class="ai-chat-example__card-body">
          <h3
            id={{@draft.titleId}}
            class="ai-chat-example__card-title"
            tabindex="-1"
          >{{@draft.report.title}}</h3>
          <p class="ai-chat-example__card-text">{{@draft.report.subtitle}}</p>
        </div>
      </:body>
      <:footer><CardFooter @size="md" @actions={{this.actions}} /></:footer>
    </Card>
  </template>
}

export interface ReportWorkspaceSignature {
  Element: HTMLDivElement;
  Args: {
    draft: ReportDraft;
    onClose: () => void;
  };
}

/** All of a report, beside the chat. */
export class ReportWorkspace extends Component<ReportWorkspaceSignature> {
  get toolbarActions() {
    return [
      {
        text: 'Close report',
        icon: Close,
        size: 'md' as const,
        fixed: true,
        onClick: this.args.onClose,
      },
    ];
  }

  toggle = () => {
    const { draft } = this.args;

    draft.isPublished = !draft.isPublished;
  };

  <template>
    <WorkspaceShell ...attributes>
      <:toolbar>
        <Toolbar @titleText="Report" @actions={{this.toolbarActions}} />
      </:toolbar>
      <:header as |Header|>
        <Header
          @titleText={{@draft.report.title}}
          @subTitleText={{@draft.report.subtitle}}
        >
          <:headerDescription>
            <ReportStatus @draft={{@draft}} />
          </:headerDescription>
          <:headerAction>
            <Button
              @kind={{if @draft.isPublished "tertiary" "primary"}}
              @size="md"
              {{on "click" this.toggle}}
            >{{if @draft.isPublished "Withdraw" "Publish"}}</Button>
          </:headerAction>
        </Header>
      </:header>
      <:body>
        <WorkspaceShellBody>
          <Markdown @markdown={{@draft.report.text}} />
        </WorkspaceShellBody>
      </:body>
    </WorkspaceShell>
  </template>
}
