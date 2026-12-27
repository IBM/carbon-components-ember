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

// TEMPORARY: why does NVDA read OverflowMenu's trigger as expanded?
// eslint-disable-next-line no-unused-vars
const menu = (name, o) => ({
  name: `Try: ${name}`,
  react: false,
  html: `<title>Try</title><span id="wrapper"><button id="experiment" aria-haspopup="true" aria-expanded="false" ${o.tooltip ? 'aria-labelledby="tip"' : ''}>${o.tooltip ? '<svg role="img" aria-label="Options" width="16" height="16"></svg>' : 'Options'}</button>${o.tooltip ? '<span id="tip" role="tooltip" aria-hidden="true">Options</span>' : ''}</span><script>
    const o = ${JSON.stringify(o)};
    const b = document.querySelector('#experiment');
    const tip = document.querySelector('#tip');
    let ul;
    b.onfocus = () => setTimeout(() => tip?.setAttribute('aria-hidden', 'false'), 3);
    b.onblur = () => tip?.setAttribute('aria-hidden', 'true');
    b.onclick = () => {
      b.setAttribute('aria-expanded', 'true');
      ul = document.createElement('ul');
      ul.setAttribute('role', 'menu');
      ul.innerHTML = '<li role="none"><button role="menuitem">Stop app</button></li><li role="none"><button role="menuitem" tabindex="-1">Restart app</button></li>';
      (o.body ? document.body : document.querySelector('#wrapper')).append(ul);
      if (o.popover) { ul.popover = 'manual'; ul.showPopover(); }
      ul.querySelector('button').focus();
      ul.onkeydown = (e) => {
        if (e.key !== 'Escape') return;
        const steps = { attr: () => b.setAttribute('aria-expanded', 'false'), focus: () => b.focus(), remove: () => ul.remove(), hide: () => ul.hidePopover(), hidden: () => { ul.hidden = true; } };
        for (const s of o.now) steps[s]();
        if (o.later) setTimeout(() => { for (const s of o.later) steps[s](); }, o.gap ?? 4);
      };
    };
  </script>`,
  steps: [
    press('Tab', 'Options', 'collapsed'),
    press('Enter', 'Stop app'),
    press('Escape', 'Options', 'collapsed'),
  ],
});
const story = (name, init) => ({
  name: `Try: story, ${name}`,
  react: false,
  story: 'components-overflowmenu--default',
  init,
  steps: [
    press('Tab', 'Options', 'collapsed'),
    press('Enter', 'Stop app'),
    press('Escape', 'Options', 'collapsed'),
  ],
});
// eslint-disable-next-line no-unused-vars
const ours = {
  popover: true,
  tooltip: true,
  now: ['attr', 'focus'],
  later: ['remove'],
};
// eslint-disable-next-line no-unused-vars
const delayFocus = (ms) => `
  const focus = HTMLElement.prototype.focus;
  HTMLElement.prototype.focus = function (...args) {
    if (this.matches('.cds--overflow-menu')) setTimeout(() => focus.apply(this, args), ${ms});
    else focus.apply(this, args);
  };`;

const before = (code) => `
  const focus = HTMLElement.prototype.focus;
  HTMLElement.prototype.focus = function (...args) {
    const menu = document.querySelector('.cds--overflow-menu-options');
    if (this.matches('.cds--overflow-menu') && menu) { ${code} }
    focus.apply(this, args);
  };`;

flows.length = 0;
for (const n of [1, 2]) {
  flows.push(
    story(`display none ${n}`, before("menu.style.display = 'none';")),
    story(`inert ${n}`, before('menu.inert = true;')),
    story(`hidden ${n}`, before('menu.hidden = true;')),
    story(
      `aria-hidden ${n}`,
      before("menu.setAttribute('aria-hidden', 'true');"),
    ),
    story(
      `display none, attribute later ${n}`,
      before(
        "menu.style.display = 'none'; this.setAttribute('aria-expanded', 'true');",
      ),
    ),
    story(`as it is ${n}`, ''),
  );
}
