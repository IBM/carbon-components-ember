// VoiceOver, with a log of everything it says. Guidepup's own asks for its last
// phrase, then sleeps for as long as that takes to say, and never hears what's
// said and replaced meanwhile. This asks all the time, in one script.
import { spawn } from 'node:child_process';
import { once } from 'node:events';
import { createInterface } from 'node:readline';
import { setTimeout as wait } from 'node:timers/promises';
import { voiceOver } from '@guidepup/guidepup';

// It's done once it says nothing new for this long.
const QUIET = 1500;

// Logs each phrase as it changes, as JSON. One said twice in a row counts once.
const SCRIPT = `
  const voiceOver = Application('VoiceOver');
  let last;
  while (true) {
    try {
      const phrase = voiceOver.lastPhrase.content();
      if (phrase !== last) {
        console.log(JSON.stringify(phrase));
        last = phrase;
      }
    } catch {
      // Busy: it answers the next time.
    }
    delay(0.02);
  }`;

/** Starts listening to a VoiceOver that runs, with what run.mjs uses of Guidepup's. */
export async function listenToVoiceOver() {
  const said = [];
  let changed = 0;
  let failure;

  const osascript = spawn('/usr/bin/osascript', [
    '-l',
    'JavaScript',
    '-e',
    SCRIPT,
  ]);
  // Where JavaScript for Automation logs to.
  const lines = createInterface({ input: osascript.stderr });
  lines.on('line', (line) => {
    if (line.startsWith('"')) {
      said.push(JSON.parse(line).trim().replaceAll(/\s+/g, ' '));
      changed = Date.now();
    } else {
      failure = line;
    }
  });
  osascript.on('close', () => {
    failure ??= 'it stopped';
  });
  await Promise.race([once(lines, 'line'), once(osascript, 'close')]);

  const capture = async (action, { captureOptions: { initialTimeout } }) => {
    await action();
    const start = Date.now();
    while (Date.now() < Math.max(start + initialTimeout, changed + QUIET)) {
      if (failure) {
        throw new Error(`Can't listen to VoiceOver: ${failure}`);
      }
      await wait(50);
    }
  };

  return {
    capture,
    press: (key, options) =>
      capture(() => voiceOver.press(key, { capture: false }), options),
    type: (text, options) =>
      capture(() => voiceOver.type(text, { capture: false }), options),
    spokenPhraseLog: async () => said,
    stop: async () => {
      osascript.kill();
      await voiceOver.stop();
    },
  };
}
