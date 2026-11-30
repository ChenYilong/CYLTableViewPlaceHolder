// The example's style module (utils/style.js): the switch's two tab bar styles and the geometry of the waves.
'use strict'
const test = require('node:test')
const assert = require('node:assert')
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
    const layer = style.waveLayer(wave, 400, 800)
    assert.strictEqual(Math.abs(layer.shift), layer.length)
    // At both ends of the loop the layer covers the window from 0 to its width.
    for (const x of [layer.left, layer.left + layer.shift]) {
      assert.ok(x <= 0 && x + layer.width >= 400)
    }
    assert.ok(layer.top > 800 * 0.5)
    assert.ok(decodeURIComponent(layer.image).includes(wave.color))
  }
})

test('the gradient and the waves use only the two colors', () => {
  const colors = new Set([style.GRADIENT_START, style.GRADIENT_END])
  for (const wave of style.WAVES) assert.ok(colors.has(wave.color) && wave.opacity < 1)
})
