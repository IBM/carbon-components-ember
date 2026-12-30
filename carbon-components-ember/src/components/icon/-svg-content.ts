import { trustHTML } from '@ember/template';

import type { TrustedHTML } from '@ember/template';
import type { IconType } from '../icon.gts';

const drawings = new WeakMap<IconType, string>();

const escapeHTML = (text: string) =>
  text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

function drawing(svg: IconType) {
  let html = drawings.get(svg);

  if (html === undefined) {
    html = svg.content
      .map(({ elem, attrs }) => {
        const attributes = Object.entries(attrs)
          .map(([name, value]) => `${name}="${value}"`)
          .join(' ');

        return `<${elem} ${attributes} />`;
      })
      .join('');
    drawings.set(svg, html);
  }

  return html;
}

/** What's inside an icon's `<svg>`: its drawing, then its `<title>`, as in Carbon React. */
export default function svgContent(svg: IconType, title?: string): TrustedHTML {
  return trustHTML(
    drawing(svg) +
      (title === undefined ? '' : `<title>${escapeHTML(title)}</title>`),
  );
}
