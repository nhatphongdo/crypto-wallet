<template>
<div class="no-address-found">
  <div class="_wrapper-top">
    <div class="_title">{{ $t('modal.noAddressTitle') }}</div>
    <div v-html="$t('modal.noAddressContent')">
    </div>
  </div>
  <div class="_wrapper-bottom">
    <button @click="dispatch('modals/toggle', 'wallet.noAddressFound')" class="_close">{{ $t('modal.close') }}</button>
  </div>
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'

export default {
  components: {},
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return { overwritten: false } },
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

.no-address-found
  font-size 1em
._wrapper-top, ._wrapper-bottom
  pa lg
._wrapper-top
  display flex
  flex-direction column
  align-items center
  text-align center
  width 100%
._wrapper-top
  border-bottom 1px solid $gray-medium
._title
  font-weight 600
  mb lg
._wrapper-bottom
  display flex
  justify-content flex-end
._close
  reset-button()
  color $primary

</style>
