// Runs flows.mjs in our Storybook and Carbon React's with NVDA on Windows, or
// VoiceOver on macOS, and writes what it said in each to the job's summary, or
// report.md. With NVDA it fails when ours lacks something a step has to say.
// `--dry-run` presses the keys without a screen reader, and writes what they
// move focus to. To run VoiceOver on your own Mac, macOS has to let it be
// controlled with AppleScript, which `guidepup setup` turns on.
//
//   node run.mjs [--dry-run] [--browser webkit] [--shard 1/6]
//                [--only <part of a flow's name>]
//
// STORYBOOK_URL names another Storybook than main's.
import { writeFileSync } from 'node:fs';
import { parseArgs } from 'node:util';
import { macOSActivateId, nvda, screenReader } from '@guidepup/guidepup';
import * as playwright from 'playwright';
import { flows } from './flows.mjs';
import { listenToVoiceOver } from './voiceover.mjs';

const { values: options } = parseArgs({
  options: {
    'dry-run': { type: 'boolean' },
    browser: { type: 'string', default: 'chromium' },
    only: { type: 'string', default: '' },
    shard: { type: 'string', default: '1/1' },
  },
});
const [shard, shards] = options.shard.split('/').map(Number);
const wanted = flows
  .filter(({ name }) => name.toLowerCase().includes(options.only.toLowerCase()))
  .filter((_, i) => i % shards === shard - 1);

const STORYBOOKS = {
  ours:
    process.env.STORYBOOK_URL ||
    'https://ibm.github.io/carbon-components-ember/versions/main',
  react: 'https://react.carbondesignsystem.com',
};

// Everything it says until it's quiet for a second or so.
const EVERYTHING = { capture: true, captureOptions: { initialTimeout: 2000 } };

const browser = await playwright[options.browser].launch({
  headless: Boolean(options['dry-run']),
  args: options.browser === 'chromium' ? ['--start-maximized'] : [],
});

// Stands in for a screen reader: presses the keys, and "says" what has focus.
function dryRun(page) {
  const said = [];
  const sayFocus = async () => {
    await page.waitForTimeout(300);
    said.push(
      await page.evaluate(() => {
        const { activeElement: active } = document;
        const text = active.ariaLabel || active.textContent;
        return text.trim().replaceAll(/\s+/g, ' ').slice(0, 60);
      }),
    );
  };

  return {
    capture: async (action) => {
      await action();
      await sayFocus();
    },
    press: async (key) => {
      await page.keyboard.press(key);
      await sayFocus();
    },
    type: async (text) => {
      await page.keyboard.type(text);
      await sayFocus();
    },
    spokenPhraseLog: async () => said,
  };
}

/** Brings the browser's window to the front, as a screen reader reads whichever is. */
async function focusBrowser(page) {
  await page.goto('data:text/html,<title>Screen reader check</title>');
  await page.bringToFront();

  if (process.platform === 'darwin') {
    await macOSActivateId(
      {
        chromium: 'com.google.chrome.for.testing',
        webkit: 'org.webkit.Playwright',
      }[options.browser],
    );
    await page.waitForTimeout(1000);
    return;
  }

  for (let attempt = 0; attempt < 10; attempt++) {
    await nvda.perform(nvda.keyboardCommands.reportTitle, EVERYTHING);
    const title = await nvda.lastSpokenPhrase();
    console.log(`Window in front: ${title}`);
    if (title.includes('Screen reader check')) {
      return;
    }
    await nvda.press('Alt+Escape', { capture: false });
    await page.waitForTimeout(500);
  }

  throw new Error("Couldn't bring the browser's window to the front");
}

const SETTINGS = {
  // Otherwise it reads the whole page out once it loads.
  win32: { virtualBuffers: { autoSayAllOnPageLoad: false } },
  // How to use what has focus, seconds after its name. A key pressed right then
  // makes it read only that of what gets focus, and not its name.
  darwin: { SCRShouldOutputVOInstructions: false },
};

async function start() {
  for (let attempt = 1; ; attempt++) {
    try {
      return await screenReader.start({
        ...EVERYTHING,
        settings: SETTINGS[process.platform],
      });
    } catch (error) {
      // VoiceOver doesn't always answer the first time.
      if (attempt === 3) {
        throw error;
      }
      console.log(`Didn't start: ${error.message}`);
    }
  }
}

