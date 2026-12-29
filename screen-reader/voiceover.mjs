// VoiceOver, with a log of everything it says. Guidepup's own asks for its last
// phrase, then sleeps for as long as that takes to say, and never hears what's
// said and replaced meanwhile. This asks all the time, in one script.
import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';
import { setTimeout as wait } from 'node:timers/promises';
import { voiceOver } from '@guidepup/guidepup';

// It's done once it says nothing new for this long, or never goes quiet. The
// first thing can take longer, after a slow runner's first key.
const QUIET = 1500;
const FIRST = 4000;
const LONGEST = 30_000;

// Logs each phrase as it changes, and when it had no answer for so long that it
// may have missed one. Anything it logs that isn't JSON is an error.
const SCRIPT = `
  const voiceOver = Application('VoiceOver');
  let last;
  let answered = Date.now();
  while (true) {
    try {
      const phrase = voiceOver.lastPhrase.content();
      const gap = Date.now() - answered;
      if (gap > 500) {
        console.log(JSON.stringify({ gap }));
      }
      answered = Date.now();
      if (typeof phrase === 'string' && phrase !== last) {
        console.log(JSON.stringify({ phrase }));
        last = phrase;
      }
    } catch (error) {
      // Busy, and it answers the next time, or gone.
      if (Date.now() - answered > 10000) {
        throw error;
      }
      console.log(error.message);
    }
    delay(0.02);
  }`;

/** Starts listening to a VoiceOver that runs, with what run.mjs uses of Guidepup's. */
export async function listenToVoiceOver() {
  const said = [];
  let answers = false;
  let heard = 0;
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
    if (!line.startsWith('{')) {
      error = line;
      return;
    }
    answers = true;
    const { gap, phrase } = JSON.parse(line);

    if (gap) {
      said.push(`(no answer for ${gap} ms)`);
      return;
    }

    if (phrase.trim()) {
      said.push(
        phrase
          .trim()
          .replaceAll(/\s+/g, ' ')
          .replaceAll('@VOModifier()', 'Control-Option'),
      );
      heard++;
      changed = Date.now();
    }
  });

  const stop = async () => {
    stopListening();
    await voiceOver.stop();
  };

  // It answers with the last thing it said, if only that it's on.
  for (const start = Date.now(); !answers; await wait(50)) {
    if (closed || Date.now() > start + 10_000) {
      await stop();
      throw new Error(`Can't listen to VoiceOver: ${error || 'no answer'}`);
    }
  }

  const capture = async (action, { captureOptions: { initialTimeout } }) => {
    const before = heard;
    await action();
    const start = Date.now();
    const quiet = () => (heard === before ? start + FIRST : changed + QUIET);

    while (
      Date.now() < Math.max(start + initialTimeout, quiet()) &&
      Date.now() < start + LONGEST
    ) {
      if (closed) {
        throw new Error(`Lost VoiceOver: ${error}`);
      }
      await wait(50);
    }
    // Only a change shows that it spoke.
    if (heard === before) {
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
