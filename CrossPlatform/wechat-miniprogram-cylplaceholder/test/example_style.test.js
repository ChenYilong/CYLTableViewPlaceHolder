// The example's style module (utils/style.js): the switch's two tab bar styles and the geometry of the waves.
'use strict'
const test = require('node:test')
const assert = require('node:assert')
const fs = require('node:fs')
const path = require('node:path')
const style = require('../example/miniprogram/utils/style')

test('every launch starts in Liquid Glass, and the switch flips the tab bar style', () => {
  assert.strictEqual(style.isFlat(), false)
  assert.strictEqual(style.tabBarStyle(), 'liquidGlass')
  style.setFlat(true)
  assert.strictEqual(style.tabBarStyle(), 'flatDesign')
  style.setFlat(false)
  assert.strictEqual(style.tabBarStyle(), 'liquidGlass')
})

test('a wave moves by exactly one wavelength and keeps the window covered, in the lower part', () => {
  for (const wave of style.WAVES) {
    const layer = style.waveLayer(wave, 400, 800, style.palette('dark'))
    assert.strictEqual(Math.abs(layer.shift), layer.length)
    // At both ends of the loop the layer covers the window from 0 to its width.
    for (const x of [layer.left, layer.left + layer.shift]) {
      assert.ok(x <= 0 && x + layer.width >= 400)
    }
    assert.ok(layer.top > 800 * 0.5)
    assert.ok(decodeURIComponent(layer.image).includes(style.PALETTES.dark[wave.tone].color))
  }
})

test('the background is pale in light mode and deep in dark mode, the same everywhere it is written', () => {
  assert.deepStrictEqual([style.palette('light').start, style.palette('light').end], ['#A6FEE7', '#B8B8CA'])
  assert.deepStrictEqual([style.palette('dark').start, style.palette('dark').end], ['#00033F', '#005769'])
  assert.strictEqual(style.palette(undefined), style.PALETTES.light)
  const root = path.join(__dirname, '../example/miniprogram')
  const css = fs.readFileSync(path.join(root, 'widgets/cyl-backdrop/index.wxss'), 'utf8')
  const theme = JSON.parse(fs.readFileSync(path.join(root, 'theme.json'), 'utf8'))
  for (const [name, colors] of Object.entries(style.PALETTES)) {
    assert.ok(css.includes(`linear-gradient(to bottom right, ${colors.start}, ${colors.end})`))
    assert.strictEqual(theme[name].gradientNavColor, colors.start)
    for (const wave of style.WAVES) assert.ok(colors[wave.tone].opacity < 1)
  }
})

test('a tab page reserves exactly the tab bar, in both styles', () => {
  assert.strictEqual(style.tabBarInset(), 'calc(62px + max(8px, calc(env(safe-area-inset-bottom) - 13px)))')
  style.setFlat(true)
  assert.strictEqual(style.tabBarInset(), 'calc(48px + env(safe-area-inset-bottom))')
  style.setFlat(false)
  for (const page of ['scenarios', 'animations', 'flows']) {
    const file = (ext) => fs.readFileSync(path.join(__dirname, '../example/miniprogram/pages', page, page + ext), 'utf8')
    assert.ok(file('.wxml').includes('--cyl-tab-inset: {{tabInset}}'), page)
    assert.ok(file('.wxss').includes('padding-bottom: var(--cyl-tab-inset);'), page)
    // Set from the first render, before onShow: an empty custom property would give no padding.
    assert.ok(file('.js').includes('tabInset: style.tabBarInset()'), page)
  }
  // The pages with a refresh footer give the covered area to cyl-refresh: it is the footer's area.
  for (const page of ['feed', 'refresh']) {
    const file = (ext) => fs.readFileSync(path.join(__dirname, '../example/miniprogram/pages', page, page + ext), 'utf8')
    assert.ok(file('.wxml').includes('bottom-overlay-inset="{{tabInset}}"'), page)
    assert.ok(!file('.wxss').includes('padding-bottom'), page)
    assert.ok(file('.js').includes('tabInset: style.tabBarInset()'), page)
  }
})
