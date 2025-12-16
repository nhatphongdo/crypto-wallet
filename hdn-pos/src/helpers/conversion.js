import axios from 'axios'
import currencyDefaults from '../config/currencyDefaults'

export const ethTo = {
  wei: 1000000000000000000,
  kwei: 1000000000000000,
  mwei: 1000000000000,
  gwei: 1000000000,
  szabo: 1000000,
  finney: 1000,
  eth: 1,
}

const isFiat = currency => (currencyDefaults[currency.toLowerCase()])
const isETH = currency => (ethTo[currency.toLowerCase()])
// const isDAI = currency => (currency.toLowerCase() === 'dai')

/**
 * Gets the exchange rate of ETH ⇔ Fiat of a certain fiat currency
 *
 * @export
 * @param {string} currency Supports: jpy, usd, hkd, aud, twd, sgd, eur, gbp, krw
 * @param {string} token Supports: eth (default), dai
 * @returns The exchange rate
 */
export async function getRate (currency, token = 'eth') {
  if (!currency) return
  if (!currencyDefaults[currency.toLowerCase()]) return

  currency = currency.toUpperCase()

  // Fix rate for HDN
  if (token.toLowerCase() === 'hdn') {
    if (currency === 'USD') {
      return 0.2
    }
    try {
      const usdResponse = await axios.get('https://api.coinmarketcap.com/v2/ticker/1027/?convert=usd')
      // const usdResponse = await axios.get('https://pro-api.coinmarketcap.com/v1/cryptocurrency/quotes/latest?CMC_PRO_API_KEY=9eb91154-8777-4f45-8a0e-6d5295efadd3&symbol=ETH&convert=USD')
      const curResponse = await axios.get(`https://api.coinmarketcap.com/v2/ticker/1027/?convert=${currency}`)
      const usdRate = usdResponse.data.data.quotes['USD'].price
      const curRate = curResponse.data.data.quotes[currency].price
      if (isNaN(usdRate) || isNaN(curRate)) return
      const rate = curRate / (usdRate * (1 / 0.2))
      return rate
    } catch (error) {
      console.error(error)
      return false
    }
  }

  const tokenIds = {
    'eth': '1027',
    'dai': '2308',
    'zrx': '1896',
    'hdn': '0000',
  }
  const tokenId = tokenIds[token.toLowerCase()]
  // const rates = window.store.state.priceapi
  // return new Promise((resolve, reject) => {
  //   const rate = rates[`${token.toLowerCase()}-${currency.toLowerCase()}`]
  //   if (isNaN(rate)) return
  //   resolve(rate)
  // })
  const url = `https://api.coinmarketcap.com/v2/ticker/${tokenId}/?convert=${currency}`
  return axios.get(url)
    .then(function (res) {
      const rate = res.data.data.quotes[currency].price
      if (isNaN(rate)) return
      return rate
    })
    .catch(function (error) {
      console.error(error)
      return false
    })
}

/**
 * Convert fiat ⇔ eth
 *
 * @export
 * @param {number} amount The amount to convert
 * @param {string} from currency or token name (eg. jpy, eth, ...)
 * @param {string} to currency or token name (eg. jpy, eth, ...)
 * @returns {(number|Promise)} if (eth ⇔ eth) returns number | if (eth ⇔ fiat) returns a promise!
 */
export default function convert (amount, from, to) {
  // premise
  if (!from || !to || !amount || isNaN(amount)) return false
  from = from.toLowerCase()
  to = to.toLowerCase()
  if (isETH(from) && isETH(to)) {
    const rate = ethTo[from]
    let result = amount / rate
    result = result * ethTo[to]
    return result
  }
  if (isFiat(from) && isFiat(to)) return false
  return new Promise(async (resolve, reject) => {
    if (isFiat(from)) {
      const rate = await getRate(from, to)
      if (!rate) return
      let result = amount / rate
      if (isETH(to)) result = result * ethTo[to]
      return resolve(result)
    }
    if (isFiat(to)) {
      const rate = (isETH(to)) ? ethTo[from] : 1
      if (!rate) return
      let result = amount / rate
      const rate2 = await getRate(to, from)
      result = result * rate2
      return resolve(result)
    }
    reject(new Error('something bad happened'))
  })
}
