// The example's one place for its look (docs/instructions/examples.md, "Liquid Glass first, a flat switch, and the page
// gradient"), as the iOS example's CYLScenarioStyle.swift: Liquid Glass or flat, and the two-color gradient with its
// two waves behind the tab pages, pale in light mode and deep in dark mode. This example has no tag list, so the switch
// changes the tab bar.
// 示例外观的唯一定义处，对应 iOS 的 CYLScenarioStyle.swift：液态玻璃或扁平，以及标签页背后的双色渐变与两道波浪。本示例没有标签列表。

// Kept in memory only, so every launch starts in Liquid Glass. 只保存在内存中，每次启动都从液态玻璃开始。
let flat = false

// One pair of colors per appearance; app.wxss, theme.json and widgets/cyl-backdrop/index.wxss use the same values.
// Light: measured from the owner's reference screenshot. Dark: from the macOS iTerm2 profile's Background Color to a
// third of the way to its Foreground Color (only a macOS session reads them).
const PALETTES = {
  light: {
    start: '#A6FEE7', end: '#B8B8CA',
    upperWave: { color: '#A6FEE7', opacity: 0.55 }, lowerWave: { color: '#B8B8CA', opacity: 0.45 },
  },
  dark: {
    start: '#00033F', end: '#005769',
    upperWave: { color: '#00FFBC', opacity: 0.16 }, lowerWave: { color: '#00033F', opacity: 0.35 },
  },
}

/** The palette of the system theme ('light' or 'dark'; anything else is light). */
function palette(theme) {
  return theme === 'dark' ? PALETTES.dark : PALETTES.light
}

// level: the wave's middle line as a part of the height; length: the wavelength as a part of the width;
// period: seconds to move by one wavelength.
const WAVES = [
  { tone: 'upperWave', level: 0.6, amplitude: 28, length: 1, period: 9, movesRight: false },
  { tone: 'lowerWave', level: 0.76, amplitude: 22, length: 0.75, period: 7, movesRight: true },
]

function isFlat() {
  return flat
}

function setFlat(value) {
  flat = !!value
}

/** The value of the tab bar configuration key CYLTabBarControllerStyleType. */
function tabBarStyle() {
  return flat ? 'flatDesign' : 'liquidGlass'
}

/**
 * How much of a tab page's bottom the tab bar covers, as a CSS length (cyl-tab-bar's own geometry): the floating
 * Liquid Glass capsule and its margin, or the flat bar over the home indicator. A tab page reserves exactly this, the
 * refresh footer area (owner, 2026-12-25); the raised plus button may overlap.
 */
function tabBarInset() {
  return flat ? 'calc(48px + env(safe-area-inset-bottom))'
    : 'calc(62px + max(8px, calc(env(safe-area-inset-bottom) - 13px)))'
}

/**
 * The geometry and the picture of one wave in a window of width x height px: a layer one wavelength wider than the
 * window, filled with one-wavelength tiles of a sine line closed down to the bottom, so moving it by one wavelength
 * loops without a seam.
 */
function waveLayer(wave, width, height, colors) {
  const tone = colors[wave.tone]
  const length = width * wave.length
  const top = height * wave.level - wave.amplitude
  const tall = height - top
  const points = []
  for (let step = 0; step <= 48; step += 1) {
    const y = wave.amplitude + wave.amplitude * Math.sin((2 * Math.PI * step) / 48)
    points.push(`${((length * step) / 48).toFixed(2)} ${y.toFixed(2)}`)
  }
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${length.toFixed(2)}" height="${tall.toFixed(2)}">` +
    `<path d="M${points.join(' L')} L${length.toFixed(2)} ${tall.toFixed(2)} L0 ${tall.toFixed(2)} Z" ` +
    `fill="${tone.color}" fill-opacity="${tone.opacity}"/></svg>`
  return {
    length,
    top,
    width: width + length,
    left: wave.movesRight ? -length : 0,
    shift: wave.movesRight ? length : -length,
    period: wave.period,
    image: 'data:image/svg+xml,' + encodeURIComponent(svg),
  }
}

module.exports = { PALETTES, WAVES, palette, isFlat, setFlat, tabBarStyle, tabBarInset, waveLayer }
