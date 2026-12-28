export interface ButtonSignature {
  Args: {
    /**
     * The style.
     * @default 'primary'
     */
    kind?: 'primary' | 'secondary';
    /** @default 'md' */
    size?: 'sm' | 'md' | 'xl';
    type?: 'primary' | 'danger';
    disabled?: boolean;
    onClick?: () => void;
    loading?: boolean;
    isExpressive?: string;
    set?: object;
  };
  Blocks: { default: []; labelText: [] };
}
export default class Button {}
