import type Owner from '@ember/owner';

// Accented look-alikes, so text that skipped the translations stands out.
const PSEUDO: Record<string, string> = Object.fromEntries(
  [...'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ'].map(
    (letter, index) => [
      letter,
      [...'áƀçðéƒĝĥíĵķļɱñóþǫŕšţúṽŵẋýžÁƁÇÐÉƑĜĤÍĴĶĻṀÑÓÞǪŔŠŢÚṼŴẊÝŽ'][index]!,
    ],
  ),
);

/** English, with accented letters and in brackets, as a pseudo-locale. */
export const pseudoLocalize = (text: string) =>
  `[${[...text].map((char) => PSEUDO[char] ?? char).join('')}]`;

/** The locale toolbar: English, pseudo-localized, or a locale for dates and sorting. */
export const localeGlobalType = {
  description: "The app's locale (carbon.i18n)",
  toolbar: {
    title: 'Locale',
    icon: 'globe' as const,
    dynamicTitle: true,
    items: [
      { value: 'en', title: 'English' },
      { value: 'pseudo', title: 'Pseudo-localized' },
      { value: 'de-DE', title: 'de-DE: dates and sorting' },
      { value: 'ja-JP', title: 'ja-JP: dates and sorting' },
      { value: 'sv-SE', title: 'sv-SE: dates and sorting' },
    ],
  },
};

/**
 * Configures the app's `carbon.i18n` service for the toolbar's locale, and
 * sets the page's `lang`, as Carbon React's Storybook does.
 */
export function configureLocale(owner: Owner, global: unknown) {
  const locale =
    typeof global === 'string' && global !== 'en' && global !== 'pseudo'
      ? global
      : undefined;

  document.documentElement.lang = locale ?? 'en';
  owner
    .lookup('service:carbon.i18n')
    .configure(
      global === 'pseudo'
        ? { translate: (_id, _values, english) => pseudoLocalize(english) }
        : { locale: () => locale },
    );
}
