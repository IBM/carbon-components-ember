declare module 'virtual:carbon-icons' {
  export type CarbonIcon = import('../icons-manifest.ts').LibraryIcon;

  const icons: CarbonIcon[];

  export default icons;
}
