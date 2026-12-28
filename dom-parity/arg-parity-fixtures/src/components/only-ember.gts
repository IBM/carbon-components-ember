// What OnlyEmber falls back to, for arg-parity.test.mjs. Only its text is read.
export default class OnlyEmber extends Component<OnlyEmberSignature> {
  get size() {
    return this.args.size ?? 'lg';
  }

  <template>
    <div class="{{this.size}} {{or @align 'top'}}">{{@value}}</div>
    <Shared @hidden={{or @disabled false}} @open={{or @open false}} />
  </template>
}
