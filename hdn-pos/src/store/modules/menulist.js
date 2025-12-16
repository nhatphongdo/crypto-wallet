import { defaultMutations } from 'vuex-easy-access'
import copyObj from '@helpers/copyObj'
import { uid } from 'quasar'
// import merge from 'merge-anything'
import easyAccessConf from '@config/vuexEasyAccess'
import currencies from '../../config/currencyDefaults'

const defaultPrices = Object.keys(currencies)
  .reduce((carry, key) => {
    carry[key] = 0
    return carry
  }, {})

export function defaultItem () {
  return {id: uid(), name: '', icon: null, onlineIcon: null, count: 0, prices: copyObj(defaultPrices), new: true}
}

function testItems () {
  return {
    // '*': {name: '', icon: null, onlineIcon: null, prices: merge(defaultPrices, {usd: 0, jpy: 0})},
    // '_cookie': {name: 'Cookie', icon: '🍪', id: '_cookie', prices: merge(defaultPrices, {usd: 1, jpy: 100})},
    // '_coffee': {name: 'Coffee', icon: '☕', id: '_coffee', prices: merge(defaultPrices, {usd: 3, jpy: 300})},
    // '_latte': {name: 'Latte', icon: 'https://quasar-framework.org/images/quasar-logo.png', id: '_latte', prices: merge(defaultPrices, {usd: 5, jpy: 500})},
    // '_beer': {name: 'Beer', icon: '🍺', id: '_beer', prices: merge(defaultPrices, {usd: 5, jpy: 500})},
  }
}

function initialState () {
  return {
    items: testItems(),
    shortcutItems: {}
  }
}

export default {
  // vuex-easy-firestore config:
  // firestorePath: 'users/{userId}/menulist',
  // firestoreRefType: 'collection',
  // moduleName: 'user/menulist',
  // statePropName: 'items',
  // serverChange: {
  //   defaultValues: {prices: defaultPrices},
  // },
  namespaced: true,
  // module:
  state: initialState(),
  mutations:
  {
    ...defaultMutations(initialState(), easyAccessConf),
    resetStateData (state) {
      const newState = initialState()
      Object.assign(state, newState)
    },
    replaceMenulist (state, payload) {
      state.items = payload
    },
    updateState (state, payload) {
      Object.keys(payload).forEach(key => {
        this._vm.$set(state, key, payload[key])
      })
    },
    clearTestItems (state) {
      state.items = {}
    },
    addItem (state, item) {
      item = copyObj(item)
      this._vm.$set(
        state.items,
        item.id,
        item
      )
    },
    setItem (state, item) {
      if (!state.items[item.id]) return
      item = copyObj(item)
      this._vm.$set(
        state.items,
        item.id,
        item
      )
    },
    deleteItem (state, item) {
      if (!state.items[item.id]) return
      this._vm.$delete(state.items, item.id)
    },
    useItem (state, item) {
      if (!state.items[item.id]) return
      item = copyObj(item)
      ++item.count
      this._vm.$set(
        state.items,
        item.id,
        item
      )
    },
  },
  actions:
  {
    addItem ({state, getters, rootState, rootGetters, commit, dispatch}, item) {
      // const item = rootState.modals.menulist.adding.item
      delete item.new
      // dispatch('insert', item)
      // dispatch('modals/toggle', 'menulist.adding', {root: true})
      // dispatch('modals/menulist.resetNewItem', null, {root: true})
      commit('addItem', item)
    },
    setItem ({state, getters, rootState, rootGetters, commit, dispatch}, item) {
      commit('setItem', item)
    },
    deleteItem ({state, getters, rootState, rootGetters, commit, dispatch}, item) {
      commit('deleteItem', item)
    },
    useItem ({state, getters, rootState, rootGetters, commit, dispatch}, item) {
      commit('useItem', item)
    }
  },
  getters:
  {
    'items': (state, getters) => {
      return Object.keys(state.items)
        // .filter(id => id !== '*')
        .reduce((carry, id) => {
          carry[id] = state.items[id]
          return carry
        }, {})
    },
    'shorcuts': (state, getters) => {
      return Object.keys(state.items)
        // .filter(id => id !== '*')
        .sort((a, b) => {
          return state.items[b].count - state.items[a].count
        })
        .slice(0, 7)
        .reduce((carry, id) => {
          carry[id] = state.items[id]
          return carry
        }, {})
    }
  }
}
