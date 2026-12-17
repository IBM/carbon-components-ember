// axe 4.14's Label in Name rule (WCAG 2.5.3) flags markup we render as Carbon
// React does; the stories rendering it skip the rule until Carbon settles it
// (carbon-design-system/carbon#24514). Each says why.
export const skipLabelInName = {
  config: {
    rules: [{ id: 'label-content-name-mismatch', enabled: false }],
  },
};
