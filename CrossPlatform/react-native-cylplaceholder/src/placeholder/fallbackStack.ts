import { CYLPlaceholderStyle, CYLPlaceholderStyleGlyphs } from './attributes.ts';
import type { CYLPlaceholderButtonStyle, CYLPlaceholderComponent } from './components.ts';

/**
 * One drawn row of the JavaScript fallback stack (`CYLPlaceholderStackFallback`): what the native stack would draw for a
 * component, in the plain terms of a React Native `View`, `Text` and `Pressable`. Kept free of `react-native` so the rules run in
 * `npm test`.
 */
export interface CYLPlaceholderFallbackItem {
  kind: 'icon' | 'hint' | 'button' | 'separator';
  /** The title of an icon, the text of a hint, button or separator. */
  text?: string;
  /** The glyph standing in for the icon's style (an `icon` or `item` component). */
  glyph?: string;
  /** The space above the row in points. */
  spacingBefore: number;
  /** The action name `onAction` receives when the row is tapped. */
  action?: string;
  /** True: the row is a button (a button, or an icon with an action) and `interactionEnabled` is not false. */
  interactive: boolean;
  /** How a button is drawn. */
  buttonStyle: CYLPlaceholderButtonStyle;
  /** The identifier tests find the row by. */
  accessibilityIdentifier?: string;
}

const DEFAULT_SPACING = { icon: 0, hint: 8, button: 16, separator: 16 } as const;

/**
 * The rows of the fallback for a component list, top to bottom. An `item` is an `icon`; a component of an unknown type is left out
 * (the native stack ignores it too). A built-in `scenario` name has no JavaScript catalog, so it gives no rows.
 */
export function cylPlaceholderFallbackItems(components: CYLPlaceholderComponent[] | undefined): CYLPlaceholderFallbackItem[] {
  const items: CYLPlaceholderFallbackItem[] = [];
  for (const component of components ?? []) {
    const kind = component.type === 'item' ? 'icon' : component.type;
    if (kind !== 'icon' && kind !== 'hint' && kind !== 'button' && kind !== 'separator') continue;
    const hasAction = component.action !== undefined && component.action.length > 0;
    items.push({
      kind,
      text: component.title,
      glyph: kind === 'icon' ? CYLPlaceholderStyleGlyphs[component.style ?? CYLPlaceholderStyle.empty] : undefined,
      spacingBefore: component.spacingBefore ?? DEFAULT_SPACING[kind],
      action: hasAction ? component.action : undefined,
      interactive: component.interactionEnabled !== false && (kind === 'button' || (kind === 'icon' && hasAction)),
      buttonStyle: component.buttonStyle ?? 'filled',
      accessibilityIdentifier: component.accessibilityIdentifier,
    });
  }
  return items;
}
