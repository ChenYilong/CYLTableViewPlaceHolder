'use strict'
// Paints the built-in line icons of the placeholder in the middle gray of iOS' CYLScenarioLineIconColor (white 0.6), as
// iOS, Android and HarmonyOS do, so they read on a light and a dark page: a mini program cannot recolor a Lottie file at
// run time, and the files ship in black. Which files are line icons comes from the iOS source (scenarioLineIcons), the
// same list the test reads. Run it after copying the animations; it is idempotent.
// 把占位组件内置的线条图标画成 iOS CYLScenarioLineIconColor 的中灰（白 0.6），与 iOS、Android、鸿蒙一致，使其在浅色与深色页面上都清晰：
// 小程序无法在运行时给 Lottie 文件改色，而文件自带黑色。哪些文件是线条图标取自 iOS 源码（scenarioLineIcons），测试读取同一份清单。
// 复制动画文件之后运行；可重复运行。
const fs = require('node:fs')
const path = require('node:path')

const GRAY = 0.6
const root = path.join(__dirname, '..')
const swift = path.join(root, '../../CYLTableViewPlaceHolder/CYLTableViewPlaceHolder/CYLPlaceholderScenario.swift')
const folder = path.join(root, 'src/cyl-placeholder/animations')

/** The file names of the iOS list "scenarioLineIcons". */
function lineIconNames() {
  const text = fs.readFileSync(swift, 'utf8')
  const start = text.indexOf('private let scenarioLineIcons')
  if (start < 0) throw new Error('scenarioLineIcons not found in ' + swift)
  const body = text.slice(start, text.indexOf(']', start))
  return [...body.matchAll(/"([A-Za-z0-9]+\.json)"/g)].map((m) => m[1])
}

const gray = (c) => [GRAY, GRAY, GRAY, c.length > 3 ? c[3] : 1]

/** Replaces one color array by the gray; returns the array to keep and whether it changed. */
function grayed(color) {
  if (!Array.isArray(color) || color.join() === gray(color).join()) return [color, 0]
  return [gray(color), 1]
}

/** Paints the color property of one fill or stroke (static, or keyframes with start and end values). */
function paintColor(c) {
  let changed = 0
  if (c.a === 1 && Array.isArray(c.k)) {
    for (const key of c.k) {
      for (const field of ['s', 'e']) {
        const [next, n] = grayed(key[field])
        if (n) key[field] = next
        changed += n
      }
    }
    return changed
  }
  const [next, n] = grayed(c.k)
  if (n) c.k = next
  return n
}

/** Sets every solid fill and stroke color of a Lottie document to the gray; returns how many colors changed. */
function paint(node) {
  if (Array.isArray(node)) return node.reduce((sum, item) => sum + paint(item), 0)
  if (!node || typeof node !== 'object') return 0
  const own = (node.ty === 'fl' || node.ty === 'st') && node.c ? paintColor(node.c) : 0
  return Object.values(node).reduce((sum, value) => sum + paint(value), own)
}

if (require.main === module) {
  let files = 0
  let colors = 0
  for (const name of lineIconNames()) {
    const file = path.join(folder, name)
    if (!fs.existsSync(file)) continue
    const document = JSON.parse(fs.readFileSync(file, 'utf8'))
    const changed = paint(document)
    if (changed) fs.writeFileSync(file, JSON.stringify(document))
    files += changed ? 1 : 0
    colors += changed
  }
  console.log('recolored ' + colors + ' color(s) in ' + files + ' line icon file(s)')
}

module.exports = { GRAY, lineIconNames, paint }
