/**
 * Copyright IBM Corp. 2026
 *
 * This source code is licensed under the Apache-2.0 license found in the
 * LICENSE file in the root directory of this source tree.
 */

import type {
  ChatUploadConfig,
  RefusedFile,
} from '../../../services/ai-chat-session.ts';

function isAccepted({ name, type }: File, accept = ''): boolean {
  const types = accept
    .toLowerCase()
    .split(',')
    .map((token) => token.trim())
    .filter(Boolean);

  return (
    !types.length ||
    types.some((token) => {
      if (token.startsWith('.')) {
        return name.toLowerCase().endsWith(token);
      }

      return token.endsWith('/*')
        ? type.startsWith(token.slice(0, -1))
        : type === token;
    })
  );
}

/**
 * Splits files into those a message that already has `count` can take and
 * those it can't, in upstream's order of checks. The file picker's own filter
 * can be turned off.
 */
export function checkFiles(
  files: File[],
  count: number,
  config: ChatUploadConfig,
) {
  const { accept, maxFileSizeBytes = Infinity, maxFiles = Infinity } = config;
  const accepted: File[] = [];
  const refused: RefusedFile[] = [];

  for (const file of files) {
    if (count + accepted.length >= maxFiles) {
      refused.push({ file, reason: 'too-many', config });
    } else if (!isAccepted(file, accept)) {
      refused.push({ file, reason: 'unsupported-type', config });
    } else if (file.size > maxFileSizeBytes) {
      refused.push({ file, reason: 'too-large', config });
    } else {
      accepted.push(file);
    }
  }

  return { accepted, refused };
}
