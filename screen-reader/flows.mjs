// What to press in which story, and what NVDA must say in ours. The steps come
// from the script in #1748.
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
      press('Enter'),
      press('Tab'),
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

// TEMPORARY: how are an alert's and a moved list's toasts read?
const toast = (attributes) =>
  `<div ${attributes}><div>Upload failed</div><div>Item N is too large</div><button>Close</button></div>`;
const LIST = '<div id="list" aria-live="polite"></div>';
const experiment = (name, attributes) => ({
  name: `Experiment: ${name}`,
  react: false,
  html: `<title>Experiment</title><button id="experiment">Add</button>${LIST}<script>
    let n = 0;
    const list = document.querySelector('#list');
    document.querySelector('#experiment').onclick = () => {
      n++;
      list.insertAdjacentHTML('afterbegin', \`${toast(attributes)}\`.replace('N', n));
    };
  </script>`,
  steps: [press('Tab', 'Add'), press('Enter', ' 1'), press('Enter', ' 2')],
});

flows.push(
  experiment('C, plain toast', ''),
  experiment('K, alert', 'role="alert"'),
  experiment('L, alert with aria-live off', 'role="alert" aria-live="off"'),
  experiment('N, assertive toast', 'aria-live="assertive"'),
  ...[0, 100, 1000].map((delay) => ({
    name: `Experiment: Q, a toast ${delay} ms after its Modal closed`,
    react: false,
    html: `<title>Experiment</title><button id="experiment">Page</button><div id="home"></div><dialog aria-label="Edit"><button id="save">Save</button>${LIST}</dialog><script>
      const list = document.querySelector('#list');
      const dialog = document.querySelector('dialog');
      document.querySelector('#experiment').onclick = () => dialog.showModal();
      const add = () => list.insertAdjacentHTML('afterbegin', \`${toast('')}\`.replace('N', 1));
      document.querySelector('#save').onclick = () => {
        dialog.close();
        document.querySelector('#home').append(list);
        ${delay} ? setTimeout(add, ${delay}) : add();
      };
    </script>`,
    steps: [
      press('Tab', 'Page'),
      press('Enter', 'Save'),
      { press: 'Enter', listen: 4000, hear: [' 1'] },
    ],
  })),
);
