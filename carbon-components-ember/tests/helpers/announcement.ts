import { find, waitUntil } from '@ember/test-helpers';

/**
 * Waits for a live region to announce something, as a counter's alert does
 * after a delay that `settled()` doesn't wait for, and returns the text and
 * how long it took.
 */
export async function waitForAnnouncement(selector: string, timeout = 3000) {
  const start = performance.now();
  const text = () => find(selector)?.textContent ?? '';

  await waitUntil(() => text() !== '', { timeout });

  return { text: text(), elapsed: performance.now() - start };
}
