<template>
<!-- <options-reveal
  :options="[{
    name: 'Delete',
    action () { return dispatch('cart/deleteItem', item) },
    style: 'background-color: red;',
  }]"
> -->
  <row-wrapper>
    <div class="_wrapper">
      <div class="_icon">
        <!-- <q-icon v-if="!item.icon" name="ion-list" class="_icon _generic"/>
        <span v-else-if="!item.icon.toLowerCase().startsWith('http')" class="_icon _emoji">{{ item.icon }}</span> -->
        <img :src="loadImage" alt="" />
      </div>
      <div class="_name">{{ item.name }}</div>
      <div class="_price">{{ price | money(get('settings/currencyConfig')) }}</div>
      <div class="_count">{{ item.count }}</div>
      <div class="_up" v-if="state.modals.cart.payment.stage === 1">
        <button @click="dispatch('cart/increment', item)" class="reset-button">+</button>
      </div>
      <div class="_down" v-if="state.modals.cart.payment.stage === 1">
        <button @click="decrease(item)" class="reset-button">—</button>
      </div>
      <div id="total" class="_total">{{ total | money(get('settings/currencyConfig')) }}</div>
      <div class="_delete">
        <button @click="dispatch('cart/deleteItem', item)" class="reset-button">
          <img src="~assets/delete-icon.svg" :alt="$t('label.delete')" />
        </button>
      </div>
      <!-- <div class="_nav" v-if="state.modals.cart.payment.stage === 1">
        <q-btn icon="ion-md-more" @click="dispatch('modals/cartMore', item)" class="_more" />
      </div> -->
    </div>
  </row-wrapper>
<!-- </options-reveal> -->
</template>

<script>
import storeAccess from '@mixins/storeAccess'

export default {
  components: {},
  props: ['item'],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return {} },
  computed:
  {
    loadImage () {
      if (!this.item.icon && !this.item.onlineIcon) return ''
      if (!this.item.icon && this.item.onlineIcon) return this.item.onlineIcon
      if (this.item.icon.toLowerCase().startsWith('http')) return this.item.icon
      window.requestFileSystem(
        window.LocalFileSystem.PERSISTENT, 0,
        (fileSys) => {
          fileSys.root.getFile(this.item.icon, {}, (entry) => {
            entry.file((file) => {
              var reader = new FileReader()
              reader.onloadend = (evt) => {
                this.$el.querySelector('._icon img').src = evt.target.result
              }
              reader.readAsDataURL(file)
            }, (e) => {
              this.$el.querySelector('._icon img').src = this.item.onlineIcon
            })
          }, (e) => {
            this.$el.querySelector('._icon img').src = this.item.onlineIcon
          })
        }, (e) => {
          this.$el.querySelector('._icon img').src = this.item.onlineIcon
        })
      return this.item.icon
    },
    price () {
      // cart items have a 'price' field assigned when they get added to the cart
      if (this.item.price || this.item.price === 0) return this.item.price
      const currentPrice = (this.item.prices && this.item.prices[this.get('settings/currency')])
      return (!currentPrice)
        ? 0
        : currentPrice
    },
    total () {
      // cart items have a 'price' field assigned when they get added to the cart
      if (this.item.price || this.item.price === 0) return this.item.price * this.item.count
      const currentPrice = (this.item.prices && this.item.prices[this.get('settings/currency')])
      const price = (!currentPrice)
        ? 0
        : currentPrice
      return price * this.item.count
    },
  },
  methods:
  {
    decrease (item) {
      this.dispatch('cart/decrement', item)
      if (item.count === 0) {
        this.dispatch('cart/deleteItem', item)
      }
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

._wrapper
  font-size 1em
  display grid
  grid-template-areas "icon name count up total" \
                      "icon price count down delete"
  grid-template-columns 45px auto 40px 40px 100px
  grid-auto-rows 40px
  // grid-gap .2em 1em
  grid-gap 0
  align-items center
  overflow hidden
._icon
  grid-area icon
  align-self flex-start
  text-align center
  padding-top 5px
  img
    max-width 30px
    max-height 30px
._count
  grid-area count
  align-self stretch
  display flex
  align-items center
  justify-content center
  // background-color $gray-light
  // py .4em
  // px .5em
  // border-radius $radius
  // color white
  font-weight 600
  // font-size .875em
  border-left 1px solid $border-color
._name
  grid-area name
  font-weight 500
  max-height 40px
  overflow hidden
._price
  grid-area price
  color $gray-medium
  // font-size .75em
._nav
  grid-area nav
._more
  font-size 1em
  color $gray-light
  // ml md
._up
  grid-area up
  align-self stretch
  display flex
  align-items center
  justify-content center
  border-left 1px solid $border-color
  border-bottom 1px solid $border-color
  background none
  outline none
  user-select none
._down
  grid-area down
  align-self stretch
  display flex
  align-items center
  justify-content center
  border-left 1px solid $border-color
  background none
  outline none
  user-select none
._total
  grid-area total
  align-self stretch
  display flex
  align-items center
  justify-content center
  border-left 1px solid $border-color
  color $gray-medium
  font-size 0.9em
  overflow hidden
._delete
  grid-area delete
  align-self stretch
  display flex
  align-items center
  justify-content center
  border-left 1px solid $border-color
  background none
  outline none
  user-select none

</style>
