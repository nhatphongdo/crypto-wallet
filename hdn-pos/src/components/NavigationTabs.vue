<template>
<div class="navigation-tabs">
  <q-tabs
    v-model="state.navigationTab"
    color="transparent" text-color="gray-dark"
  >
    <q-tab
      name="keypad"
      default
      slot="title"
      class="_tab">
      <img src="~assets/pos-icon-selected.svg" alt="keypad" v-if="state.navigationTab == 'keypad'" />
      <img src="~assets/pos-icon.svg" alt="keypad" v-if="state.navigationTab != 'keypad'" />
    </q-tab>
    <q-tab
      name="menulist"
      slot="title"
      class="_tab">
      <img src="~assets/item-icon-selected.svg" alt="list" v-if="state.navigationTab == 'menulist'" />
      <img src="~assets/item-icon.svg" alt="list" v-if="state.navigationTab != 'menulist'" />
    </q-tab>
  </q-tabs>
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'

export default {
  components: {},
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return {} },
  computed:
  {
  },
  methods:
  {
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.navigation-tabs
  background $bg-light
  margin 0 $space 0 $space
  border-radius $border-radius $border-radius 0 0
  box-shadow 0 0 4px 2px rgba(0,0,0,0.25)
.q-tabs
  border-radius 0
._tab
  font-size 1.2em
  py md
  media-maxheight $breakpoint-xs py sm
  img
    media-maxheight $breakpoint-xs 'height' 30px

</style>
