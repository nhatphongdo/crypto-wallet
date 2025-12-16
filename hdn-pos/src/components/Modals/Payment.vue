<template>
<div class="payment">
  <!-- TOP -->
  <div class="_wrapper-top">
    <button class="reset-button _close-button"
      @click="close">
      <img src="~assets/close-icon.svg" :alt="$t('modal.close')" />
    </button>
    <div class="_title">{{ $t('modal.paymentTitle') }}</div>
    <div v-if="!halfPaid" class="_price">
      {{ get('cart/valueFiat') | money(get('settings/currencyConfig')) }}
    </div>
    <div v-if="halfPaid" class="_price">
      {{ $t('modal.paymentReceived') }} {{ get('ethEvents/transactionsTotalValueConverted') }} / {{ get('cart/valueToken') }} {{ get('settings/selectedToken').toUpperCase() }}
    </div>
      <!-- :value="state.settings.selectedToken" -->
      <!-- @change="token => { set('settings/selectedToken', token) }" -->
      <!-- :options="selectableTokens" -->
    <q-btn-dropdown
      :disabled="halfPaid"
      class="_eth"
      :label="`${get('cart/valueToken')} ${get('settings/selectedToken').toUpperCase()} `"
      dense rounded
    >
      <q-list link>
        <q-item
          v-for="(token, key) in selectableTokens"
          @click.native="changeToken(token.value)"
          :key="`token-dd-${key}`"
          v-close-overlay
        >
          <q-item-main>
            <q-item-tile label class="flex items-baseline">
              <q-icon :name="token.icon" class="mr-sm" /> {{ token.sublabel }}
            </q-item-tile>
          </q-item-main>
        </q-item>
      </q-list>
      <!-- <q-icon name="" class="mr-sm" />{{ get('cart/valueEth') }} ETH -->
    </q-btn-dropdown>
    <div class="_cart-btn-wrapper" v-if="state.modals.cart.payment.stage > 1">
      <button
        @click="dispatch('modals/toggle', 'cart.cart')"
        class="_cart-btn"
      >{{ $t('modal.cart') }}</button>
    </div>
  </div>

  <!-- MIDDLE -->
  <div class="_wrapper-middle">
    <!-- Stage 1: Payment request (with QR) -->
    <div v-if="state.modals.cart.payment.stage === 1" class="_middle-inner">
      <canvas class="_qr" id="js-qr"></canvas>
    </div>
    <!-- Stage 2: Counting txn confirmations -->
    <div v-if="state.modals.cart.payment.stage === 2" class="_middle-inner">
      <div class="_confirmations">{{ confirmationCount }} {{ $t('modal.paymentConfirmations') }}</div>
      <div class="_emoji animation-flip-x">👀</div>
      <div class="_progress _watching">{{ $t('modal.paymentWatchingTransactions') }}</div>
    </div>
    <!-- Stage 3: Success! -->
    <div v-if="state.modals.cart.payment.stage === 3" class="_middle-inner">
      <div class="_confirmations">{{ confirmationCount }} {{ $t('modal.paymentConfirmations') }}</div>
      <div class="_emoji animation-half-rotation">✌️</div>
      <div class="_progress animation-appear _success">{{ $t('modal.paymentSuccess') }}</div>
    </div>
  </div>

  <!-- BOTTOM -->
  <div class="_wrapper-bottom">
    <div class="_address">{{ get('settings/wallet.address') }}</div>
    <div
      v-if="state.modals.cart.payment.stage === 1"
      class="_spinner"
    >
      <q-spinner-oval color="white" />
    </div>
    <div
      v-if="state.modals.cart.payment.stage !== 3"
      class="_paid-button"
    >
      <q-btn color="primary" :label="$t('modal.paidHdn')" @click="paid"></q-btn>
    </div>
    <!-- <div
      v-if="(state.modals.cart.payment.stage !== 1 && !fullyPaidNoConf)"
      class="_close"
    >
      <button
        @click="dispatch('modals/toggle', 'cart.payment')"
      >Close</button>
    </div>
    <div
      v-if="halfPaid && !fullyPaidNoConf"
      class="_close"
    >
      <button
        @click="dispatch('modals/toggle', 'cart.reallyClosePayment')"
      >Close</button>
    </div> -->
  </div>
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import _selectableTokens from '@config/selectableTokens'

export default {
  components: {},
  props: ['halfPaid', 'fullyPaidNoConf'],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {
      selectableTokens: Object.keys(_selectableTokens)
        .map(tokenKey => {
          return {
            icon: _selectableTokens[tokenKey].icon,
            label: tokenKey.toUpperCase(),
            sublabel: _selectableTokens[tokenKey].sublabel,
            value: tokenKey
          }
        })
    }
  },
  computed:
  {
    confirmationCount () {
      return this.get('ethEvents/watcherConfirmationCount')
    },
  },
  methods:
  {
    close () {
      if (this.state.modals.cart.payment.stage === 2 || (this.halfPaid && !this.fullyPaidNoConf)) {
        this.dispatch('modals/toggle', 'cart.reallyClosePayment')
      } else {
        this.dispatch('modals/toggle', 'cart.payment')
      }
    },
    changeToken (token) {
      this.set('settings/selectedToken', token)
      this.dispatch('modals/resetPaymentRequest')
      this.dispatch('modals/createPaymentRequest')
    },
    paid () {
      this.dispatch('ethEvents/paid', {}, {root: true})
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.payment
  background-color $bg-popup
  color white
  pa lg
  px 1.2em
._wrapper-top, ._wrapper-bottom, ._wrapper-middle
  display flex
  flex-direction column
  align-items center
  text-align center
  width 100%
// TOP
._wrapper-top
  position relative
  ._cart-btn-wrapper
    position absolute
    left 0
    top 0
    mr -.5em
    mt -.3em
    ._cart-btn
      reset-button()
      px md
      py xs
      font-size .75em
      border-radius 1em
      font-weight 500
      color $white-light
      background-color $white-extralight
._title
  // font-weight 600
  font-size 0.8em
  color rgba(255,255,255,0.80)
._close-button
  position absolute
  width 25px
  height 25px
  right 0
  top 0
._price
  font-weight 600
  font-size 1.5em
  mt sm
._eth
  mt xs
  font-size 0.875em
  color white
  display flex
  align-items baseline
  // background-color rgba(255, 255, 255, 0.15)
  background rgba(55,55,55,0.30)
  // font-weight 450
  px md
  py 0
.items-baseline
  align-items center
// MIDDLE
._wrapper-middle
  mt md
  color $gray-blueish
._middle-inner
  pa md
  height 12.125rem
  width 12.125rem
  background-color white
  border-radius $radius-big
  shadow-subtle()
  display flex
  flex-direction column
  justify-content space-between
._qr
  width 100% !important
  height auto !important
  opacity .7

._confirmations
  font-size .75em
._emoji
  font-size 5em
._progress
  mt -.5em
  font-weight 600
._watching
  font-size .9em
._success
  font-size 1.25em
  color $primary
// BOTTOM
._wrapper-bottom
  mt md
._address
  media-sm mt lg
  font-size .8em
  color rgba(255,255,255,0.80)
  width 100%
  word-wrap break-word
._spinner
  mt md
._close
  mt md
  button
    reset-button()
    color $white-light
._paid-button
  mt md

</style>
