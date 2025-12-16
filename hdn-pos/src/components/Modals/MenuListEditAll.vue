<template>
<div class="menu-list-edit-all">
  <h2>Edit Items</h2>
  <q-search
    :debounce="400"
    :clearable="true"
    v-model="searchTerm"
    color="green-14"
    :float-label="$t('label.searchItem')"
    :placeholder="$t('label.searchItem')"
    @input="searchChanged" />
  <div id="items-content" class="_wrapper">
    <!-- <options-reveal
      v-for="(item, key) in get('user/menulist/items')"
      :key="key"
      :options="[{
        name: 'Delete',
        action () { return dispatch('user/menulist/delete', key) },
        style: 'background-color: red;',
      }]"
    > -->
      <transition-group
        leave-active-class="animated flipOutX"
        enter-active-class="animated flipInX"
      >
        <item-row
          v-for="(item, key) in items"
          :key="key"
          :item="item"
          class="_item-row"
        />
      </transition-group>
    <!-- </options-reveal> -->
    <transition-group
      leave-active-class="animated flipOutX"
      enter-active-class="animated flipInX"
    >
      <edit-row key="add-row" v-if="isAdding" :onSave="_ => { this.isAdding = false }" :onCancel="_ => { this.isAdding = false }" :item="this.addingItem" />
    </transition-group>
    <row-wrapper class="_add" v-if="!isAdding" key="add-button">
      <add-btn class="_menu-list-row" :onClick="_ => { onAdd() }"/>
    </row-wrapper>
  </div>
  <q-window-resize-observable @resize="onResize" />
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import ItemRow from './MenuListEditAll_ItemRow'
import EditRow from './MenuListAddEdit_ItemRow'
import AddBtn from '../MenuList_AddBtn'
import { defaultItem } from '@modules/menulist'

export default {
  components: { ItemRow, EditRow, AddBtn },
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {
      isAdding: false,
      addingItem: defaultItem(),
      searchTerm: ''
    }
  },
  mounted () {
    this.onResize(this.state.windowSize)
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
    onResize (size) {
      if (!document.getElementById('items-content')) return
      const top = (document.getElementById('items-content').offsetTop || (56 + 55 + 56)) + 15
      document.getElementById('items-content').style.height = (size.height - top) + 'px'
    },
    defaultItem () {
      return defaultItem()
    },
    onAdd () {
      this.addingItem = defaultItem()
      this.isAdding = true
    },
    searchChanged (newVal) {
      this.searchTerm = newVal
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.menu-list-edit-all
  ma 0 $space $space $space
  // pa xl
  border-radius $border-radius
  background-color white
  box-shadow: 0 0 4px 2px rgba(0,0,0,0.25)
  overflow hidden
  h2
    font-size 1.2em
    pa $space
    border-bottom 1px solid $border-color
._wrapper
  overflow auto
  // pa $space
._menu-list-row
  py md

.q-search
  px $space

</style>
