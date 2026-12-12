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

test('the icon title and the title text are white in Dark Mode, and the custom property of a page still wins', () => {
  const wxml = fs.readFileSync(path.join(folder, 'index.wxml'), 'utf8')
  const wxss = fs.readFileSync(path.join(folder, 'index.wxss'), 'utf8')
  assert.ok(wxml.includes("title-color=\"{{theme === 'dark' ? 'var(--cyl-placeholder-title-color, #ffffff)' : 'var(--cyl-placeholder-title-color, #333333)'}}\""))
  assert.ok(wxml.includes("{{theme === 'dark' ? 'cyl-placeholder--dark' : ''}}"))
  assert.match(wxml, /'var\(--cyl-placeholder-title-color, ' \+ \(theme === 'dark' \? '#fff' : '#333'\) \+ '\)'/)
  assert.match(wxss, /\.cyl-placeholder--dark \.cyl-placeholder__title \{ color: var\(--cyl-placeholder-title-color, #ffffff\); \}/)
})

test('the built-in line icons of iOS are painted in its middle gray, which reads on light and dark pages', () => {
  const { GRAY, lineIconNames, paint } = require('../scripts/recolor-line-icons')
  const names = lineIconNames()
  assert.ok(names.length > 20 && names.includes('CYLPlaceholderNoMessages.json'))
  const present = names.filter((name) => fs.existsSync(path.join(folder, 'animations', name)))
  assert.ok(present.length >= 20, 'the placeholder ships the line icons')
  for (const name of present) {
    const document = JSON.parse(fs.readFileSync(path.join(folder, 'animations', name), 'utf8'))
    assert.equal(paint(document), 0, name + ' is gray (run npm run recolor-line-icons)')
  }
  assert.equal(GRAY, 0.6, 'iOS CYLScenarioLineIconColor is white 0.6')
  const illustration = JSON.parse(fs.readFileSync(path.join(folder, 'animations/CYLPlaceholderCelebrate.json'), 'utf8'))
  assert.ok(paint(illustration) > 0, 'an illustration keeps its colors (it is not in the list)')
})

test('template icons take the label color of the theme', () => {
  const wxml = fs.readFileSync(path.join(folder, 'index.wxml'), 'utf8')
  assert.ok(wxml.includes("icon-tint=\"{{item.tinted ? (theme === 'dark' ? '#ffffff' : '#000000') : ''}}\""))
})
