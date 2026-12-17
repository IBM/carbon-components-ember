// What arg-parity.mjs compares the `ibm-products` barrel with: everything
// @carbon/ibm-products exports, with `preview__TruncatedText` as
// `TruncatedText`.
export * from '@carbon/ibm-products';
export { preview__TruncatedText as TruncatedText } from '@carbon/ibm-products';
