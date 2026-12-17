// axe 4.14's Label in Name rule (WCAG 2.5.3) flags some of Carbon React's own
// patterns; the stories rendering them skip it until #1485 settles them.
export const skipLabelInName = {
  config: {
    rules: [{ id: 'label-content-name-mismatch', enabled: false }],
  },
};
