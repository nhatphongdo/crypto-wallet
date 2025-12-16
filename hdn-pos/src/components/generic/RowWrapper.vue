<template>
<div class="row-wrapper">
  <div class="_row-inner-wrapper">
    <slot />
  </div>
</div>
</template>

<script>
export default {
  components: {},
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

.row-wrapper
  // pl md
  // media-sm pl lg
  // px $space
  background-color white
  border-bottom 1px solid $border-color

._row-inner-wrapper
  // py sm
  // pr sm

</style>
