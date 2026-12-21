import { expect } from 'storybook/test';

import preview from '#storybook/preview.ts';

// Carbon React parity: mirrors Elements/IBM Plex. Carbon's type classes set
// each family and weight, where React's stories use classes of their own and
// a `style`.

const meta = preview.type<{ args: { fontWeight: string } }>().meta({
  title: 'Elements/IBM Plex',
  parameters: {
    docs: {
      description: {
        component:
          "IBM Plex, Carbon's typeface, in each family Carbon's stylesheet loads. Carbon's type classes, which `carbon-components-ember/styles.css` includes, set the family (`cds--type-sans`, `cds--type-serif`, `cds--type-mono`, `cds--type-sans-arabic`, `cds--type-sans-devanagari`, `cds--type-sans-hebrew`, `cds--type-sans-thai`, `cds--type-sans-thai-looped`) and the weight (`cds--type-light`, `cds--type-regular`, `cds--type-semibold`). `dir=\"auto\"` lays out Arabic and Hebrew from the right.",
      },
    },
  },
  argTypes: {
    fontWeight: {
      control: 'radio',
      options: ['Light', 'Regular', 'SemiBold'],
      mapping: {
        Light: 'cds--type-light',
        Regular: 'cds--type-regular',
        SemiBold: 'cds--type-semibold',
      },
    },
  },
  args: {
    fontWeight: 'Regular',
  },
});

export const IBMPlexMono = meta.story({
  render: (args) => <template>
    <code dir="auto" class="cds--type-mono {{args.fontWeight}}">This paragraph
      is in English and goes left to right.</code>
  </template>,
});

export const IBMPlexSansArabic = meta.story({
  render: (args) => <template>
    <p dir="auto" class="cds--type-sans-arabic {{args.fontWeight}}">هذه الفقرة
      باللغة العربية ، لذا يجب الانتقال من اليمين إلى اليسار.</p>
  </template>,
});

IBMPlexSansArabic.test(
  'sets Arabic in its face, from the right',
  async ({ canvasElement }) => {
    const text = getComputedStyle(canvasElement.querySelector('p')!);

    await expect(text.fontFamily).toMatch(/^"IBM Plex Sans Arabic"/);
    await expect(text.fontWeight).toBe('400');
    await expect(text.direction).toBe('rtl');
  },
);

export const IBMPlexSansDevanagari = meta.story({
  render: (args) => <template>
    <p dir="auto" class="cds--type-sans-devanagari {{args.fontWeight}}">कराना
      अपने सिद्धांत भेदनक्षमता गुजरना विनिमय पेदा ध्येय संपादक आशाआपस ।क सक्षम नयेलिए सोफ़्टवेर
      सुस्पश्ट संभव जिसकी औषधिक संपादक प्रतिबध उपलब्धता कैसे पढने विभाग पुर्णता गोपनीयता
      विवरन दिशामे प्रेरना व्याख्या भाषए ऎसाजीस आधुनिक विकेन्द्रित कैसे बनाति परस्पर मुख्यतह
      अनुवादक उन्हे बारे लेकिन रखति मानसिक जानकारी विभाग उसके जिम्मे सिद्धांत प्राथमिक समाज
      सारांश दुनिया आवश्यकत ध्वनि विषय औषधिक ब्रौशर उसीएक् असक्षम आवश्यकत कार्यसिधान्तो
      देखने जिवन</p>
  </template>,
});

export const IBMPlexSansHebrew = meta.story({
  render: (args) => <template>
    <p dir="auto" class="cds--type-sans-hebrew {{args.fontWeight}}">גם החלה
      ואלקטרוניקה שער, כתב החול משפטית אדריכלות אם. אנא אודות חרטומים דת, אחר
      תחבורה מדריכים דת. ראשי ומהימנה לרפובליקה כדי גם, של בקר מתוך ביוני,
      ויקימדיה בהיסטוריה אם מלא. הבהרה הספרות האטמוספירה או אחר, את ביוני
      תאולוגיה אנא, סדר ב לתרום בחירות בלשנות.</p>
  </template>,
});

export const IBMPlexSansThaiLooped = meta.story({
  render: (args) => <template>
    <p
      dir="auto"
      class="cds--type-sans-thai-looped {{args.fontWeight}}"
    >ลักษณะของตัวพิมพ์แต่ละตัวสามารถแสดงออกได้ถึงระดับเสียง</p>
  </template>,
});

export const IBMPlexSansThai = meta.story({
  render: (args) => <template>
    <p
      dir="auto"
      class="cds--type-sans-thai {{args.fontWeight}}"
    >ลักษณะของตัวพิมพ์แต่ละตัวสามารถแสดงออกได้ถึงระดับเสียง</p>
  </template>,
});

export const IBMPlexSans = meta.story({
  render: (args) => <template>
    <p dir="auto" class="cds--type-sans {{args.fontWeight}}">This paragraph is
      in English and goes left to right.</p>
  </template>,
});

IBMPlexSans.test(
  'sets the weight the control picks',
  { args: { fontWeight: 'SemiBold' } },
  async ({ canvasElement }) => {
    const text = canvasElement.querySelector('p')!;

    await expect(text).toHaveClass('cds--type-sans', 'cds--type-semibold');
    await expect(getComputedStyle(text).fontWeight).toBe('600');
  },
);

export const IBMPlexSerif = meta.story({
  render: (args) => <template>
    <p dir="auto" class="cds--type-serif {{args.fontWeight}}">This paragraph is
      in English and goes left to right.</p>
  </template>,
});
