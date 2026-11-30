// The page background of the tab pages: the two-color diagonal gradient over the whole window, behind everything, with
// two waves moving across its lower part (utils/style.js). CSS animations run them (no timer); they pause while the
// page is hidden. 标签页的背景：铺满窗口的双色对角渐变与在下部移动的两道波浪；由 CSS 动画驱动，页面隐藏时暂停。
const { WAVES, waveLayer } = require('../../utils/style')

Component({
  data: { waves: [], running: true },
  lifetimes: {
    attached() {
      this.layout()
    },
  },
  pageLifetimes: {
    show() {
      this.setData({ running: true })
    },
    hide() {
      this.setData({ running: false })
    },
    resize() {
      this.layout()
    },
  },
  methods: {
    layout() {
      const { windowWidth, windowHeight } = wx.getWindowInfo()
      this.setData({ waves: WAVES.map((wave) => waveLayer(wave, windowWidth, windowHeight)) })
    },
  },
})
