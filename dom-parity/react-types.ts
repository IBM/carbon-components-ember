// What arg-parity.mjs compares the components barrel with: everything
// @carbon/react exports, with the Dialog names from its `preview__Dialog`
// namespace, which Carbon React exports only under that name, and the
// TruncatedText and FullPageError it exports from v12: its own TruncatedText,
// and Carbon for IBM Products' FullPageError, which v12 moves into it.
export * from '@carbon/react';
export { TruncatedText } from '@carbon/react/lib/components/TruncatedText/TruncatedText';
export { FullPageError } from '@carbon/ibm-products';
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
