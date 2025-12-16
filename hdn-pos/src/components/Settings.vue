<template>
<div id="settings" class="settings">
  <h2>{{ $t('modal.settings') }}</h2>
  <div id="settings-content" class="_wrapper">
    <div class="_row">
      <div class="_title">{{ $t('label.currency') }}</div>
      <div class="_content">
        <q-btn-dropdown :label="get('settings/currencyLabel')" outline class="_currency">
          <!-- dropdown content -->
          <q-list link>
            <q-item
              v-for="(curr, key) in get('settings/availableCurrencies')"
              @click.native="set('settings/currency', key)"
              :key="`curr-dd-${key}`"
              v-close-overlay
            >
              <q-item-main>
                <q-item-tile label>{{ curr.label }}</q-item-tile>
              </q-item-main>
            </q-item>
          </q-list>
        </q-btn-dropdown>
      </div>
    </div>
    <div class="_row">
      <div class="_title">{{ $t('label.walletAddress') }}</div>
      <div class="_content _wallet">
        <q-input
          v-if="allowEditing"
          :value="get('settings/wallet.address')"
          @change="newVal => { set('settings/wallet.address', newVal) }"
          type="textarea"
          rows="2"
        />
        <div v-if="!allowEditing" class="_address">{{ get('settings/wallet.address') }}</div>
        <!-- todo: change with v-modal.lazy when it becomes available -->
        <!-- v-model.lazy="state.settings.wallet.address" -->
        <button v-if="!allowEditing" class="_button" @click="importCode">{{ $t('label.importAnotherMerchantCode') }}</button>
      </div>
    </div>
    <div class="_row">
      <div class="_title">{{ $t('label.requiredConfirmationCount') }}</div>
      <div class="_content _wallet">
        <div class="_info">
          {{ $t('label.requiredConfirmationCountDescription') }}
        </div>
        <q-slider
          :value="Number(state.settings.requiredConfirmationCount)"
          @change="val => { set('settings/requiredConfirmationCount', Number(val)) }"
          :min="1" :max="10"
          :step="1" label-always snap
        />
      </div>
    </div>
    <!-- <div class="_row">
      <div class="_title full-width">Network provider</div>
      <div class="_content _provider">
        <div class="_info">
          Select a network provider.
        </div>
        <q-btn-dropdown :label="get('settings/selectedNetworkLabel')" outline no-wrap>
          <q-list link>
            <q-item
              v-for="(curr, key) in get('settings/availableNetworks')"
              @click.native="selectNetwork(key)"
              :key="`netw-sel-${key}`"
              v-close-overlay
            >
              <q-item-main>
                <q-item-tile label>{{ curr.label }}</q-item-tile>
              </q-item-main>
            </q-item>
          </q-list>
        </q-btn-dropdown>
        <div v-if="addingCustomRPC" class="_adding-custom-rpc">
          <q-field
            label="URL"
            :label-width="2"
            helper="We currently only support Web Socket URLs."
          >
            <q-input v-model="customRPC.url" />
          </q-field>
          <q-field
            label="Name"
            :label-width="2"
          >
            <q-input v-model="customRPC.name" />
          </q-field>
          <button @click="addCustomRPC" class="o-btn">Add</button>
        </div>
      </div>
    </div> -->
  </div>
  <q-window-resize-observable @resize="onResize" />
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
    return {
      addingCustomRPC: false,
      customRPC: {name: '', url: ''},
      allowEditing: false,
      scanStep: 1
    }
  },
  mounted () {
    this.onResize(this.state.windowSize)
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
  },
  methods:
  {
    scan () {
      cordova.plugins.barcodeScanner.scan(
        (result) => {
          if (!result.cancelled) {
            const parts = result.text.split(';')
            // Verify with current identifier
            if (this.scanStep === 1) {
              if (this.identifier.hash !== parts[1]) {
                this.$q.dialog({
                  title: this.$t('modal.alert'),
                  message: this.$t('error.merchantNotMatched')
                })
              } else {
                // Proceed to step 2
                this.$q.dialog({
                  title: this.$t('modal.confirm'),
                  message: this.$t('error.merchantVerified'),
                  ok: this.$t('modal.proceed'),
                  cancel: this.$t('modal.cancel')
                }).then(() => {
                  this.scanStep = 2
                  this.scan()
                }).catch(() => {
                })
              }
            } else {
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
    },
    importCode () {
      this.$q.dialog({
        title: this.$t('modal.confirm'),
        message: this.$t('error.verifyPrompt'),
        ok: this.$t('modal.proceed'),
        cancel: this.$t('modal.cancel')
      }).then(() => {
        this.scanStep = 1
        this.scan()
      }).catch(() => {
      })
    },
    onResize (size) {
      if (!document.getElementById('settings-content')) return
      const top = (document.getElementById('settings-content').offsetTop || (56 + 55)) + 15
      document.getElementById('settings-content').style.height = (size.height - top) + 'px'
    },
    selectNetwork (net) {
      if (net === 'add') {
        this.addingCustomRPC = true
        return
      }
      this.set('settings/networkProvider.selected', net)
    },
    addCustomRPC () {
      this.set(
        'settings/networkProvider.customRPCs.*',
        {[this.customRPC.name]: this.customRPC.url}
      )
      this.set('settings/networkProvider.selected', this.customRPC.name)
      this.addingCustomRPC = false
      this.customRPC.name = ''
      this.customRPC.url = ''
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

.settings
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
  pa $space
._row
  mb lg
  display flex
  flex-wrap wrap
  align-items baseline
._title
  mt lg
  mr lg
  font-weight 500
._address
  font-weight 500
  overflow-wrap break-word
._content
  flex 1
._info
  font-size 0.8em
  color rgba(55,55,55,0.70)
  mb $space
._wallet
  width 100%
  flex auto
  mt md
._adding-custom-rpc
  mt md
  >*
    mb sm
._button
  color white
  background-color $primary
  width 100%
  height 40px
  font-size 0.9em
  pa 5px $space
  mt md
  border none
  border-radius 4px
  box-shadow 0 2px 4px 0 rgba(151,151,151,0.25)
  outline none
  user-select none

</style>
