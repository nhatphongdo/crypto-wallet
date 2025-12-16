<template>
<div class="history">
  <h2>
    {{ $t('menu.transactionHistory') }}
    <q-btn :label="$t('label.pastLogs')" color="primary" size="md" @click="openPastLogs"></q-btn>
  </h2>
  <h3>{{ currentTime }}</h3>
  <div id="history-content" class="_wrapper">
    <history-receit-row
      v-for="receit in history"
      :receit="receit"
      :key="receit.id"
    />
  </div>
  <q-window-resize-observable @resize="onResize" />
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import HistoryReceitRow from './HistoryReceitRow'
export default {
  components: { HistoryReceitRow },
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return {} },
  mounted () {
    this.onResize(this.state.windowSize)
  },
  computed:
  {
    currentTime () {
      const now = new Date()
      return ('0' + (now.getMonth() + 1)).slice(-2) + '/' + now.getFullYear()
    },
    history () {
      return Object.values(this.state.history.receits)
        .sort((a, b) => {
          return b.created_at - a.created_at
        })
    }
  },
  methods:
  {
    openPastLogs () {
      this.set('modals/toggleMenu', false)
      return this.dispatch('modals/toggle', 'historylogs')
    },
    onResize (size) {
      if (!document.getElementById('history-content')) return
      const top = (document.getElementById('history-content').offsetTop || (56 + 55 + 50)) + 15
      document.getElementById('history-content').style.height = (size.height - top) + 'px'
    },
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.history
  ma 0 $space $space $space
  // pa xl
  border-radius $border-radius
  background-color white
  box-shadow: 0 0 4px 2px rgba(0,0,0,0.25)
  overflow hidden
  h2
    font-size 1.2em
    px $space
    pt $space
    line-height 40px
    button
      float right
      line-height 30px
  h3
    font-size 1em
    px $space
    border-bottom 1px solid $border-color
._wrapper
  overflow auto

</style>
