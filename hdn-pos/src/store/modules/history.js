import { defaultMutations } from 'vuex-easy-access'
import easyAccessConf from '@config/vuexEasyAccess'
import copyObj from '@helpers/copyObj'
import { LocalStorage } from 'quasar'
import { parse as csvparse, stringify as csvstringify } from 'csv'
// import merge from 'merge-anything'

export function defaultReceit () {
  return {
    symbol: 'HDN',
    value: 0, // 0.012
    token: 0,
    fiat: 0, // 123123
    total: 0,
    fiatCurrency: null, // 'jpy'
    items: {},
    wallet: null,
    txns: [],
    confirmations: 0,
    created_at: (new Date()).getTime()
  }
}

// const dummyReceit = Object.assign(defaultReceit(), {
//   fiat: 1200,
//   fiatCurrency: 'jpy',
//   value: 80808080800808,
//   wallet: '0x20f201297e53f949e56e2dE5196Ea57f4E91DE0e',
//   items: JSON.parse(`{
//     "a6bf8482-02cb-cd35-ee50-224ba1c8d806":{"name":"Item","price":400,"id":"a6bf8482-02cb-cd35-ee50-224ba1c8d806","count":1},
//     "7HGW75P1JLJPAwTEHany":{"name":"HOT Coffee 😆","icon":"😎","id":"7HGW75P1JLJPAwTEHany","price":400,"count":2},
//     "JqXBBs9vHqEn53ZDN0OL":{"name":"Iced Coffee","icon":null,"id":"JqXBBs9vHqEn53ZDN0OL","price":400,"count":1}}
//   `),
//   txn: null,
//   confirmations: 0
// })

function initialState () {
  return {
    // receits: {'_dummy': dummyReceit},
    receits: {},
    logs: []
  }
}

function getOverview (history) {
  return Object.values(history.items)
    .reduce((carry, item, index) => {
      // const _item = `${item.name}×${item.count}`
      // const _item = `×${item.count} ${item.name}`
      const _item = `${item.count}x${item.name}`
      if (index === 0) return _item
      carry = carry + ', ' + _item
      return carry
    }, '')
}

function updateData (vue, state, item) {
  try {
    const identifier = JSON.parse(LocalStorage.get.item('identifier') || '{}')
    const time = new Date(item.created_at)
    let datastore = LocalStorage.get.item((identifier.id || 'data_storage') + '_History_' + ('0' + (time.getMonth() + 1)).slice(-2) + time.getFullYear())
    if (!datastore) {
      datastore = ''
    }
    csvparse(datastore, {
      comment: '#',
      columns: ['id', 'overview', 'time', 'cash', 'hdn', 'total'],
      from_line: 2,
      trim: true,
      skip_empty_lines: true
    }, (err, output) => {
      if (err) {
        console.log(err)
        return
      }
      // Add or update item
      let found = false
      for (const row in output) {
        if (output[row].id === item.id) {
          found = true
          output[row].overview = getOverview(item)
          const rowTime = new Date(item.created_at)
          output[row].time = rowTime.toLocaleDateString() + ' ' + rowTime.toLocaleTimeString()
          output[row].cash = item.total - item.fiat
          output[row].hdn = item.value
          output[row].total = item.total
          break
        }
      }
      if (!found) {
        const rowTime = new Date(item.created_at)
        output.push({
          id: item.id,
          overview: getOverview(item),
          time: rowTime.toLocaleDateString() + ' ' + rowTime.toLocaleTimeString(),
          cash: item.total - item.fiat,
          hdn: item.value,
          total: item.total
        })
      }

      // Write back
      csvstringify(output, {
        header: true,
        columns: {
          id: 'id',
          overview: 'overview',
          time: 'time',
          cash: 'cash',
          hdn: 'hdn',
          total: 'total'
        }
      }, (err, data) => {
        if (err) {
          console.log(err)
          return
        }
        const storageKey = (identifier.id || 'data_storage') + '_History_' + ('0' + (time.getMonth() + 1)).slice(-2) + time.getFullYear()
        LocalStorage.set(storageKey, data)
        vue.commit('history/logs', storageKey)
      })
    })
  } catch (err) {
    console.log(err)
  }
}

