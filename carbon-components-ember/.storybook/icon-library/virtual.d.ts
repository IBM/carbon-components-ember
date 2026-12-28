declare module 'virtual:carbon-icons' {
  export type CarbonIcon = ReturnType<
    typeof import('../icons-manifest.ts').iconsManifest
  >['icons'][number];

  const icons: CarbonIcon[];

  export default icons;
}
