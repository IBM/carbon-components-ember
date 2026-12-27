// What to press in which story, and what NVDA must say in ours, as #1748 has it.
//
// - `press`: a key, or several pressed one after the other.
// - `type`: text to type into the field that has focus.
// - `hear`: fragments of what NVDA must say in our story, in any order. A step
//   without any is only reported.
const press = (press, ...hear) => ({ press, hear });
const type = (type, ...hear) => ({ type, hear });

export const flows = [
  {
    name: 'Toasts',
    story: 'components-notifications-toastnotificationlist--default',
    react: false,
    steps: [
      press('Tab', 'Save'),
      press('Enter', 'Changes saved', 'Your settings are up to date'),
      press('Tab', 'Upload'),
      press('Enter', 'Upload failed', 'larger than 10 MB'),
      press('Tab', 'Delete'),
      press('Tab', 'close notification'),
      // Focus goes to the next toast, or back to Delete.
      press('Enter', 'button'),
    ],
  },
  {
    name: 'A toast over a Modal',
    story: 'components-notifications-toastnotificationlist--over-a-modal',
    react: false,
    load: ['Upload files', 'dialog', 'Upload'],
    steps: [
      press('Enter', 'Upload failed', 'larger than 10 MB'),
      press('Tab', 'close notification'),
    ],
  },
  {
    name: 'ActionableNotification',
    story: 'components-notifications-actionable--default',
    load: ['Notification title', 'Action'],
    steps: [
      press('Tab', 'close notification'),
      press('Tab', 'Action'),
      press('Tab', 'close notification'),
    ],
  },
  {
    name: 'InlineLoading',
    story: 'components-inlineloading--ux-example',
    steps: [
      press('Tab', 'Cancel'),
      press('Tab', 'Submit'),
      // Nothing in Carbon React's either: its live region comes with its text.
      { press: 'Enter', listen: 6000, hear: [] },
    ],
  },
  {
    name: 'Modal',
    story: 'components-modal--with-state-manager',
    steps: [
      press('Tab', 'Launch modal'),
      press('Enter', 'Account resources', 'dialog', 'Domain name'),
      press('Tab', 'Region', 'US South'),
      press('Tab', 'Cancel'),
      press('Tab', 'Add'),
      press('Escape', 'Launch modal'),
    ],
  },
  {
    name: 'Modal, closed from a text field',
    story: 'components-modal--with-state-manager',
    steps: [press(['Tab', 'Enter']), press('Escape'), press('Escape')],
  },
  {
    name: 'Danger Modal',
    story: 'components-modal--danger-modal',
    load: ['Account resources', 'dialog', 'Cancel'],
    steps: [press('Tab', 'Delete')],
  },
  {
    name: 'ComboBox',
    story: 'components-combobox--default',
    steps: [
      press('Tab', 'Label', 'combo box', 'collapsed', 'Helper text'),
      press('ArrowDown', 'An example option'),
      press('ArrowDown', 'Option 1'),
      press('ArrowDown', 'Option 2'),
      press('Enter', 'Option 2'),
      press('Control+a'),
      type('opt'),
      press('ArrowDown'),
      press('Escape'),
    ],
  },
  {
    name: 'ComboBox, invalid',
    story: 'components-combobox--default&args=invalid:!true',
    steps: [press('Tab', 'Label', 'Error message goes here')],
  },
  {
    name: 'Dropdown',
    story: 'components-dropdown--default',
    steps: [
      press('Tab', 'Label', 'combo box', 'Choose an option'),
      press('ArrowDown', 'Lorem, ipsum'),
      press('ArrowDown', 'Option 1'),
      press('Enter', 'Option 1'),
    ],
  },
  {
    name: 'MultiSelect',
    story: 'components-multiselect--default',
    steps: [
      press('Tab', 'Label', 'combo box', 'This is helper text'),
      press('ArrowDown', 'An example option', 'not checked'),
      press('ArrowDown', 'Option 1', 'not checked'),
      press('Enter', 'checked'),
      press('Escape'),
      press('Shift+Tab'),
      press('Tab', 'Total items selected: 1'),
      press('Delete', 'all items have been cleared'),
    ],
  },
  {
    name: 'Filterable MultiSelect',
    story: 'components-multiselect--filterable',
    steps: [
      press('Tab', 'Label', 'Total items selected: 0'),
      press('ArrowDown', 'An example option'),
      press('ArrowDown', 'Option 1'),
      press('Enter', 'checked'),
      type('zzz'),
      press('Escape'),
    ],
  },
  {
    name: 'MenuButton',
    story: 'components-menubutton--with-danger',
    steps: [
      press('Tab', 'Actions', 'menu button'),
      press('Enter', 'First action'),
      press('ArrowDown', 'Second action'),
      press('ArrowDown', 'Third action'),
      press('ArrowDown', 'Danger action'),
      press('Escape', 'Actions'),
    ],
  },
  {
    name: 'Nested menu',
    story: 'components-menubutton--with-nested-menu',
    steps: [
      press('Tab', 'Actions'),
      press('Enter', 'Save'),
      press('ArrowDown', 'Save as'),
      press('ArrowDown', 'Export as', 'sub menu'),
      press('ArrowRight', 'PDF'),
      press('ArrowLeft', 'Export as'),
    ],
  },
  {
    name: 'OverflowMenu',
    story: 'components-overflowmenu--default',
    steps: [
      press('Tab', 'Options', 'menu button'),
      press('Enter', 'Stop app'),
      press('ArrowDown', 'Restart app'),
      press('Escape', 'Options', 'collapsed'),
    ],
  },
  {
    name: 'HeaderMenu',
    story: 'components-ui-shell-header--header-w-navigation',
    // The navigation is hidden on the runner's narrower screen.
    viewport: { width: 1280, height: 720 },
    steps: [
      press(['Tab', 'Tab', 'Tab', 'Tab', 'Tab', 'Tab'], 'Link 4', 'collapsed'),
      press('Enter', 'expanded'),
      press('Tab', 'Sub-link 1'),
      press('Escape', 'Link 4', 'collapsed'),
    ],
  },
  {
    name: 'DataTable, sorting',
    story: 'components-datatable-sorting--default',
    steps: [
      press('Tab', 'Name', 'button', 'Click to sort rows by Name'),
      press('Enter'),
      press('Enter'),
      press('Enter'),
    ],
  },
  {
    name: 'DataTable, batch actions',
    story: 'components-datatable-batch-actions--default',
    steps: [
      press(
        ['Tab', 'Tab', 'Tab', 'Tab', 'Tab'],
        'Select all rows',
        'not checked',
      ),
      press('Tab', 'Select row', 'not checked'),
      press('Space', 'checked'),
      press('Shift+Tab', 'Select all rows', 'half checked'),
      press('Shift+Tab', 'Cancel'),
      press('Shift+Tab', 'Download'),
    ],
  },
  {
    name: 'DataTable, expansion',
    story: 'components-datatable-expansion--default',
    steps: [
      press('Tab', 'Expand current row', 'collapsed'),
      press('Enter', 'expanded'),
      press('ArrowDown'),
      press('ArrowDown'),
    ],
  },
  {
    name: 'DataTable, filtering',
    story: 'components-datatable-filtering--default',
    steps: [press('Tab', 'Filter table'), type('er 1')],
  },
  {
    name: 'DatePicker',
    story: 'components-datepicker--single-with-calendar',
    steps: [
      press('Tab', 'Date Picker label'),
      type('12/25/2026'),
      press('Tab', 'December 25, 2026'),
      press('ArrowRight', 'December 26, 2026'),
      press('ArrowDown', 'January 2, 2027'),
      press('Enter', 'Date Picker label', '01 slash 02 slash 2027'),
    ],
  },
  {
    name: 'DatePicker, an impossible date',
    story: 'components-datepicker--single-with-calendar',
    steps: [
      press('Tab'),
      type('02/31/2026'),
      press('Tab'),
      press('Tab'),
      press('Shift+Tab'),
    ],
  },
  {
    name: 'DatePicker, range',
    story: 'components-datepicker--range-with-calendar',
    steps: [
      press('Tab', 'Start date'),
      type('12/01/2026'),
      press('Tab', 'End date'),
    ],
  },
  {
    name: 'Tabs',
    story: 'components-tabs--default',
    steps: [
      press('Tab', 'Dashboard', 'tab', 'selected'),
      press('ArrowRight', 'Monitoring', 'selected'),
    ],
  },
  {
    name: 'TreeView',
    story: 'components-treeview--default',
    steps: [
      press('Tab', 'Application development'),
      press('ArrowDown', 'Blockchain'),
      press('ArrowDown', 'Business automation', 'collapsed'),
      press('ArrowRight', 'expanded'),
    ],
  },
];

