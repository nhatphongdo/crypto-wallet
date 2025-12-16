<template>
  <q-layout
    view="lhh Lpr lff"
    :class="`_layout js-page-offset page--${state.route.name}`"
    :style="{height: state.windowSize.height + 'px'}"
  >
    <q-layout-header :class="['_header', {'_elevate': elevateHeader}]">
      <q-toolbar
        :inverted="true"
        color="primary"
        class="_toolbar"
      >
        <button
          @click="dispatch('modals/toggleMenu')"
          flat dense
          aria-label="Menu"
          class="reset-button _menu-btn"
        >
          <img src="~assets/logo.png" class="_logo" alt="menu">
          <div class="q-ml-sm">
            mPOS
            <span :class="['_arrow']">
              <img src="~assets/down-arrow.svg" alt="" :class="[{rotated: state.modals.menu.opened}]" />
            </span>
          </div>
        </button>
        <info-cart v-if="!elevateHeader" />
        <info-wallet v-if="elevateHeader" />
      </q-toolbar>
    </q-layout-header>

    <q-page-container class="_page-wrapper">
      <router-view class="_page-wrapper" />
    </q-page-container>
  </q-layout>
</template>

<script>
import storeAccess from '@components/mixins/storeAccess'

export default {
  name: 'LayoutDefault',
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {}
  },
  methods:
  {
  },
  computed:
  {
    elevateHeader () {
      return (!this.get('modals/cart.cart.opened') &&
        (this.get('modals/menu.opened') || this.get('modals/menu.animating')))
    },
  },
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.q-layout-header
  box-shadow none
._layout
  background-color $bg
  margin 0 auto
  layout-app-size()
._page-wrapper
  height 100%
._header
  border none
._toolbar
  // px xl
  px $space
  mt sm
  mb xs
  background-color transparent
  border-bottom none
  justify-content space-between

._menu-btn
  display flex
  align-items center
  color: $text-color
  ._logo
    width 2em
._elevate
  z-index 5900
._arrow
  margin-left 5px
  img
    transition all .4s linear
.rotated
  transform rotate(180deg)

// .page--signin
//   background url('~assets/auth-background.jpg') no-repeat center center fixed
//   background-size cover

</style>
