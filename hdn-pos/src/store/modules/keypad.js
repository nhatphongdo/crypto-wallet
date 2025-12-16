import { defaultMutations } from 'vuex-easy-access'
import easyAccessConf from '@config/vuexEasyAccess'

function initialState () {
  return {
    input: 0,
    inputText: '',
  }
}

export default {
  namespaced: true,
  state: initialState(),
  mutations:
  {
    resetStateData (state) {
      const newState = initialState()
      Object.assign(state, newState)
    },
    ...defaultMutations(initialState(), easyAccessConf)
  },
  actions:
  {
    tap ({state, getters, rootState, rootGetters, commit, dispatch}, input) {
      // console.log('state.input → ', state.input)
      // const precisionCorrection = 10 ** rootGetters['settings/currencyConfig'].precision
      // console.log('precisionCorrection → ', precisionCorrection)
      // const oldVal = Math.floor(state.input * precisionCorrection)
      // if (oldVal.toString().length >= 9) return
      // console.log('oldVal → ', oldVal)
      if (input === '.' && state.inputText.indexOf('.') >= 0) {
        return
      }
      const newVal = Number(state.inputText + input.toString()) // / precisionCorrection
      dispatch('set/input', newVal)
      dispatch('set/inputText', state.inputText + input.toString())
      // console.log('state.input → ', state.input)
    },
    clear ({state, getters, rootState, rootGetters, commit, dispatch}) {
      dispatch('set/input', 0)
      dispatch('set/inputText', '')
    },
    clearAll ({state, getters, rootState, rootGetters, commit, dispatch}) {
      dispatch('set/input', 0)
      dispatch('set/inputText', '')
      dispatch('cart/clearAll', {}, {root: true})
    },
    add ({state, getters, rootState, rootGetters, commit, dispatch}) {
      dispatch('cart/addItem', {
        prices: {[this.get('settings/currency')]: state.input}
      }, {root: true})
      dispatch('clear')
    },
    subtract ({state, getters, rootState, rootGetters, commit, dispatch}) {
      dispatch('cart/subtract', {
        prices: {[this.get('settings/currency')]: state.input}
      }, {root: true})
      dispatch('clear')
    },
  },
  getters:
  {
  }
}
