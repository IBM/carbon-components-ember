// The "Open in StackBlitz" button of the stories on docs pages. The Vite plugin
// in scripts/stackblitz calls `addStackBlitz` at the end of each stories file.

import type { Parameters } from 'storybook/internal/types';

type Files = Record<string, string>;

interface Project {
  title: string;
  files: Files;
}

/** The files every project has, and the projects of a stories file by story. */
type Load = () => Promise<
  [app: { default: Files }, projects: { default: Record<string, Project> }]
>;

const MAIN = 'app/templates/application.gts';

// This Storybook, which has the package that its projects install. StackBlitz
// can't reach one that runs locally, so main's stands in for it.
function storybookUrl() {
  const { protocol, href } = window.location;

  return protocol === 'https:'
    ? new URL('.', href).href
    : 'https://ibm.github.io/carbon-components-ember/versions/main/';
}

function input(name: string, value: string) {
  const element = document.createElement('input');

  element.type = 'hidden';
  element.name = name;
  element.value = value;

  return element;
}

/**
 * Posts a project to the tab named `target`, with StackBlitz's POST API
 * (https://developer.stackblitz.com/platform/api/post-api). Its SDK opens the
 * tab itself, which a browser blocks once the click is over.
 */
function post({ title, files }: Project, target: string) {
  const form = document.createElement('form');

  form.method = 'POST';
  form.action = `https://stackblitz.com/run?file=${encodeURIComponent(MAIN)}`;
  form.target = target;
  form.hidden = true;
  form.append(
    input('project[title]', title),
    input('project[template]', 'node'),
    ...Object.entries(files).map(([file, contents]) =>
      input(
        `project[files][${file}]`,
        contents.replaceAll('%STORYBOOK%', storybookUrl()),
      ),
    ),
  );

  document.body.append(form);
  form.submit();
  form.remove();
}

let opened = 0;

async function open(name: string, load: Load) {
  opened += 1;

  // Opened now, while the click lets it, and filled once the project loads.
  const target = `stackblitz-${Date.now()}-${opened}`;
  const tab = window.open('', target);

  if (tab) {
    // As `rel="noopener"`: StackBlitz gets no hold of this page.
    tab.opener = null;
    tab.document.title = 'Opening StackBlitz…';
    tab.document.body.textContent = 'Opening StackBlitz…';
  }

  try {
    const [app, { default: projects }] = await load();
    const project = projects[name]!;

    post({ ...project, files: { ...app.default, ...project.files } }, target);
  } catch (error) {
    tab?.close();
    throw error;
  }
}

/** Adds the button to the stories, by export name. */
export function addStackBlitz(
  stories: Record<string, { input: { parameters?: Parameters } }>,
  load: Load,
) {
  for (const [name, { input: story }] of Object.entries(stories)) {
    const docs = story.parameters?.['docs'] as
      { canvas?: { additionalActions?: object[] } } | undefined;

    story.parameters = {
      ...story.parameters,
      docs: {
        ...docs,
        canvas: {
          ...docs?.canvas,
          additionalActions: [
            ...(docs?.canvas?.additionalActions ?? []),
            {
              title: 'Open in StackBlitz',
              onClick: () => void open(name, load),
            },
          ],
        },
      },
    };
  }
}
