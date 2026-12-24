export declare class Helper {}
export declare class Panel extends HTMLElement {
  panelID: string;
  size: 'sm' | 'md' | 'lg';
  open: boolean;
  title: string;
  label: string;
  old: boolean;
  slot: string;
  private hidden: boolean;
  isDragging: boolean;
}