async function run(flow, storybook) {
  const context = await browser.newContext({
    viewport: flow.viewport ?? null,
  });
  const page = await context.newPage();
  const reader = options['dry-run'] ? dryRun(page) : listener;
  // NVDA starts on the first thing in the page. If that's a button, Tab goes to
  // the one after it.
  await page.addInitScript(() => {
    document.addEventListener('DOMContentLoaded', () => {
      const start = document.createElement('p');
      start.textContent = 'Start';
      document.body.prepend(start);
    });
  });
  page.on('response', (response) => {
    if (response.status() >= 400) {
      console.log(`  ${response.status()} ${response.url()}`);
    }
  });
  if (flow.hold) {
    await page.route(flow.hold, () => {});
  }
  const heard = [];

  try {
    if (!options['dry-run']) {
      await focusBrowser(page);
    }

    const listen = async (label, action, hear = []) => {
      const before = (await reader.spokenPhraseLog()).length;
      await action();
      const said = (await reader.spokenPhraseLog())
        .slice(before)
        .filter(Boolean)
        .join('. ');
      // VoiceOver has other words for the same things, so it's only reported.
      const missing =
        options['dry-run'] || process.platform === 'darwin'
          ? []
          : hear.filter(
              (text) => !said.toLowerCase().includes(text.toLowerCase()),
            );
      heard.push({ label, said, missing });
      console.log(`  ${label}: ${said || '(nothing)'}`);
    };

    const load = async () => {
      await page.goto(
        `${STORYBOOKS[storybook]}/iframe.html?viewMode=story&id=${flow.story}`,
      );
      await page.waitForFunction(() =>
        document.querySelector('#storybook-root > *, dialog, [role=dialog]'),
      );
      await page.waitForTimeout(1000);
    };

    await listen(
      'Load the page',
      () => reader.capture(load, EVERYTHING),
      flow.load,
    );

    for (const { press, type, listen: initialTimeout, hear } of flow.steps) {
      const options = initialTimeout
        ? { capture: true, captureOptions: { initialTimeout } }
        : EVERYTHING;

      if (type) {
        await listen(`Type ${type}`, () => reader.type(type, options), hear);
        continue;
      }

      const keys = [press].flat();
      for (const [i, key] of keys.entries()) {
        await listen(
          key,
          () => reader.press(key, options),
          i === keys.length - 1 ? hear : [],
        );
      }
    }
  } catch (error) {
    console.error(error);
    heard.push({ label: 'Error', said: error.message, missing: ['the rest'] });
  } finally {
    await context.close();
  }

  return heard;
}

const cell = (text) =>
  (text || '*nothing*').replaceAll('|', '\\|').replaceAll('\n', ' ');

const report = [];
let failures = 0;

let listener;

try {
  if (!options['dry-run']) {
    await start();
    listener =
      process.platform === 'darwin' ? await listenToVoiceOver() : screenReader;
  }

  for (const flow of wanted) {
    console.log(`\n${flow.name}, ours`);
    let ours = await run(flow, 'ours');
    // The page didn't load, say. What it lacks isn't tried again: NVDA can read
    // what it should on one try and not the next, which users get too.
    if (ours.some(({ label }) => label === 'Error')) {
      console.log(`${flow.name}, ours again`);
      ours = await run(flow, 'ours');
    }

    let react = [];
    if (flow.react !== false) {
      console.log(`${flow.name}, React's`);
      react = await run(flow, 'react');
    }

    const failed = ours.filter(({ missing }) => missing.length > 0).length;
    failures += failed;

    report.push(
      `### ${failed > 0 ? '❌' : '✅'} ${flow.name}\n`,
      "| Press | Ours | Carbon React's |",
      '| --- | --- | --- |',
      ...ours.map(({ label, said, missing }, i) => {
        const lacks =
          missing.length > 0 ? `<br>❌ lacks ${cell(missing.join(', '))}` : '';
        const reacts = flow.react === false ? '' : cell(react[i]?.said);
        return `| ${label} | ${cell(said)}${lacks} | ${reacts} |`;
      }),
      '',
    );
  }
} finally {
  await listener?.stop();
  await browser.close();
  writeFileSync(
    process.env.GITHUB_STEP_SUMMARY ?? 'report.md',
    report.join('\n'),
  );
}

console.log(`\n${failures} steps lack something they have to say`);
process.exitCode = failures > 0 ? 1 : 0;
