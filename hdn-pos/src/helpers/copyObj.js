/**
 * copyObj helper
 *
 * @author     Adam Dorling
 * @contact    https://codepen.io/naito
 */
/* eslint-disable */
function isObject (payload) {
  return Object.prototype.toString.call(payload) === '[object Object]'
}
function isArray (payload) {
  return Object.prototype.toString.call(payload) === '[object Array]'
}

function stringify (state) {
  var cache = []
  const json = JSON.stringify(state, function (key, value) {
    if (typeof value === 'object' && value !== null) {
      if (cache.indexOf(value) !== -1) {
        // Duplicate reference found
        try {
          // If this value does not reference a parent it can be deduped
          return JSON.parse(JSON.stringify(value))
        } catch (error) {
          // discard key if value cannot be deduped
          return
        }
      }
      // Store value in our collection
      cache.push(value)
    }
    return value
  })
  cache = null
  return json
}

export default function copyObj (obj) {
  let newObj
  if (typeof obj !== 'object') {
    return obj
  }
  if (!obj) {
    return obj
  }
  if (!isObject(obj) || !isArray(obj)) {
    return JSON.parse(stringify(obj))
  }
  // Object is an Array
  if (isArray(obj)) {
    newObj = []
    for (let i = 0, len = obj.length; i < len; i++) {
      newObj[i] = copyObj(obj[i])
    }
    return newObj
  }
  // Object is an Object
  newObj = {}
  for (let i in obj) {
    if (obj.hasOwnProperty(i)) {
      newObj[i] = copyObj(obj[i])
    }
  }
  return newObj
}

export { stringify }