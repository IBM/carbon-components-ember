// What arg-parity.mjs compares the components barrel with: everything
// @carbon/react exports, with the components it exports only under a
// `preview__` name (Dialog's, from its `preview__Dialog` namespace, ChatButton's
// and the preview DatePicker's, which this exports under our names, as its
// `DatePicker` is the classic one), the TruncatedText and FullPageError it
// exports from v12: its own TruncatedText, and Carbon for IBM Products'
// FullPageError, which v12 moves into it, and the Tearsheet parts, which it
// exports only as `Tearsheet.Header` and the like.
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
export { default as TearsheetBody } from '@carbon/react/lib/components/Tearsheet/TearsheetBody';
export {
  Influencer as TearsheetInfluencer,
  MainContent as TearsheetMainContent,
  SummaryContent as TearsheetSummaryContent,
} from '@carbon/react/lib/components/Tearsheet/TearsheetBody';
export { default as TearsheetFooter } from '@carbon/react/lib/components/Tearsheet/TearsheetFooter';
export {
  default as TearsheetHeader,
  TearsheetNavigationBar,
  TearsheetScrollButton,
} from '@carbon/react/lib/components/Tearsheet/TearsheetHeader';
export { default as TearsheetHeaderContent } from '@carbon/react/lib/components/Tearsheet/TearsheetHeaderContent';
export {
  TearsheetHeaderActionItem,
  TearsheetHeaderActions,
} from '@carbon/react/lib/components/Tearsheet/TearsheetHeaderActions';
export {
  ChatButton,
  ChatButtonSkeleton,
} from '@carbon/react/lib/components/ChatButton';
export {
  DatePicker as PreviewDatePicker,
  DatePickerInput as PreviewDatePickerInput,
  DatePickerSkeleton as PreviewDatePickerSkeleton,
} from '@carbon/react/lib/components/DatePicker/next';
