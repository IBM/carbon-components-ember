// As Lit's compiler writes an element. The comparison reads it as text.
/** Renders `<slot name="old-footer">` no more. */
let Panel = class Panel extends LitElement {
  close() {
    this.dispatchEvent(
      new CustomEvent('cds-aichat-panel-close-click', { bubbles: true }),
    );
  }

  resized() {
    this.dispatchEvent(new CustomEvent(`${prefix}-panel-resize-end`));
  }

  collapse() {
    this.dispatchEvent(new CustomEvent('cds-aichat-panel-body-toggled'));
  }

  renderNamedSlot(name) {
    return html`<slot name=${name}></slot>`;
  }

  render() {
    return html`
      ${this.renderNamedSlot('header')}
      <slot name="header-after"></slot>
      <slot></slot>
      <slot class="actions" name="body-actions"></slot>
      <slot name="icon"></slot>
      <slot name="label">${this.label}</slot>
    `;
  }
};
__decorate([
    property({ type: String, attribute: 'panel-id' })
], Panel.prototype, "panelID", void 0);
__decorate([
    property({ reflect: true })
], Panel.prototype, "size", void 0);
__decorate([
    property({ type: Boolean })
], Panel.prototype, "open", void 0);
__decorate([
    property()
], Panel.prototype, "title", void 0);
__decorate([
    property()
], Panel.prototype, "label", void 0);
__decorate([
    property()
], Panel.prototype, "old", void 0);
__decorate([
    property()
], Panel.prototype, "slot", void 0);
__decorate([
    property()
], Panel.prototype, "hidden", void 0);
__decorate([
    property({ attribute: false })
], Panel.prototype, "_content", void 0);
__decorate([
    state()
], Panel.prototype, "isDragging", void 0);
