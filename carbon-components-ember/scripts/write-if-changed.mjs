import fs from 'node:fs';

/** Writes a file unless it already has this content. */
export function writeIfChanged(file, content) {
  if (!fs.existsSync(file) || fs.readFileSync(file, 'utf8') !== content) {
    fs.writeFileSync(file, content);
  }
}
