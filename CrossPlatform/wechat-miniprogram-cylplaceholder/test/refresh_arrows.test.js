'use strict'
const test = require('node:test')
const assert = require('assert')
const fs = require('fs')
const path = require('path')

const refresh = path.resolve(__dirname, '../src/cyl-refresh')

// The arrows are the iOS images (scripts/check_resources.py keeps them identical), drawn by cyl-animated-item.
const { cylResolvePath } = require('../src/cyl-placeholder/cyl_animated_icon')

const arrows = [
  { folder: '', image: './images/CYLRefreshArrow.png', resolved: '/components/cyl-refresh/images/CYLRefreshArrow.png', count: 2 },
  { folder: 'trailer', image: '../images/CYLRefreshTrailArrow.png', resolved: '/components/cyl-refresh/images/CYLRefreshTrailArrow.png', count: 1 },
]

test('the refresh arrows are the iOS arrow images, drawn by cyl-animated-item', () => {
  for (const { folder, image, resolved, count } of arrows) {
    const read = (name) => fs.readFileSync(path.join(refresh, folder, name), 'utf8')
    const text = read('index.wxml')
    assert.strictEqual((text.match(/<cyl-animated-item[^>]*image="\{\{arrowImage\}\}"/g) || []).length, count, folder)
    // iOS draws both arrows as templates in the state label's color.
    assert.strictEqual((text.match(/image="\{\{arrowImage\}\}"[^>]*icon-tint="#666666"/g) || []).length, count, `${folder} tint`)
    assert.ok(!/[↓←]\s*<\/text>/.test(text), `${folder} still draws an arrow glyph`)
    assert.ok(read('index.js').includes(`cylResolvePath('${image}', this.is)`), `${folder} resolves ${image}`)
    assert.ok(JSON.parse(read('index.json')).usingComponents['cyl-animated-item'], folder)
    assert.strictEqual(cylResolvePath(image, path.posix.join('components/cyl-refresh', folder, 'index')), resolved)
    assert.ok(fs.existsSync(path.join(refresh, folder, image)), `${image} exists`)
  }
})
