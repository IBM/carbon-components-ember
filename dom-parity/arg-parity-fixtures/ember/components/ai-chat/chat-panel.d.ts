export interface ChatPanelSignature {
  Args: {
    panelId?: string;
    size?: 'sm' | 'lg';
    /** @default false */
    open?: boolean;
    label?: string;
    icon?: object;
    padded?: boolean;
    onClose?: () => void;
    onToggle?: (open: boolean) => void;
  };
  Blocks: { header: []; headerAfter: []; footer: [] };
}
export default class ChatPanel {}
