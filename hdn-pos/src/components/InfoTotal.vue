<template>
<button
  @click="pay"
  :class="['info-total', 'o-btn', {'no-input': get('cart/valueTotal') <= 0}]"
>
  <img src="~assets/cart-icon.svg" alt="" />
  <div class="_text">{{ $t('label.checkout') }}</div>
  <!-- <div class="_price">
    <span>
      {{ (get('cart/valueFiatAnimation.frameVal') || get('cart/valueFiat')) | money(get('settings/currencyConfig')) }}
    </span>
  </div> -->
  <div class="_price">
    <span>
      {{ (get('cart/valueFiatAnimation.frameVal') || get('cart/valueFiat')) | money(get('settings/currencyConfig')) }}
    </span>
  </div>
  <div class="_text">&nbsp;{{ $t('label.withHdn') }}, </div>
  <div class="_price">
    <span>
      {{ get('cart/payInFiat') | money(get('settings/currencyConfig')) }}
    </span>
  </div>
  <div class="_text">&nbsp;{{ $t('label.inCash') }}</div>
</button>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import { uid } from 'quasar'

export default {
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  mounted () {
    this.dispatch('cart/initializeTotalAmountAnimation')
  },
  computed:
  {
    watchCountup: {
      get () {
        return (!this.get('cart/valueFiatAnimation'))
          ? 0
          : this.get('cart/valueFiatAnimation.frameVal')
      },
      set () {}
    },
  },
  methods:
  {
    pay () {
      // if (!this.get('cart/valueFiat')) return
      if (!this.get('cart/valueTotal')) return
      if (this.get('cart/valueFiat') && !this.state.settings.wallet.address) return this.dispatch('modals/toggle', 'wallet.noAddressFound')
      if (this.get('cart/valueFiat')) {
        this.dispatch('modals/toggle', 'cart.payment')
      } else {
        // Pay all in cash
        this.dispatch('cart/createPaymentRequest', null, {root: true})
          .then(selectedToken => {
            this.dispatch('history/addItem', Object.assign(this.get('cart/paymentRequest'), {id: uid()}), {root: true})
            this.dispatch('keypad/clearAll', {}, {root: true})
            this.$q.notify({
              message: this.$t('label.checkoutCompleted'),
              timeout: 1500,
              type: 'positive',
              avatar: '/assets/victory.svg'
            })
          })
      }
    },
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.info-total
  width 100%
  font-weight 600
  border-radius $border-radius
  background-color $bg
  border 1px solid $bg
  box-shadow 0 2px 3px 0 rgba(0,0,0,0.25)
  media-maxwidth $breakpoint-xs font-size 0.8em !important
  user-select none
  outline none
  &.no-input
    background-color $gray-light
    border-color $gray-light
  img
    margin-right $sm-space
    height 20px
._price
  ml sm
  input
    background none
    border none
    outline none
    color white
    text-align right

</style>
