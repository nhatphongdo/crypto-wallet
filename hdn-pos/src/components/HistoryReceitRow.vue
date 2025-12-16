<template>
  <row-wrapper>
    <button class="_history-item" @click="share">
      <div class="_row">
        <div class="_overview">{{ overview }}</div>
        <div class="_date">{{ date }}</div>
        <div class="_time">{{ time }}</div>
        <div class="_fiat">{{ (receit.total - receit.fiat) | money(get('settings/currencyConfig')) }}</div>
        <div class="_eth">{{ receit.value }} {{ receit.symbol }} ({{ receit.fiat | money(get('settings/currencyConfig')) }})</div>
        <div class="_total">{{ receit.total | money(get('settings/currencyConfig')) }}</div>
      </div>
    </button>
  </row-wrapper>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
// import { isDate } from 'is-what'

export default {
  components: {},
  props: ['receit'],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () { return {} },
  computed:
  {
    overview () {
      return Object.values(this.receit.items)
        .reduce((carry, item, index) => {
          // const _item = `${item.name}×${item.count}`
          // const _item = `×${item.count} ${item.name}`
          const _item = `${item.count}×${item.name}`
          if (index === 0) return _item
          carry = carry + ', ' + _item
          return carry
        }, '')
    },
    date () {
      if (this.receit.created_at) {
        return new Date(this.receit.created_at).toLocaleDateString()
      }
      return ''
    },
    time () {
      if (this.receit.created_at) {
        return new Date(this.receit.created_at).toLocaleTimeString()
      }
      return ''
    },
  },
  methods:
  {
    share () {
      const title = this.$t('label.yourReceiptDated') + ' ' + this.date + ', ' + this.time + '\n\n' +
        this.$t('label.description') + ': \n' + this.overview + '\n\n' +
        this.$t('label.totalAmount') + ': ' + this.$el.querySelector('._total').textContent + '\n\n' +
        this.$t('label.paidCash') + ': ' + this.$el.querySelector('._fiat').textContent + '\n' +
        this.$t('label.paid') + ' ' + this.$el.querySelector('._eth').textContent

      window.plugins.socialsharing.shareWithOptions({
        message: title, // not supported on some apps (Facebook, Instagram)
        subject: this.$t('label.receipt'), // fi. for email
        // files: ['', ''], // an array of filenames either locally or remotely
        // url: 'https://www.website.com/foo/#bar?a=b',
        // chooserTitle: 'Pick an app', // Android only, you can override the default share sheet title,
        // appPackageName: 'com.apple.social.facebook' // Android only, you can provide id of the App you want to share with
      },
      (result) => {
      },
      (error) => {
        console.log(error)
      })
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

// .history
._history-item
  width 100%
  background none
  border none
  outline none
  user-select none
._row
  px sm
  py sm
  display grid
  grid-template-areas "date overview fiat" \
                      "time overview eth" \
                      "null overview total"
  grid-template-columns 20% 1fr 20%
  grid-gap .2em 1em
  align-items top
  font-size .875em
._overview
  grid-area overview
._date
  grid-area date
  font-size .9em
  color $gray-dark
._time
  grid-area time
  font-size .9em
  color $gray-dark
._fiat
  grid-area fiat
  text-align right
  pt xs
._eth
  grid-area eth
  text-align right
  font-size .9em
  color $gray-light
._total
  grid-area total
  text-align right
  font-size 1em
  font-weight 600

</style>
