/**
 * A template transform that applies JSX's whitespace rule, so a template renders
 * the text its JSX counterpart does: whitespace with a line break in it goes,
 * and a line break between words becomes a space. The DOM-parity tests compile
 * with it (babel.config.cjs), so they can be formatted like any template.
 */
export function jsxWhitespace() {
  return {
    name: 'jsx-whitespace',
    visitor: {
      TextNode(node, path) {
        // Not attribute values, which JSX leaves alone too.
        if (!CHILDREN.has(path.parent?.node.type)) return;
        // Handlebars already took the line break before text that follows a
        // block tag on a line of its own, such as `{{/if}}`.
        const { line, column } = node.loc.start;
        const chars = jsxText(
          line > 1 && column === 0 ? `\n${node.chars}` : node.chars,
        );
        if (!chars) return null;
        node.chars = chars;
      },
    },
  };
}

const CHILDREN = new Set(['Template', 'Block', 'ElementNode']);

/** Text as JSX keeps it: Babel's `cleanJSXElementLiteralChild`. */
export function jsxText(chars) {
  const lines = chars.split(/\r\n|\n|\r/);
  const lastNonEmpty = Math.max(
    0,
    lines.findLastIndex((line) => /[^ \t]/.test(line)),
  );
  let text = '';
  lines.forEach((line, i) => {
    let trimmed = line.replace(/\t/g, ' ');
    if (i > 0) trimmed = trimmed.replace(/^ +/, '');
    if (i < lines.length - 1) trimmed = trimmed.replace(/ +$/, '');
    if (trimmed) text += i === lastNonEmpty ? trimmed : `${trimmed} `;
  });
  return text;
}
