'use strict'
const test = require('node:test')
const assert = require('assert')
const fs = require('fs')
const path = require('path')

const placeholder = path.resolve(__dirname, '../src/cyl-placeholder')
const { cylPlaceholderBadge } = require('../src/cyl-placeholder/cyl_placeholder_badge')
const { CYLPlaceholderScenario, CYLPlaceholderScenarioCatalog } = require('../src/cyl-placeholder/cyl_placeholder')

const items = [{ type: 'text', text: 'Above' }, { type: 'icon', side: 80, title: 'Inbox' }, { type: 'icon', side: 40, title: 'Second' }]

test('the badge sits on the top right corner of the first icon', () => {
  assert.deepStrictEqual(cylPlaceholderBadge(items, '3', null, 'en'), { index: 1, start: 40, top: 4, description: '3' })
})

test('centerOffset moves the badge from that corner', () => {
  const badge = cylPlaceholderBadge(items, '3', { centerOffset: { x: -6, y: 5 } }, 'en')
  assert.strictEqual(badge.start, 34)
  assert.strictEqual(badge.top, 9)
})

test('an empty value is a dot, described by the localized "new content"', () => {
  assert.strictEqual(cylPlaceholderBadge(items, '', null, 'en').description, 'New content')
  assert.strictEqual(cylPlaceholderBadge(items, '', null, 'ja').description, '新しい内容があります')
})

test('no value, zero or a negative number is no badge', () => {
  for (const value of [null, undefined, 0, '0', -1]) {
    assert.strictEqual(cylPlaceholderBadge(items, value, null, 'en'), null, String(value))
  }
})

test('CYLBadge caps numbers: above 99 reads 99+, or above maximumNumber', () => {
  assert.strictEqual(cylPlaceholderBadge(items, 100, null, 'en').description, '99+')
  assert.strictEqual(cylPlaceholderBadge(items, '12', { maximumNumber: 9 }, 'en').description, '9+')
})

test('a stack without an icon has no badge', () => {
  assert.strictEqual(cylPlaceholderBadge([{ type: 'text', text: 'Only' }], '3', null, 'en'), null)
})

test('every icon of the scenario catalog has the size the anchor needs', () => {
  const names = Object.values(CYLPlaceholderScenario)
  let icons = 0
  for (const name of names) {
    const scenario = CYLPlaceholderScenarioCatalog.scenarioNamed(name) || name
    for (const item of CYLPlaceholderScenarioCatalog.componentsForScenario(scenario, 'en')) {
      if (item.type !== 'icon') continue
      icons++
      assert.ok(item.side > 0, `${name} icon side`)
    }
  }
  assert.ok(icons > 0, 'the catalog has icons')
})

test('cyl-placeholder draws the badge only with cyl-badge', () => {
  const read = (name) => fs.readFileSync(path.join(placeholder, name), 'utf8')
  assert.strictEqual(JSON.parse(read('index.json')).usingComponents['cyl-badge'], '../cyl-badge/index')
  assert.match(read('index.wxml'), /<cyl-badge value="\{\{badgeValue\}\}" attributes="\{\{badgeAttributes\}\}"/)
  assert.match(read('index.js'), /badgeValue: \{ type: null, value: null \}/)
  assert.match(read('index.js'), /'badgeValue, badgeAttributes'\(\)/)
})

test('the example receives every copied component the package components require', () => {
  const sync = fs.readFileSync(path.resolve(__dirname, '../scripts/sync-example.js'), 'utf8')
  for (const name of ['cyl-badge', 'cyl-utils', 'cyl-dealloc-block-executor', 'cyl-animated-item']) {
    assert.ok(sync.includes(`'${name}'`), name)
  }
})

test('the badge anchor uses logical properties, so right to left puts it on the top left corner', () => {
  const read = (name) => fs.readFileSync(path.join(__dirname, '../src/cyl-placeholder', name), 'utf8')
  const style = read('index.wxss').replace(/\/\*[\s\S]*?\*\//g, '')
  const rules = style.match(/\.cyl-placeholder__badge(-anchor)? \{[^}]*\}/g)
  assert.strictEqual(rules.length, 2)
  assert.match(rules[0], /inset-inline-start: 50%/)
  assert.doesNotMatch(rules.join(' '), /(^|[\s;{])(left|right|transform)\s*:/)
  assert.match(read('index.wxml'), /margin-inline-start: \{\{badge\.start\}\}px/)
})
