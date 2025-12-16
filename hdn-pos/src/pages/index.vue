<template>
<q-page class="page-index" :style-fn="fixLayoutCSS">
  <div class="_navigation-tabs-wrapper"><navigation-tabs /></div>
  <div class="_background"></div>
  <div class="_bottom-part-wrapper">
    <keypad v-if="state.navigationTab === 'keypad' || this.tabletMode" class="_bottom-part" />
    <menu-list v-if="state.navigationTab === 'menulist' || this.tabletMode" class="_bottom-part" />
  </div>
  <div class="_info-total-wrapper"><info-total /></div>
  <q-window-resize-observable @resize="onResize" />
</q-page>
</template>

<script>
import storeAccess from '@components/mixins/storeAccess'

export default {
  name: 'index',
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {
      tabletMode: false
    }
  },
  computed:
  {
  },
  mounted () {
    this.onResize(this.state.windowSize)
  },
  methods:
  {
    onResize (size) {
      if (size.width >= 768) {
        this.tabletMode = true
      } else {
        this.tabletMode = false
      }
    },
    fixLayoutCSS (offset) {
      return ``
    },
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.page-index
  display flex
  flex-direction column
  background-color $bg-light
  // pa sm
._background
  width 100%
  height 76px
  background-color $bg
  display none
  media-md display block
  media-maxheight $breakpoint-xs 'height' 60px
._info-total-wrapper
  px $space
  pb $space
._navigation-tabs-wrapper
  background-color $bg
  media-md display none
  // pt sm
._bottom-part-wrapper
  flex 1
  display flex
  margin 0 $space $space $space
  border-radius 0 0 $border-radius $border-radius
  media-md border-radius $border-radius
  media-md mt -68px
  @media screen and (max-height: $breakpoint-xs) and (min-width: 768px)
    mt -53px
  background: #FFFFFF
  box-shadow: 0 2px 4px 2px rgba(0,0,0,0.25)
  overflow hidden
._bottom-part
  flex 1

</style>
