// VoiceOver, with a log of everything it says. Guidepup's own asks for its last
// phrase, then sleeps for as long as that takes to say, and never hears what's
// said and replaced meanwhile. This asks all the time, in one script.
import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';
import { setTimeout as wait } from 'node:timers/promises';
import { voiceOver } from '@guidepup/guidepup';

// It's done once it says nothing new for this long, or never goes quiet.
const QUIET = 1500;
const LONGEST = 30_000;

// Logs each phrase as it changes, as JSON.
const SCRIPT = `
  const voiceOver = Application('VoiceOver');
  let last;
  while (true) {
    try {
      const phrase = voiceOver.lastPhrase.content();
      if (typeof phrase === 'string' && phrase !== last) {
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
  let closed = false;
  let error = '';

  const osascript = spawn('/usr/bin/osascript', [
    '-l',
    'JavaScript',
    '-e',
    SCRIPT,
  ]);
  const stopListening = () => osascript.kill();
  process.once('exit', stopListening);
  osascript.once('close', () => {
    closed = true;
  });
  // Where JavaScript for Automation logs to.
  createInterface({ input: osascript.stderr }).on('line', (line) => {
    if (!line.startsWith('"')) {
      error = line;
      return;
    }
    said.push(
      JSON.parse(line)
        .trim()
        .replaceAll(/\s+/g, ' ')
        .replaceAll('@VOModifier()', 'Control-Option'),
    );
    changed = Date.now();
  });

  const stop = async () => {
    stopListening();
    await voiceOver.stop();
  };

  // It answers with the last thing it said, if only that it's on.
  for (const start = Date.now(); said.length === 0; await wait(50)) {
    if (closed || Date.now() > start + 10_000) {
      await stop();
      throw new Error(`Can't listen to VoiceOver: ${error || 'no answer'}`);
    }
  }

  const capture = async (action, { captureOptions: { initialTimeout } }) => {
    const before = said.length;
    await action();
    const start = Date.now();
    while (
      Date.now() < Math.max(start + initialTimeout, changed + QUIET) &&
      Date.now() < start + LONGEST
    ) {
      if (closed) {
        throw new Error(`Lost VoiceOver: ${error}`);
      }
      await wait(50);
    }
    // Only a change shows that it spoke.
    if (said.length === before) {
      said.push('(nothing, or the same again)');
    }
  };

  return {
    capture,
    press: (key, options) =>
      capture(() => voiceOver.press(key, { capture: false }), options),
    type: (text, options) =>
      capture(() => voiceOver.type(text, { capture: false }), options),
    spokenPhraseLog: async () => said,
    stop,
  };
}