// TEMPORARY: what makes NVDA read OverflowMenu's trigger as expanded?
const OURS = 'https://ibm.github.io/carbon-components-ember/versions/main';
// The menu, moved or removed another way than the template does.
const MENU = '.cds--overflow-menu-options';
const removal = (code) => `
  const removeChild = Node.prototype.removeChild;
  Node.prototype.removeChild = function (child) {
    if (child.nodeType === 1 && child.matches('${MENU}')) {
      ${code}
      return child;
    }
    return removeChild.call(this, child);
  };`;
const ARMS = {
  'as it is': {},
  'in body': {
    init: `
      const show = HTMLElement.prototype.showPopover;
      HTMLElement.prototype.showPopover = function (...args) {
        if (this.matches('${MENU}')) document.body.append(this);
        return show.apply(this, args);
      };
      addEventListener('focusout', (e) => {
        if (e.relatedTarget?.closest?.('${MENU}')) e.stopImmediatePropagation();
      }, true);
      ${removal('child.remove();')}`,
  },
  'hidden, removed later': {
    init: removal(
      "child.style.display = 'none'; setTimeout(() => child.remove(), 1000);",
    ),
  },
  'removed later': { init: removal('setTimeout(() => child.remove(), 1000);') },
  'focus 150 ms later': {
    init: `
      const focus = HTMLElement.prototype.focus;
      HTMLElement.prototype.focus = function (...args) {
        if (this.matches('.cds--overflow-menu') && document.querySelector('${MENU}')) setTimeout(() => focus.apply(this, args), 150);
        else focus.apply(this, args);
      };`,
  },
};
flows.length = 0;
for (let n = 1; n <= 24; n++) {
  for (const [name, arm] of Object.entries(ARMS)) {
    flows.push({
      name: `[${name}] ${n}`,
      react: false,
      base: OURS,
      story: 'components-overflowmenu--default',
      ...arm,
      steps: [{ press: 'Tab' }, { press: 'Enter' }, { press: 'Escape' }],
    });
  }
}
