<template>
<div class="keypad-keys">
  <div class="_keys">
    <button @click="dispatch('keypad/tap', 7)">7</button>
    <button @click="dispatch('keypad/tap', 8)">8</button>
    <button @click="dispatch('keypad/tap', 9)">9</button>
    <button @click="dispatch('keypad/clearAll')" class="text-gray-medium">AC</button>
    <button @click="dispatch('keypad/tap', 4)">4</button>
    <button @click="dispatch('keypad/tap', 5)">5</button>
    <button @click="dispatch('keypad/tap', 6)">6</button>
    <button @click="dispatch('keypad/clear')" class="text-gray-medium">C</button>
    <button @click="dispatch('keypad/tap', 1)">1</button>
    <button @click="dispatch('keypad/tap', 2)">2</button>
    <button @click="dispatch('keypad/tap', 3)">3</button>
    <button @click="subtract()"
      :class="['_subtract js-fly-keypad-subtract', {'secondary': state.keypad.input}]">
      <div class="js-keypad-fly-target-minus"></div>
      —
      <br />
      <span>{{ $t('label.cash') }}</span>
    </button>
    <button @click="dispatch('keypad/tap', 0)">0</button>
    <button @click="dispatch('keypad/tap', '.')">.</button>
    <button @click="add()"
      :class="['_add js-fly-keypad-add large', {'primary': state.keypad.input}]">
      <div class="js-keypad-fly-target"></div>
      +
      <!-- <q-icon
        name="ion-add"
        size="1.3em"
        :color="(state.keypad.input) ? 'primary' : 'gray-medium'"
        class="js-fly-keypad-add"
      /> -->
    </button>
    <button
      v-for="(item, key) in shortcuts"
      :key="key"
      :item="item"
      :id="'b-' + key"
      @click="dispatch('cart/addItem', item), flyToCart('b-' + key, item)" class="item large">
      <img v-if="item.icon || item.onlineIcon" alt="" />
      <span>{{ item.name }}</span>
    </button>
  </div>
  <q-window-resize-observable @resize="onResize" />
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import { fly, pop } from '@helpers/animejsWrapper'

export default {
  components: {},
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return {} },
  mounted () {
    this.onResize(this.state.windowSize)
    this.refresh()
  },
  computed:
  {
    shortcuts () {
      return this.get('menulist/shorcuts')
    }
  },
  watch: {
    shortcuts (newItem, oldItem) {
      this.refresh()
    }
  },
  methods:
  {
    refresh () {
      let count = 0
      for (var key in this.shortcuts) {
        this.loadImage('b-' + key, this.shortcuts[key])
        ++count
      }

      let maxShowLines = 4
      if (this.state.windowSize.height >= 1199) {
        maxShowLines = 8
      } else if (this.state.windowSize.height > 991) {
        maxShowLines = 7
      } else if (this.state.windowSize.height > 767) {
        maxShowLines = 6
      } else if (this.state.windowSize.height > 575) {
        maxShowLines = 5
      }

      if (count === 0) {
        document.querySelectorAll('.keypad-keys ._keys button').forEach((element) => {
          element.style.height = '25%'
        })
      } else if (count > 6) {
        document.querySelectorAll('.keypad-keys ._keys button').forEach((element) => {
          element.style.height = 100.0 / Math.min(maxShowLines, 8) + '%'
        })
      } else if (count > 4) {
        document.querySelectorAll('.keypad-keys ._keys button').forEach((element) => {
          element.style.height = 100.0 / Math.min(maxShowLines, 7) + '%'
        })
      } else if (count > 2) {
        document.querySelectorAll('.keypad-keys ._keys button').forEach((element) => {
          element.style.height = 100.0 / Math.min(maxShowLines, 6) + '%'
        })
      } else if (count > 0) {
        document.querySelectorAll('.keypad-keys ._keys button').forEach((element) => {
          element.style.height = 100.0 / Math.min(maxShowLines, 5) + '%'
        })
      }
    },
    loadImage (elementId, item) {
      if (!item.icon && !item.onlineIcon) return ''
      if (!item.icon && item.onlineIcon) return item.onlineIcon
      if (item.icon.toLowerCase().startsWith('http')) {
        document.getElementById(elementId).querySelector('img').src = item.icon
      }
      window.requestFileSystem(
        window.LocalFileSystem.PERSISTENT, 0,
        (fileSys) => {
          fileSys.root.getFile(item.icon, {}, (entry) => {
            entry.file((file) => {
              var reader = new FileReader()
              reader.onloadend = (evt) => {
                document.getElementById(elementId).querySelector('img').src = evt.target.result
              }
              reader.readAsDataURL(file)
            }, (e) => {
              document.getElementById(elementId).querySelector('img').src = item.onlineIcon
            })
          }, (e) => {
            document.getElementById(elementId).querySelector('img').src = item.onlineIcon
          })
        }, (e) => {
          document.getElementById(elementId).querySelector('img').src = item.onlineIcon
        })
    },
    onResize (size) {
    },
    add () {
      if (!this.get('keypad/input')) return
      this.dispatch('keypad/add')
      this.flyToTotal(true)
    },
    subtract () {
      if (!this.get('keypad/input')) return
      this.dispatch('keypad/subtract')
      this.flyToTotal(false)
    },
    flyToTotal (fromPlus) {
      const el = fromPlus ? document.querySelector('.js-keypad-fly-target') : document.querySelector('.js-keypad-fly-target-minus')
      const elCart = document.querySelector('.js-info-cart')
      fly({
        el: el,
        target: elCart,
        clone: true,
        hideAfter: true,
        startOffsetY: -80,
        startOffsetX: -30,
        innerHTML: fromPlus ? '📦' : '💵'
      }).then(_ => {
        pop({el: elCart})
      })
    },
    flyToCart (elementId, item) {
      const elCart = document.querySelector('.js-info-cart')
      const el = item.icon
        ? document.getElementById(elementId).querySelector('img')
        : document.getElementById(elementId).querySelector('span')
      fly({
        el: el,
        target: elCart,
        clone: true,
        hideAfter: true,
        startOffsetX: el.clientWidth / 2 - 40,
        startOffsetY: -80,
        innerHTML: (!item.icon) ? '📦' : item.icon
      }).then(_ => {
        pop({el: elCart})
      })
    },
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.keypad-keys
  display flex
  ._keys
    flex 1
    z-index 2
    height inherit
    width 100%
    display flex
    flex-flow row wrap
    justify-content space-between
    button
      width 25%
      height calc(100% / 7)
      media-minheight $breakpoint-lg 'height' calc(100% / 8)
      media-maxheight $breakpoint-md 'height' calc(100% / 6)
      media-maxheight $breakpoint-sm 'height' 20%
      media-maxheight $breakpoint-xs 'height' 25%
      font-size 2em
      media-maxheight $breakpoint-xs font-size 1.6em
      pa 0
      display flex
      justify-content center
      align-items center
      text-align center
      background-color white
      border none
      border-top 1px solid $border-color
      border-right 1px solid $border-color
      outline none
      z-index 3
      user-select none
      &.large
        width 50%
      &:active
        box-shadow inset 2px 2px $bg-light
        padding-top 2px
        padding-left 2px
        z-index 1
      &.primary
        color $primary
        background-color #f0f1f2 !important
      &.secondary
        color $secondary
        background-color #f0f1f2 !important
      &.item
        px sm
        font-size 1.4em
        media-maxwidth $breakpoint-xs font-size 1.2em
      img
        height 36px
        margin-right $sm-space

// ._C
// ._add
._subtract
  flex-flow column wrap
._subtract span
  font-size 0.6em

</style>
