<template>
<div class="app-menu">
  <div class="_wrapper">
    <div
      v-for="(row, index) in menuItems"
      :key="'menu-' + index"
    >
      <div v-if="row.line" class="_line _row"></div>
      <div v-else class="_link _row">
        <router-link
          v-if="row.url && !row.func"
          :to="row.url"
          @click.native="set('modals/toggleMenu', false)"
        >
          {{ typeof row.name === "function" ? row.name() : row.name }}
        </router-link>
        <a
          v-if="row.href"
          :href="row.href"
          target="_blank"
          @click="set('modals/toggleMenu', false)"
        >
          {{ typeof row.name === "function" ? row.name() : row.name }}
        </a>
        <button
          v-if="!row.url && row.func"
          @click="row.func()"
        >
          {{ typeof row.name === "function" ? row.name() : row.name }}
        </button>
      </div>
    </div>
  </div>
</div>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import { LocalStorage, uid } from 'quasar'
import { stringify } from '../helpers/copyObj'

export default {
  components: {},
  props: [],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return { }
  },
  computed:
  {
    identifier () {
      // LocalStorage.remove('identifier')
      let identifier = LocalStorage.get.item('identifier')
      if (identifier) {
        identifier = JSON.parse(identifier)
      } else {
        identifier = {
          id: uid(),
          hash: '',
          walletLinked: false
        }
        LocalStorage.set('identifier', JSON.stringify(identifier))
      }
      return identifier
    },
    menuItems () {
      const items = [
        // {
        //   name: 'About Dappos',
        //   href: 'https://dappos.app'
        // },
        // {
        //   name: '',
        //   url: '',
        //   line: true
        // },
        // {
        //   name: 'Dappos Home',
        //   url: '/',
        //   hide: this.state.route.name !== 'signin'
        // },
        {
          name: this.$t('menu.transactionHistory'),
          func: _ => {
            this.set('modals/toggleMenu', false)
            return this.dispatch('modals/toggle', 'history')
          },
          // hide: this.get('user/isSignedOut')
        },
        {
          name: this.$t('menu.editItems'),
          func: _ => {
            this.set('modals/toggleMenu', false)
            return this.dispatch('modals/toggle', 'menulist.editAll')
          },
          // hide: this.get('user/isSignedOut')
        },
        {
          name: _ => {
            return this.identifier.walletLinked ? this.$t('menu.accountSettings') : this.$t('menu.importMerchantAccount')
          }, // this.get('user/isSignedIn') ? 'Account settings' : 'Currency',
          func: _ => {
            this.set('modals/toggleMenu', false)
            return this.identifier.walletLinked ? this.dispatch('modals/toggle', 'settings') : this.scan()
          },
          // hide: this.get('user/isSignedOut')
        },
        {
          name: this.$t('menu.help'),
          href: 'https://token.haladinar.io/wallet/poshelp.html'
        },
        {
          name: this.$t('menu.about'),
          href: 'https://token.haladinar.io/wallet/aboutus.html'
        },
        // {
        //   name: 'Signout',
        //   func: _ => { return this.dispatch('user/signOut') },
        //   hide: this.get('user/isSignedOut')
        // },
        // {
        //   name: 'Signup',
        //   url: '/signup',
        //   hide: this.get('user/isSignedIn')
        // },
        // {
        //   name: 'Signin',
        //   url: '/signin',
        //   hide: this.get('user/isSignedIn') || this.state.route.name === 'signin'
        // },
        // {
        //   name: '',
        //   url: '',
        //   line: true
        // },
        // {
        //   name: 'Feedback',
        //   href: 'mailto:hello@dappos.app'
        // },
      ]
      return items.filter(i => !i.hide)
    },
  },
  methods:
  {
    scan () {
      cordova.plugins.barcodeScanner.scan(
        (result) => {
          if (!result.cancelled) {
            const parts = result.text.split(';')
            // Set identifier
            const identifier = this.identifier
            const oldIdentifier = identifier.id
            identifier.id = parts[0]
            identifier.hash = parts[1]
            identifier.walletLinked = true
            this.set('settings/wallet.address', parts[0])
            LocalStorage.set('identifier', stringify(identifier))
            // Copy old settings from old identifier to new identifier
            if (LocalStorage.get.item((oldIdentifier || 'data_storage') + '_store.json')) {
              try {
                const state = JSON.parse(LocalStorage.get.item((oldIdentifier || 'data_storage') + '_store.json'))
                state.settings.wallet.address = parts[0]
                if (oldIdentifier !== identifier.id) {
                  // Merge with existed data
                  try {
                    const existedState = JSON.parse(LocalStorage.get.item((identifier.id || 'data_storage') + '_store.json'))
                    state.history.receits = existedState.history.receits
                    state.history.logs = existedState.history.logs
                  } catch (e) {
                    console.log(e)
                    state.history.receits = {}
                    state.history.logs = []
                  }
                }
                LocalStorage.set((identifier.id || 'data_storage') + '_store.json', stringify(state))
              } catch (err) {
              }
            }
            this.$q.dialog({
              title: this.$t('modal.alert'),
              message: this.$t('modal.restartContent'),
              preventClose: true,
              noBackdropDismiss: true,
              noEscDismiss: true
            }).then(() => {
              if (window.device.platform === 'iOS' && cordova.plugins) {
                cordova.plugins.exit()
              } else if (navigator.app) {
                navigator.app.exitApp()
              } else if (navigator.device) {
                navigator.device.exitApp()
              } else {
                window.close()
              }
            })
          }
        },
        (error) => {
          console.log(error)
          this.$q.notify(this.$t('error.scanQrFailed'))
        },
        {
          preferFrontCamera: false, // iOS and Android
          showFlipCameraButton: true, // iOS and Android
          showTorchButton: true, // iOS and Android
          torchOn: false, // Android, launch with the torch switched on (if available)
          saveHistory: true, // Android, save scan history (default false)
          prompt: this.$t('modal.qrPrompt'), // Android
          resultDisplayDuration: 500, // Android, display scanned text for X ms. 0 suppresses it entirely, default 1500
          formats: 'QR_CODE,PDF_417', // default: all but PDF_417 and RSS_EXPANDED
          orientation: 'portrait', // Android only (portrait|landscape), default unset so it rotates with the device
          disableAnimations: true, // iOS
          disableSuccessBeep: false // iOS and Android
        }
      )
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.app-menu
  pt 100px
  pb $space
  width 100vw
  height auto
// ._wrapper
//   pa xl
._row
  // my 1.8em
  py 1em
  px 1em
  &.selected
  &:hover
    background-color white
._link
  > *
    color $text-color
    font-size 1.2em
    display block
    width 100%
    text-align left
  a
    reset-a()
    cursor pointer
  button
    reset-button()
    cursor pointer
._line
  height 1px
  width 100%
  background-color $gray-light

</style>
