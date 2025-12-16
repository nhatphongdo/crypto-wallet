<template>
<button class="menu-list-item" @click="dispatch('cart/addItem', item), flyToCart()">
  <div class="_wrapper">
    <div class="_name">
      <!-- <q-icon v-if="!item.icon" name="ion-list" class="_icon _generic"/> -->
      <!-- <span v-else-if="!item.icon.toLowerCase().startsWith('http')" class="_icon _emoji">{{ item.icon }}</span> -->
      <img :src="loadImage" alt="" />
      <span>{{ item.name }}</span>
    </div>
    <div class="_price">{{ price | money(get('settings/currencyConfig')) }}</div>
  </div>
</button>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import { fly, pop } from '@helpers/animejsWrapper'
import { uid } from 'quasar'
const Chance = require('chance')
const chance = new Chance()

export default {
  components: {},
  props: ['item'],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {
      id: uid(),
      emojiInt: 0,
      standardEmojis: ['📦', '🎈', '⭐️', '👍', '🏀']
    }
  },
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
                this.$el.querySelector('._name img').src = evt.target.result
              }
              reader.readAsDataURL(file)
            }, (e) => {
              this.$el.querySelector('._name img').src = this.item.onlineIcon
            })
          }, (e) => {
            this.$el.querySelector('._name img').src = this.item.onlineIcon
          })
        }, (e) => {
          this.$el.querySelector('._name img').src = this.item.onlineIcon
        })
      return this.item.icon
    },
    price () {
      const currentPrice = (this.item.prices && this.item.prices[this.get('settings/currency')])
      return (!currentPrice)
        ? 0
        : currentPrice
    },
    randomEmoji () {
      return this.standardEmojis[this.emojiInt]
    },
  },
  methods:
  {
    flyToCart () {
      const elCart = document.querySelector('.js-info-cart')
      const el = this.item.icon
        ? this.$el.children[0].children[0].children[0]
        : this.$el.children[0].children[0].children[1]
      fly({
        el: el,
        target: elCart,
        clone: true,
        hideAfter: true,
        startOffsetX: 0,
        startOffsetY: -80,
        innerHTML: (!this.item.icon) ? '📦' : this.item.icon
      }).then(_ => {
        pop({el: elCart})
        this.scrambleInt()
      })
    },
    scrambleInt () {
      this.emojiInt = chance.integer({ min: -0, max: this.standardEmojis.length - 1 })
    },
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.menu-list-item
  position relative
  pa 0
  ma 0
  background none
  border none
  outline none
  width 100%
  border-bottom 1px solid $border-color
  &:active
    box-shadow inset 2px 2px $bg-light
    padding-top 2px
    padding-left 2px
    margin-bottom -2px
    margin-right -2px
    z-index 1
._wrapper
  display flex
  justify-content space-between
  align-items center
  px $space
._name
  font-size 1em
  font-weight 500
  display flex
  align-items center
  text-align left
  ._icon._emoji
    mr sm
  ._icon._generic
    ml .1em
    mr sm
  img
    max-width 30px
    max-height 30px
    mr sm
._price
  font-size 1em
  color $gray-medium
._fly-icon
  position absolute
  top 0
  left 10%
  z-index 100000

</style>
