// The badge of a cyl-placeholder: where it sits and what a screen reader says. What it shows (dot, text, "99+", none)
// and its style come from CYLBadge (src/cyl-badge, copied from CYLTabBarController), which also draws it.
'use strict'

const { cylBadgeViewModel } = require('../cyl-badge/cyl_badge_model')
const { localizedString } = require('./cyl_localization')

/** cyl-animated-item pads its icon by this much on each side; the icon starts below it. */
const ICON_PADDING = 4

/**
 * The badge of the stack: on the first icon, centered on its top right corner and moved by `attributes.centerOffset`.
 * `value` follows iOS' placeholderBadgeValue: null no badge, '' a dot, otherwise the text (0 and below: no badge).
 * Returns { index, start, top, description } (start from the icon's horizontal center towards its trailing side, so
 * `centerOffset.x` is mirrored right to left; top from the top of the icon's box; in px), or null when there is no icon
 * or CYLBadge shows nothing.
 */
function cylPlaceholderBadge(items, value, attributes, language) {
  const index = (items || []).findIndex((item) => item.type === 'icon')
  const model = cylBadgeViewModel(value, attributes)
  if (index < 0 || !model.showsBadge) return null
  return {
    index,
    start: (items[index].side || 0) / 2 + model.offset.x,
    top: ICON_PADDING + model.offset.y,
    description: model.isDot ? localizedString('badge_new_content', language) : model.text,
  }
}

module.exports = { cylPlaceholderBadge }
