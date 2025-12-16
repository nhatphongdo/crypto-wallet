import FileDriver from '../plugins/filedriver'
import { LocalStorage } from 'quasar'
import { stringify } from '../helpers/copyObj'

// const path = require('path')
const merge = require('deepmerge')

export default class VuexPersist {
  /**
   * Constructor.
   * @param {object} options
   */
  constructor (options) {
    this.options = Object.assign({
      path: null,
      file: null,
      reducer: null,
      mutations: [],
      driver: null
    }, options)

    // Path option is required, otherwise there's
    // no file to write to.
    // if (!this.options.path) throw new Error('Path not set')

    this.driver = options.driver || new FileDriver()
    // if (this.options.path || this.options.file) {
    //   this.options.path = path.join(this.options.path, this.options.file)
    // }
  }

  /**
   * Persist the state to file.
   * @param {object} state
   */
  saveState (state) {
    if (!state.user.isLoaded) {
      return
    }

    // Save local first
    if (!this.options.file) {
      // Local database
      LocalStorage.set((this.options.path || 'data_storage') + '_store.json', stringify(state))
    }

    this.driver.write(
      this.options.path,
      this.options.file,
      stringify(this.options.reducer ? this.options.reducer(state) : state),
      () => {
      },
      (e) => {
        console.log(e)
      }
    )
  }

  /**
   * Load the state from file.
   * @param {object} store
   */
  loadState (store) {
    this.driver.read(this.options.path, this.options.file, (data) => {
      try {
        store.replaceState(merge(store.state, JSON.parse(data)))
        this.saveState(store.state)
        store.dispatch('user/loaded')
      } catch (err) {
        alert(err)
      }
    })
  }

  /**
   * Subscribe to the Vuex store.
   * @returns {function}
   */
  subscribe () {
    return (store) => {
      this.loadState(store)

      store.subscribe((mutation, state) => {
        if (this._mutation(mutation.type)) {
          this.saveState(state)
        }
      })
    }
  }

  /**
   * Checks if a mutation is in the list of allowed
   * mutations.
   * @param {string} type
   * @returns {boolean}
   * @private
   */
  _mutation (type) {
    return !this.options.mutations.length ||
      this.options.mutations.includes(type)
  }
}
