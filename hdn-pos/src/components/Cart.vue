<template>
<div class="box">
  <h2 id="cart-title" class="_title">{{ $t('modal.shoppingCart') }} - {{ get('cart/totalCount') }} {{ $t('label.items') }}</h2>
  <div class="content" id="cart-content">
    <div class="cart" id="cart">
      <div>
        <transition-group
          leave-active-class="animated flipOutX"
        >
          <item-row
            v-for="(item, index) in state.cart.items"
            :item="item"
            :key="'c-' + index"
          />
        </transition-group>
        <row-wrapper class="_cashPay" v-if="state.cart.payInFiat > 0">
          <div class="_text">{{ $t('modal.paidWithCash') }}</div>
          <div class="_price">{{ state.cart.payInFiat | money(get('settings/currencyConfig')) }}</div>
          <div class="clear"></div>
        </row-wrapper>
        <row-wrapper class="_clear" v-if="state.modals.cart.payment.stage === 1">
          <button @click="dispatch('cart/clearAll')">{{ $t('label.clearAll') }}</button>
        </row-wrapper>
      </div>
    </div>
    <div id="checkout-button" class="_info-total-wrapper"><info-total /></div>
  </div>
  <div id="hidden-resizer" style="visibility: hidden"></div>
  <q-window-resize-observable @resize="onResize" />
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import ItemRow from './Cart_ItemRow'

export default {
  components: { ItemRow },
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return {} },
  computed:
  {
  },
  mounted () {
    this.onResize(this.state.windowSize)
  },
  methods:
  {
    onResize (size) {
      if (!document.getElementById('cart-content')) return
      const top = (document.getElementById('cart-content').offsetTop || (56 + 55)) + 15
      const bottom = document.getElementById('checkout-button').clientHeight || 67
      document.getElementById('cart').style.height = (size.height - top - bottom) + 'px'
    },
  }
}
</script>
<style lang="stylus" scoped>
@import '~styl/variables'

.box
  background-color $bg
._title
  font-size 1.2em
  pa $space
  margin 0 $space 0 $space
  border-radius $border-radius $border-radius 0 0
  background: #FFFFFF
  box-shadow: 0 0 4px 2px rgba(0,0,0,0.25)
  border-bottom 1px solid $border-color
.content
  background-color white
.cart
  margin 0 $space
  border-radius 0 0 $border-radius $border-radius
  background: #FFFFFF
  box-shadow: 0 2px 4px 2px rgba(0,0,0,0.25)
  overflow hidden
  > div
    height 100%
    overflow auto
._clear
  width 100%
  button
    reset-button()
    width 100%
    color $secondary
    py $space
    font-weight 500
._info-total-wrapper
  px $space
  pb $space
  mt $space
._cashPay
  ._text
    float left
    pl $space
    py $space
    font-weight 700
  ._price
    width 135px
    float right
    pr $space
    py $space
    border-left 1px solid $border-color
    text-align right
    color $primary
  .clear
    clear both

</style>
