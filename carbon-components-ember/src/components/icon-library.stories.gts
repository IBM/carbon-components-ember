import { expect, spyOn, waitFor } from 'storybook/test';

import IconLibrary from '#storybook/icon-library/icon-library.gts';
import preview from '#storybook/preview.ts';

import '#storybook/styles/icon-library.css';

// Our counterpart of the library on Carbon's website
// (https://carbondesignsystem.com/elements/icons/library/), which copies
// React's imports. It's a tool rather than an example, so it has no docs page
// and agents, who have the MCP server's `icons-search`, don't get it. The code
// is in .storybook/icon-library/, not the package.
const meta = preview.meta({
  title: 'Elements/Icon library',
  tags: ['!autodocs', '!manifest'],
  parameters: { layout: 'fullscreen', controls: { disable: true } },
});

// Named after its page, so the sidebar shows the page alone.
export const Default = meta.story({
  name: 'Icon library',
  render: () => <template><IconLibrary /></template>,
});

type TestContext = Parameters<Parameters<typeof Default.test>[2]>[0];

const search = async (
  { canvas, userEvent }: TestContext,
  query: string,
  summary: RegExp,
) => {
  await userEvent.type(canvas.getByRole('searchbox'), query);
  await canvas.findByText(summary);
};

const names = (canvasElement: HTMLElement) =>
  [...canvasElement.querySelectorAll('.icon-library-story__name')].map(
    ({ textContent }) => textContent,
  );

Default.test('finds an icon by what it shows', async (context) => {
  const { canvas, canvasElement, userEvent } = context;

  await search(context, 'delete', /^\d+ icons for “delete”$/);
  await expect(names(canvasElement)).toContain('TrashCan');

  await userEvent.clear(canvas.getByRole('searchbox'));
  await canvas.findByRole('heading', { name: 'Actions, Controls' });

  await search(context, 'qwerty', /^No icons for “qwerty”/);
  await expect(names(canvasElement)).toEqual([]);
});

Default.test('copies the import', async (context) => {
  const { canvas, userEvent } = context;
  // Story events are synthetic, which the real Clipboard API refuses.
  const writeText = spyOn(navigator.clipboard, 'writeText').mockResolvedValue();

  await search(context, 'trash can', /for “trash can”$/);
  await userEvent.click(
    canvas.getByRole('button', { name: 'Copy the import of TrashCan' }),
  );

  const copied =
    "import TrashCan from 'carbon-components-ember/components/icons/trash-can';";

  await expect(writeText).toHaveBeenCalledWith(copied);
  await canvas.findByText(`Copied ${copied}`);
  await expect(canvas.getByText('Copied')).toBeVisible();
});

Default.test('says when it can’t copy', async (context) => {
  const { canvas, userEvent } = context;

  spyOn(navigator.clipboard, 'writeText').mockRejectedValue(
    new Error('denied'),
  );
  spyOn(document, 'execCommand').mockReturnValue(false);

  await search(context, 'trash can', /for “trash can”$/);
  await userEvent.click(
    canvas.getByRole('button', { name: 'Copy the import of TrashCan' }),
  );

  await canvas.findByText(/^Couldn’t copy import TrashCan /);
  await expect(canvas.getByText('Couldn’t copy')).toBeVisible();
});

Default.test('says why an icon is deprecated', async (context) => {
  const { canvas, userEvent } = context;

  await search(context, 'twitter', /for “twitter”$/);
  await userEvent.hover(canvas.getByRole('button', { name: 'Deprecated' }));
  await waitFor(() =>
    expect(canvas.getByText(/Replaced with LogoX/)).toBeVisible(),
  );
});

Default.test('downloads the SVG', async (context) => {
  const { canvas, userEvent } = context;
  const links: HTMLAnchorElement[] = [];

  spyOn(HTMLAnchorElement.prototype, 'click').mockImplementation(function (
    this: HTMLAnchorElement,
  ) {
    links.push(this);
  });

  await search(context, 'trash can', /for “trash can”$/);
  await userEvent.click(
    canvas.getByRole('button', { name: 'Download trash-can.svg' }),
  );

  await expect(links.map(({ download }) => download)).toEqual([
    'trash-can.svg',
  ]);
  await expect(decodeURIComponent(links[0]!.href)).toMatch(
    /^data:image\/svg\+xml,<svg [^>]*xmlns="http:\/\/www\.w3\.org\/2000\/svg".*<path/,
  );
});

Default.test(
  'shows one category, or all of them as it scrolls',
  async (context) => {
    const { canvas, canvasElement, userEvent } = context;
    const headings = () =>
      canvas.getAllByRole('heading', { level: 2 }).map((h) => h.textContent);
    const results = canvasElement.querySelector(
      '.icon-library-story__results',
    )!;
    const before = names(canvasElement).length;

    results.scrollTo({ top: results.scrollHeight });
    await waitFor(() =>
      expect(names(canvasElement).length).toBeGreaterThan(before),
    );

    // Another list starts at its top.
    await search(context, 'arrow', /for “arrow”$/);
    results.scrollTo({ top: results.scrollHeight });
    await userEvent.clear(canvas.getByRole('searchbox'));
    await canvas.findByText(/^[\d,]+ icons$/);
    await expect(results.scrollTop).toBe(0);

    await userEvent.click(canvas.getByRole('combobox', { name: 'Category' }));
    await userEvent.click(
      canvas.getByRole('option', { name: 'Brand, Social' }),
    );
    await waitFor(() => expect(headings()).toEqual(['Brand, Social']));
    await expect(canvas.getByText(/^\d+ icons$/)).toBeVisible();
  },
);
