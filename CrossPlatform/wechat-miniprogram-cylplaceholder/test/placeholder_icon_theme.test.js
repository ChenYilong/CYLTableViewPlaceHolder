'use strict'
const test = require('node:test')
const assert = require('node:assert/strict')
const fs = require('fs')
const path = require('path')

const folder = path.resolve(__dirname, '../src/cyl-placeholder')

function component(theme) {
  let definition
  const listeners = []
  global.Component = (d) => { definition = d }
  global.wx = {
    getAppBaseInfo: () => ({ language: 'en', theme }),
    onThemeChange: (f) => listeners.push(f),
    offThemeChange: (f) => listeners.splice(listeners.indexOf(f), 1),
  }
  delete require.cache[require.resolve(path.join(folder, 'index.js'))]
  require(path.join(folder, 'index.js'))
  const instance = {
    ...definition.methods,
    data: { ...definition.data, restartToken: 0, imageBase: './images/', animationBase: '' },
    is: 'components/cyl-placeholder/index',
    setData(values) { Object.assign(this.data, values) },
  }
  definition.lifetimes.attached.call(instance)
  return { definition, instance, listeners }
}

test.after(() => { delete global.Component; delete global.wx })

test('the icon theme follows the system, also while attached', () => {
  const { definition, instance, listeners } = component('dark')
  assert.equal(instance.data.theme, 'dark')
  listeners[0]({ theme: 'light' })
  assert.equal(instance.data.theme, 'light')
  definition.lifetimes.detached.call(instance)
  assert.equal(listeners.length, 0)
})

test('an app without Dark Mode (no theme from wx) keeps the light theme', () => {
  assert.equal(component(undefined).instance.data.theme, 'light')
})

test('template icons take the label color of the theme', () => {
  const wxml = fs.readFileSync(path.join(folder, 'index.wxml'), 'utf8')
  assert.ok(wxml.includes("icon-tint=\"{{item.tinted ? (theme === 'dark' ? '#ffffff' : '#000000') : ''}}\""))
})