export default {
  // vuex-easy-firestore config:
  // firestorePath: 'users/{userId}/receits',
  // firestoreRefType: 'collection',
  // moduleName: 'history',
  // statePropName: 'receits',
  // sync: {
  //   insertHook: function (updateStore, doc, store) {
  //     updateStore(doc)
  //   },
  // },
  // serverChange: {
  //   defaultValues: merge(defaultReceit(), {created_at: '%convertTimestamp%'}),
  // },
  // module:
  namespaced: true,
  state: initialState(),
  mutations:
  {
    resetStateData (state) {
      const newState = initialState()
      Object.assign(state, newState)
    },
    ...defaultMutations(initialState(), easyAccessConf),
    addItem (state, item) {
      item = copyObj(item)
      item.created_at = (new Date()).getTime()
      this._vm.$set(
        state.receits,
        item.id,
        item
      )
      updateData(this, state, item)
    },
    setItem (state, item) {
      if (!state.receits[item.id]) return
      item = Object.assign(state.receits[item.id], item)
      this._vm.$set(
        state.receits,
        item.id,
        item
      )
      updateData(this, state, item)
    },
    logs (state, storageKey) {
      if (state.logs.indexOf(storageKey) === -1) {
        state.logs.push(storageKey)
        state.logs.sort((a, b) => {
          const m1 = parseInt(a.slice(-6).slice(0, 2))
          const y1 = parseInt(a.slice(-4))
          const m2 = parseInt(b.slice(-6).slice(0, 2))
          const y2 = parseInt(b.slice(-4))
          return (y2 * 12 + m2) - (y1 * 12 + m1)
        })
      }
    },
    removeLog (state, key) {
      LocalStorage.remove(key)
      if (state.logs.indexOf(key) > -1) {
        const idx = state.logs.indexOf(key)
        state.logs.splice(idx, 1)
      }
    },
    emailLog (state, key) {
      const log = LocalStorage.get.item(key)
      if (log) {
        window.requestFileSystem(window.TEMPORARY, 0, (fileSys) => {
          // The folder is created if doesn't exist
          const parts = key.split('_')
          const filename = parts[2].substr(0, 2) + parts[2].substr(2) + '.csv'
          fileSys.root.getFile(filename,
            { create: true, exclusive: false },
            (fileEntry) => {
              fileEntry.createWriter((fileWriter) => {
                fileWriter.onwriteend = () => {
                  window.plugins.socialsharing.shareViaEmail(
                    'Please find receipt in the attachment',
                    'Haladinar Receipt of ' + parts[2].substr(0, 2) + '/' + parts[2].substr(2),
                    null,
                    null,
                    null,
                    (fileEntry.toURI && fileEntry.toURI()) || null,
                    (result) => {
                      this.$q.dialog({
                        title: 'Success',
                        message: 'Email of receipts of ' + parts[2].substr(0, 2) + '/' + parts[2].substr(2) + ' is sent successfully.'
                      })
                    },
                    (error) => {
                      alert(error)
                      console.log(error)
                    })
                }

                fileWriter.onerror = (e) => {
                  console.log(e)
                }

                fileWriter.write(new Blob([log], { type: 'text/csv' }))
              })
            }, (e) => {
              console.log(e)
            })
        }, (e) => {
          console.log(e)
        })
      }
    },
  },
  actions:
  {
    addItem ({state, getters, rootState, rootGetters, commit, dispatch}, item) {
      commit('addItem', item)
    },
    setItem ({state, getters, rootState, rootGetters, commit, dispatch}, item) {
      commit('setItem', item)
    },
    removeLog ({state, getters, rootState, rootGetters, commit, dispatch}, key) {
      commit('removeLog', key)
    },
    emailLog ({state, getters, rootState, rootGetters, commit, dispatch}, key) {
      commit('emailLog', key)
    }
  },
  getters:
  {
  },
}
