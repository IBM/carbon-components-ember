# IBM Plex

IBM Plex, Carbon's typeface, in each family Carbon's stylesheet loads. Carbon's type classes, which `carbon-components-ember/styles.css` includes, set the family (`cds--type-sans`, `cds--type-serif`, `cds--type-mono`, `cds--type-sans-arabic`, `cds--type-sans-devanagari`, `cds--type-sans-hebrew`, `cds--type-sans-thai`, `cds--type-sans-thai-looped`) and the weight (`cds--type-light`, `cds--type-regular`, `cds--type-semibold`). `dir="auto"` lays out Arabic and Hebrew from the right.

## Examples

Each is a whole module, with the files of its own it needs after it. Replace its callbacks and data with yours. Its `*-story__*` classes are only for the demo.

### IBM Plex Mono

```gts
<template>
  <code dir="auto" class="cds--type-mono cds--type-regular">This paragraph is in
    English and goes left to right.</code>
</template>
```

### IBM Plex Sans Arabic

```gts
<template>
  <p dir="auto" class="cds--type-sans-arabic cds--type-regular">هذه الفقرة
    باللغة العربية ، لذا يجب الانتقال من اليمين إلى اليسار.</p>
</template>
```

### IBM Plex Sans Devanagari

```gts
<template>
  <p dir="auto" class="cds--type-sans-devanagari cds--type-regular">कराना अपने
    सिद्धांत भेदनक्षमता गुजरना विनिमय पेदा ध्येय संपादक आशाआपस ।क सक्षम नयेलिए सोफ़्टवेर सुस्पश्ट
    संभव जिसकी औषधिक संपादक प्रतिबध उपलब्धता कैसे पढने विभाग पुर्णता गोपनीयता विवरन दिशामे
    प्रेरना व्याख्या भाषए ऎसाजीस आधुनिक विकेन्द्रित कैसे बनाति परस्पर मुख्यतह अनुवादक उन्हे बारे
    लेकिन रखति मानसिक जानकारी विभाग उसके जिम्मे सिद्धांत प्राथमिक समाज सारांश दुनिया
    आवश्यकत ध्वनि विषय औषधिक ब्रौशर उसीएक् असक्षम आवश्यकत कार्यसिधान्तो देखने जिवन</p>
</template>
```

### IBM Plex Sans Hebrew

```gts
<template>
  <p dir="auto" class="cds--type-sans-hebrew cds--type-regular">גם החלה
    ואלקטרוניקה שער, כתב החול משפטית אדריכלות אם. אנא אודות חרטומים דת, אחר
    תחבורה מדריכים דת. ראשי ומהימנה לרפובליקה כדי גם, של בקר מתוך ביוני,
    ויקימדיה בהיסטוריה אם מלא. הבהרה הספרות האטמוספירה או אחר, את ביוני תאולוגיה
    אנא, סדר ב לתרום בחירות בלשנות.</p>
</template>
```

### IBM Plex Sans Thai Looped

```gts
<template>
  <p
    dir="auto"
    class="cds--type-sans-thai-looped cds--type-regular"
  >ลักษณะของตัวพิมพ์แต่ละตัวสามารถแสดงออกได้ถึงระดับเสียง</p>
</template>
```

### IBM Plex Sans Thai

```gts
<template>
  <p
    dir="auto"
    class="cds--type-sans-thai cds--type-regular"
  >ลักษณะของตัวพิมพ์แต่ละตัวสามารถแสดงออกได้ถึงระดับเสียง</p>
</template>
```

### IBM Plex Sans

```gts
<template>
  <p dir="auto" class="cds--type-sans cds--type-regular">This paragraph is in
    English and goes left to right.</p>
</template>
```

### IBM Plex Serif

```gts
<template>
  <p dir="auto" class="cds--type-serif cds--type-regular">This paragraph is in
    English and goes left to right.</p>
</template>
```
