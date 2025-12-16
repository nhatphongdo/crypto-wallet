<template>
<div class="flex _container">
  <h2 class="_title">{{ $t('label.inventory') }}</h2>
  <q-search
    :debounce="400"
    :clearable="true"
    v-model="searchTerm"
    color="green-14"
    :float-label="$t('label.searchItem')"
    :placeholder="$t('label.searchItem')"
    @input="searchChanged" />
  <div class="menu-list">
    <div class="_list">
      <transition-group
        leave-active-class="animated flipOutX"
        enter-active-class="animated flipInX"
      >
        <item-row
          v-for="(item, key) in items"
          :key="key"
          :item="item"
          class="_menu-list-row"
        />
      </transition-group>
    </div>
    <!-- <div class="_add">
      <add-btn class="_menu-list-row" />
    </div> -->
  </div>
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import ItemRow from './MenuList_ItemRow'
import AddBtn from './MenuList_AddBtn'

export default {
  components: { ItemRow, AddBtn },
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {
      searchTerm: ''
    }
  },
  computed:
  {
    items () {
      const list = this.get('menulist/items')
      return Object.keys(list)
        .filter(id => (!this.searchTerm || list[id].name.toLowerCase().indexOf(this.searchTerm.toLowerCase()) >= 0))
        .reduce((carry, id) => {
          carry[id] = list[id]
          return carry
        }, {})
    }
  },
  methods:
  {
    searchChanged (newVal) {
      this.searchTerm = newVal
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

._container
  flex-direction column
._title
  font-size 1.2em
  line-height 37px
  pa $space
  margin 0
  text-align center
  border-bottom 1px solid $border-color
  border-left 1px solid $border-color
  display none
  media-md display block
  media-maxheight $breakpoint-xs py sm
.menu-list
  width 100%
  height 100%
  flex 1
  background-color white
  border-radius $radius
  line-height 3
  overflow scroll
  ._list
    width 100%
  ._add
    width 100%
    height 100%
    > *
      border-bottom 1px solid $bg-light

.q-search
  px $space

</style>
