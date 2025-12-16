<template>
<row-wrapper>
  <div class="_wrapper">
    <div class="_icon">
      <button @click="imagePicker" class="reset-button">
        <img :src="loadImage" alt="" />
      </button>
    </div>
    <div class="_name">
      <q-input
        :float-label="$t('label.name')"
        v-model="item.name"
        @keydown.enter-strict.prevent="focusPrice"
        @focus="scrollToMe"
        type="text"
        autofocus
        required
      />
    </div>
    <div class="_price">
      <q-input
        :float-label="$t('label.price')"
        @keydown.enter-strict.prevent="save"
        @focus="scrollToMe"
        v-model="itemPriceComputed"
        type="number"
        :prefix="get('settings/currencyConfig').prefix"
        :decimals="get('settings/currencyConfig').precision"
        required
      />
    </div>
    <div class="_buttons">
      <q-btn @click="save()" :loading="saving" class="reset-button _save" :label="$t('modal.save')">
        <q-spinner-hourglass slot="loading" size="20px" />
      </q-btn>
      <q-btn @click="cancel()" class="reset-button _cancel" :label="$t('modal.cancel')"></q-btn>
    </div>
  </div>
</row-wrapper>
</template>

<script>
import storeAccess from '@mixins/storeAccess'
import FileDriver from '../../plugins/filedriver'
import { LocalStorage } from 'quasar'

document.addEventListener('deviceready', onDeviceReady, false)
function onDeviceReady () {
}

export default {
  components: {},
  props: ['item', 'onSave', 'onCancel'],
  mixins: [ storeAccess ],
  // ⤷ get(path)  set(path, val)  commit(path, val)  dispatch(path, val)  state
  data () {
    return {
      iconChanged: false,
      saving: false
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
    itemPriceComputed: {
      get () {
        const val = this.item && this.item.prices ? this.item.prices[this.state.settings.currency] : 0
        return (!val) ? '' : val
      },
      set (val) {
        if (this.item && this.item.prices) {
          this.item.prices[this.state.settings.currency] = val
        }
      }
    }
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
    focusPrice () {
      this.$el.querySelector('._price input').focus()
    },
    scrollToMe () {
      this.$el.parentElement.scrollIntoView(true)
    },
    save () {
      if (!this.item.prices[this.state.settings.currency]) return
      this.saving = true
      if (this.iconChanged) {
        this.iconChanged = false
        window.requestFileSystem(
          window.LocalFileSystem.PERSISTENT, 0,
          (fileSys) => {
            fileSys.root.getFile(this.item.icon, {}, (entry) => {
              entry.file((file) => {
                var reader = new FileReader()
                reader.onloadend = async (evt) => {
                  try {
                    const identifier = JSON.parse(LocalStorage.get.item('identifier') || '{}')
                    const filedriver = new FileDriver()
                    await filedriver.write(identifier.id, file.name, evt.target.result, (result) => {
                      this.item.onlineIcon = 'https://ipfs.io/ipfs/' + result.hash
                      if (this.item.new) {
                        this.dispatch('menulist/addItem', this.item, {root: true})
                      } else {
                        this.dispatch('menulist/setItem', this.item, {root: true})
                      }
                      this.saving = false
                      return this.onSave()
                    }, (err) => {
                      console.log(err)
                      this.$q.notify('Cannot save image. Please check your Internet connection.')
                      this.saving = false
                    })
                  } catch (err) {
                    console.log(err)
                    this.$q.notify('Cannot save image. Please check your Internet connection.')
                    this.saving = false
                  }
                }
                reader.readAsArrayBuffer(file)
              }, (e) => {
                this.$q.notify('Cannot save image. Please check your Internet connection.')
                this.saving = false
              })
            })
          }, (e) => {
            this.$q.notify('Cannot save image. Please check your Internet connection.')
            this.saving = false
          })
      } else {
        if (this.item.new) {
          this.dispatch('menulist/addItem', this.item, {root: true})
        } else {
          this.dispatch('menulist/setItem', this.item, {root: true})
        }
        this.saving = false
        return this.onSave()
      }
    },
    cancel () {
      return this.onCancel()
    },
    imagePicker () {
      if (!navigator.camera) return
      navigator.camera.getPicture(
        data => { // on success
          window.resolveLocalFileSystemURL(data, this.resolveOnSuccess, this.resolveOnError)
        },
        () => { // on fail
          this.$q.notify('Could not load image file.')
        },
        {
          // camera options
          quality: 100,
          sourceType: 0,
          allowEdit: true,
          targetWidth: 200,
          targetHeight: 200,
          correctOrientation: true,
        }
      )
    },
    resolveOnSuccess (entry) {
      window.requestFileSystem(window.LocalFileSystem.PERSISTENT, 0, (fileSys) => {
        // The folder is created if doesn't exist
        fileSys.root.getDirectory('io.haladinar.pos',
          { create: true, exclusive: false },
          (directory) => {
            const filename = this.item.id + '.jpg'
            entry.moveTo(directory, filename, (file) => {
              this.item.icon = file.fullPath
              this.iconChanged = true
              this.loadLocalImage()
            }, (e) => {
              this.resolveOnError(e)
            })
          }, (e) => {
            this.resolveOnError(e)
          })
      }, (e) => {
        this.resolveOnError(e)
      })
    },
    successMove (entry) {
      alert(entry)
    },
    resolveOnError (error) {
      alert(error)
    }
  }
}
</script>

<style lang="stylus" scoped>
@import '~styl/variables'

._wrapper
  font-size 1em
  display grid
  grid-template-areas "icon name price" \
                      "icon buttons buttons"
  grid-template-columns 45px minmax(100px, auto) minmax(100px, 20%)
  grid-auto-rows 50px
  // grid-gap .2em 1em
  grid-gap 5px
  align-items center
._icon
  grid-area icon
  align-self flex-start
  mt 10px
  ml 5px
  button
    width 40px
    height 40px
    display flex
    align-items center
    justify-content center
    pa 0 !important
    border-radius 4px
    border 1px solid rgba(151,151,151,0.50)
    box-shadow 0 0 4px 0 $bg
    outline none
    user-select none
  img
    max-width 30px
    max-height 30px
._name
  grid-area name
  display flex
  align-items center
  font-weight 500
  .q-input
    width 100%
._price
  grid-area price
  mr 5px
._nav
  grid-area nav
._buttons
  grid-area buttons
  text-align right
  button
    color white
    height 30px
    font-size 0.9em
    pa 5px $space
    mr 5px
    border none
    border-radius 4px
    box-shadow 0 2px 4px 0 rgba(151,151,151,0.25)
    outline none
    user-select none
._save
  background-color $primary
._cancel
  background $secondary

</style>
