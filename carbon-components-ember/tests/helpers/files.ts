/** Sets a file input's `files`, which a test can't choose through the picker. */
export function setInputFiles(input: HTMLInputElement, files: File[]) {
  Object.defineProperty(input, 'files', { value: files, configurable: true });
}
