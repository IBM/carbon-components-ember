// What arg-parity.mjs compares the components barrel with: everything
// @carbon/react exports, with the Dialog names from its `preview__Dialog`
// namespace, which Carbon React exports only under that name, and its
// TruncatedText, which it exports from v12.
export * from '@carbon/react';
export { TruncatedText } from '@carbon/react/lib/components/TruncatedText/TruncatedText';
export {
  Dialog,
  DialogBody,
  DialogCloseButton,
  DialogControls,
  DialogFooter,
  DialogHeader,
  DialogSubtitle,
  DialogTitle,
} from '@carbon/react/lib/components/Dialog';
