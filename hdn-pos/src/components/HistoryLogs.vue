<template>
<div class="history-logs">
  <h2>{{ $t('modal.transactionHistoryLogs') }}</h2>
  <div id="history-log-content" class="_wrapper">
    <row-wrapper
      v-for="(key, index) in state.history.logs"
      :key="index">
      <div class="_row-wrapper">
        <div class="_time">{{ time(key) }}</div>
        <div class="_email">
          <q-btn color="positive" :label="$t('label.email')" @click="email(key)"></q-btn>
        </div>
        <div class="_delete">
          <q-btn color="negative" :label="$t('label.remove')" @click="remove(key)"></q-btn>
        </div>
      </div>
    </row-wrapper>
  </div>
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
export default {
  components: { },
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return {} },
  mounted () {
    this.onResize(this.state.windowSize)
  },
  computed:
  {
  },
  methods:
  {
    onResize (size) {
      if (!document.getElementById('history-log-content')) return
      const top = (document.getElementById('history-log-content').offsetTop || (56 + 55)) + 15
      document.getElementById('history-log-content').style.height = (size.height - top) + 'px'
    },
    time (id) {
      const parts = id.split('_')
      return parts[2].substr(0, 2) + '/' + parts[2].substr(2)
    },
    email (log) {
      this.dispatch('history/emailLog', log)
    },
    remove (log) {
      this.dispatch('history/removeLog', log)
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.history-logs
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
._row-wrapper
  font-size 1em
  display grid
  grid-template-areas "time email delete"
  grid-template-columns auto max-content max-content
  grid-auto-rows 50px
  grid-gap 0
  align-items center
  overflow hidden
  border-bottom solid 1px $border-color
._time
  grid-area time
  height 100%
  display flex
  align-items center
  px $space
  font-weight 600
  border-right solid 1px $border-color
._email
  grid-area email
  height 100%
  display flex
  align-items center
  px $space
  border-right solid 1px $border-color
._delete
  grid-area delete
  px $space

</style>
