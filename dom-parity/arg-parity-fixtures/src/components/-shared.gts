// What components that take SharedArgs fall back to, for arg-parity.test.mjs.
export default class Shared extends Component<SharedSignature> {
  <template>
    <div class="{{or @gap 'md'}}" hidden={{@hidden}}></div>
  </template>
}
