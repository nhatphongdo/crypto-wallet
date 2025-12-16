<template>
<edit-row v-if="isEditing" :item="item"
  :onSave="_ => { this.isEditing = false }" :onCancel="_ => {
    this.loadLocalImage()
    this.isEditing = false
  }" />
<row-wrapper v-else>
  <div class="_wrapper">
    <!-- <div class="_count">{{ item.count }}x</div> -->
    <div class="_icon">
      <!-- <q-icon v-if="!item.icon" name="ion-list" class="_icon _generic"/> -->
      <!-- <span v-else-if="!item.icon.toLowerCase().startsWith('http')" class="_icon _emoji">{{ item.icon }}</span> -->
      <img :src="loadImage" alt="" />
    </div>
    <div class="_name">
      <span>{{ item.name }}</span>
    </div>
    <div class="_price">
      {{ price | money(get('settings/currencyConfig')) }}
    </div>
    <div class="_edit">
      <button @click="edit()" class="reset-button">
        <img src="~assets/edit-icon.svg" alt="Edit" />
      </button>
    </div>
    <div class="_delete">
      <button @click="dispatch('menulist/deleteItem', item, {root: true})" class="reset-button">
        <img src="~assets/remove-icon.svg" alt="Delete" />
      </button>
    </div>
    <!-- <div class="_nav">
      <q-btn
        @click="dispatch('modals/menulistEdit', item.id)"
        icon="ion-md-more"
        class="_more"
      />
    </div> -->
  </div>
</row-wrapper>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import EditRow from './MenuListAddEdit_ItemRow'

export default {
  components: { EditRow },
  props: ['item'],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {
      isEditing: false
    }
  },
  computed:
  {
    loadImage () {
      if (!this.item.icon && !this.item.onlineIcon) return ''
      if (!this.item.icon && this.item.onlineIcon) return this.item.onlineIcon
      if (this.item.icon.toLowerCase().startsWith('http')) return this.item.icon
      this.loadLocalImage()
      return this.item.icon
    },
    price () {
      const currentPrice = (this.item.prices && this.item.prices[this.get('settings/currency')])
      return (!currentPrice)
        ? 0
        : currentPrice
    },
  },
  methods:
  {
    loadLocalImage () {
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
    },
    edit () {
      this.isEditing = true
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

._wrapper
  font-size 1em
  display grid
  grid-template-areas "icon name edit" \
                      "icon price delete"
  grid-template-columns 45px auto 35px
  grid-auto-rows 35px
  // grid-gap .2em 1em
  grid-gap 0
  align-items center
._count
  grid-area count
  background-color $gray-light
  py .2em
  px .33em
  border-radius $radius
  color white
  font-weight 500
._icon
  grid-area icon
  align-self flex-start
  text-align center
  padding-top 5px
  img
    max-width 30px
    max-height 30px
._name
  grid-area name
  display flex
  align-items center
  font-weight 500
  ._icon
    font-size 1.2em
  ._icon._emoji
    mr sm
  ._icon._generic
    ml .1em
    mr .7em
._price
  grid-area price
  color $gray-medium
  // font-size .75em
  // pl xl
._nav
  grid-area nav
._more
  font-size 1em
  color $gray-light
  // ml md
._edit
  grid-area edit
  align-self stretch
  display flex
  align-items center
  justify-content center
  border-left 1px solid $border-color
  border-bottom 1px solid $border-color
  button
    outline none
    user-select none
  img
    mt 5px
._delete
  grid-area delete
  align-self stretch
  display flex
  align-items center
  justify-content center
  border-left 1px solid $border-color
  button
    outline none
    user-select none
  img
    mt 5px

</style>
