// import createEasyFirestore from 'vuex-easy-firestore'
import createEasyAccess from 'vuex-easy-access'
import easyAccessConf from '@config/vuexEasyAccess'
// store root
import initialState from './state'
import getters from './getters'
import mutations from './mutations'
import actions from './actions'
// modules
// import priceapi from '@modules/priceapi'
import cart from '@modules/cart'
import keypad from '@modules/keypad'
import wallet from '@modules/wallet'
import ethEvents from '@modules/ethEvents'
import modals from '@modules/modals'
import user from '@modules/user'
// import _template from '@modules/_template'
// easy firestore modules
import menulist from '@modules/menulist'
import settings from '@modules/settings'
import history from '@modules/history'
import VuexPersist from '../../plugins/VuexPersist'
import { LocalStorage, uid } from 'quasar'
import copyObj from '@helpers/copyObj'
// const easyFirestores = createEasyFirestore([menulist, settings, history, priceapi], {logging: true})
const easyAccess = createEasyAccess(easyAccessConf)
let identifier = LocalStorage.get.item('identifier')
if (!identifier) {
  identifier = {
    id: uid(),
    hash: '',
    walletLinked: false
  }
  LocalStorage.set('identifier', JSON.stringify(identifier))
} else {
  identifier = JSON.parse(identifier)
}
const persist = new VuexPersist({
  path: identifier.id,
  reducer: (state) => {
    state = copyObj(state)
    delete state.windowSize
    delete state.navigationTab
    delete state.user
    delete state.cart.set
    delete state.cart.delete
    delete state.cart
    delete state.keypad.set
    delete state.keypad.delete
    delete state.keypad
    delete state.wallet.set
    delete state.wallet.delete
    delete state.wallet
    delete state.ethEvents
    delete state.modals
    delete state.menulist.set
    delete state.menulist.delete
    delete state.settings.set
    delete state.settings.delete
    delete state.settings.config
    delete state.settings.gas
    delete state.settings.currency
    delete state.settings.networkProvider
    delete state.settings.requiredConfirmationCount
    delete state.settings.selectedToken
    delete state.history.set
    delete state.history.delete
    delete state.history
    delete state.set
    delete state.delete
    delete state.route
    return state
  }
})

export default function () {
  return {
    state: initialState(),
    getters,
    mutations,
    actions,
    modules: {
      user,
      cart,
      keypad,
      wallet,
      ethEvents,
      modals,
      menulist,
      settings,
      history
      // _template
      // 'menulist' and 'settings' are added as Vuex Easy Firestore!
    },
    // plugins: [easyFirestores, easyAccess],
    plugins: [easyAccess, persist.subscribe()]
  }
}
