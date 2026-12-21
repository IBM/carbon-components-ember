// @carbon/pictograms ships no types. Its modules are icon descriptors, as
// @carbon/icons' are, without a `size`.
declare module '@carbon/pictograms/es/*/index.js' {
  const pictogram: {
    name: string;
    elem: string;
    attrs: Record<string, string | number>;
    content: { elem: string; attrs: Record<string, string | number> }[];
  };

  export default pictogram;
}
