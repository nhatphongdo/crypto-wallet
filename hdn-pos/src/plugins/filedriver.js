import { LocalStorage } from 'quasar'
import { stringify } from '../helpers/copyObj'
const ipfsAPI = require('ipfs-api')
const ipfs = ipfsAPI('/ip4/18.136.34.91/tcp/5001')

export default class FileDriver {
  async write (path, file, data, successCallback, errorCallback) {
    // Save to IPFS
    if (path) {
      try {
        if (file) {
          // Save normal file
          await ipfs.files.write('/' + path + '/' + file, Buffer.from(data),
            {
              create: true,
              truncate: true,
              parents: true
            })
          const result = await ipfs.files.stat('/' + path + '/' + file)
          successCallback && successCallback(result)
          return
        } else {
          // Save database file
          // Encrypt data
          await ipfs.files.write('/' + path + '/store.json', Buffer.from(data),
            {
              create: true,
              truncate: true,
              parents: true
            })
          const result = await ipfs.files.stat('/' + path + '/store.json')
          successCallback && successCallback(result)
          return
        }
      } catch (err) {
        console.log(err)
        alert(err)
        errorCallback && errorCallback(err)
        return
      }
    }
    successCallback && successCallback()
  }

  async read (path, file, successCallback, errorCallback) {
    if (path) {
      try {
        const result = await ipfs.files.read('/' + path + '/' + (file || 'store.json'))
        if (!file) {
          // If read database file then save to local
          const onlineStore = JSON.parse(result.toString('utf8'))
          let localStore = {}
          try {
            localStore = JSON.parse(LocalStorage.get.item(path + '_store.json')) || { settings: { wallet: { address: null } } }
          } catch (err) {
            localStore = { settings: { wallet: { address: null } } }
          }
          localStore.menulist = Object.assign(localStore.menulist, onlineStore.menulist)
          localStore.settings.wallet = Object.assign(localStore.settings.wallet, onlineStore.settings.wallet)
          let identifier = LocalStorage.get.item('identifier')
          if (identifier) {
            identifier = JSON.parse(identifier)
          } else {
            identifier = {
              walletLinked: false
            }
          }
          if (identifier.walletLinked) {
            localStore.settings.wallet.address = path
          }
          LocalStorage.set(path + '_store.json', stringify(localStore))
          console.log('Synced')
        } else {
          // Otherwise, just return file content
          successCallback && successCallback(result)
          return
        }
      } catch (err) {
        console.log(err)
        if (!file) {
          let localStore = {}
          try {
            localStore = JSON.parse(LocalStorage.get.item(path + '_store.json')) || { settings: { wallet: { address: null } } }
          } catch (err) {
            localStore = { settings: { wallet: { address: null } } }
          }
          let identifier = LocalStorage.get.item('identifier')
          if (identifier) {
            identifier = JSON.parse(identifier)
          } else {
            identifier = {
              walletLinked: false
            }
          }
          if (identifier.walletLinked) {
            localStore.settings.wallet.address = path
          }
          LocalStorage.set(path + '_store.json', stringify(localStore))
        }
      }
    }
    successCallback && successCallback(LocalStorage.get.item((path || 'data_storage') + '_store.json'))
  }
}
