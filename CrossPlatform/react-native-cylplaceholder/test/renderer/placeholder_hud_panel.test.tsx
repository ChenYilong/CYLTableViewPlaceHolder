import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createElement } from 'react';
import TestRenderer from 'react-test-renderer';
import Yoga, { Align, Direction, Edge, Errata, FlexDirection, Justify, Overflow, type Node } from 'yoga-layout';
import { CYLPlaceholderComponent } from '../../src/placeholder/components.ts';
import { CYLPlaceholderHUDHost } from '../../src/hud/CYLPlaceholderHUDHost.tsx';
import { createCYLPlaceholderHUDStore } from '../../src/hud/hudStore.ts';

// Models the layout of the rendered JavaScript HUD with Yoga, the engine React Native uses, from the styles that the host and the
// stack pass (`apply`). Modelled: the style keys `apply` reads, a ScrollView as a node with React Native's vertical defaults
// (`SCROLL_VIEW`), and each Text at a stand-in height (font size times 1.2). Not modelled: the overlay's absolute fill (the overlay
// is the root here, sized to the screen), real text measurement, scroll offsets, and the keyboard. The keyboard prop is checked as a
// prop only; no test taps a button. The numbers are model values, not device values.

const SCREEN = { width: 411, height: 866 };

// React Native 0.76.9, the version the example pins, lays out each View tree with `YGErrataAll` unless a view sets
// `experimental_layoutConformance` (`YogaLayoutableShadowNode.cpp`: `configureYogaTree` is called with `YGErrataAll` from the root).
const CONFIG = Yoga.Config.create();
CONFIG.setErrata(Errata.All);

type Json = TestRenderer.ReactTestRendererJSON;
type Style = Record<string, unknown>;

const flatten = (style: unknown): Style =>
  Array.isArray(style) ? style.reduce<Style>((all, one) => ({ ...all, ...flatten(one) }), {}) : ((style as Style) ?? {});

/** What React Native's vertical `ScrollView` sets on itself before the caller's style. */
const SCROLL_VIEW: Style = { flexGrow: 1, flexShrink: 1, flexDirection: 'column', overflow: 'scroll' };

function apply(node: Node, style: Style): void {
  const number = (key: string) => style[key] as number | undefined;
  if (number('flex') !== undefined) node.setFlex(number('flex'));
  if (number('flexGrow') !== undefined) node.setFlexGrow(number('flexGrow'));
  if (number('flexShrink') !== undefined) node.setFlexShrink(number('flexShrink'));
  if (style.flexDirection === 'row') node.setFlexDirection(FlexDirection.Row);
  if (style.overflow === 'scroll') node.setOverflow(Overflow.Scroll);
  if (style.alignItems === 'center') node.setAlignItems(Align.Center);
  if (style.justifyContent === 'center') node.setJustifyContent(Justify.Center);
  if (style.alignSelf === 'stretch') node.setAlignSelf(Align.Stretch);
  const width = style.width;
  if (typeof width === 'string' && width.endsWith('%')) node.setWidthPercent(Number(width.slice(0, -1)));
  else if (typeof width === 'number') node.setWidth(width);
  else assert.equal(width, undefined, `unhandled width ${String(width)}`);
  if (style.height !== undefined) node.setHeight(style.height as number);
  if (style.maxHeight !== undefined) node.setMaxHeight(style.maxHeight as `${number}%`);
  if (number('minWidth') !== undefined) node.setMinWidth(number('minWidth'));
  if (number('padding') !== undefined) node.setPadding(Edge.All, number('padding'));
  if (number('paddingVertical') !== undefined) node.setPadding(Edge.Vertical, number('paddingVertical'));
  if (number('paddingHorizontal') !== undefined) node.setPadding(Edge.Horizontal, number('paddingHorizontal'));
  if (number('marginTop') !== undefined) node.setMargin(Edge.Top, number('marginTop'));
  if (number('marginHorizontal') !== undefined) node.setMargin(Edge.Horizontal, number('marginHorizontal'));
  if (number('borderWidth') !== undefined) node.setBorder(Edge.All, number('borderWidth'));
}

function build(json: Json): Node {
  const node = Yoga.Node.create(CONFIG);
  const style = flatten(json.props.style);
  apply(node, json.type === 'ScrollView' ? { ...SCROLL_VIEW, ...style } : style);
  if (json.type === 'Text') {
    const height = Math.round(((style.fontSize as number | undefined) ?? 14) * 1.2);
    node.setMeasureFunc(() => ({ width: 120, height }));
    return node;
  }
  // A ScrollView puts its children in a content view, which is as tall as they are.
  let parent = node;
  if (json.type === 'ScrollView') {
    parent = Yoga.Node.create(CONFIG);
    parent.setFlexShrink(0);
    node.insertChild(parent, 0);
  }
  (json.children ?? []).forEach((child, index) => parent.insertChild(build(child as Json), index));
  return node;
}

/** The height a node takes up in its parent: its height and its vertical margins. */
const outerHeight = (node: Node): number => node.getComputedHeight() + node.getComputedMargin(Edge.Top) + node.getComputedMargin(Edge.Bottom);

const childrenOf = (node: Node): Node[] => Array.from({ length: node.getChildCount() }, (_, index) => node.getChild(index));

/** Shows `components` on the JavaScript HUD and returns the laid out panel, the stack and, when there is one, the ScrollView. */
function layOut(components: CYLPlaceholderComponent[]): { panel: Node; scroll?: Node; stack: Node } {
  const store = createCYLPlaceholderHUDStore();
  store.call('showComponents', { components });
  let renderer!: TestRenderer.ReactTestRenderer;
  TestRenderer.act(() => {
    renderer = TestRenderer.create(createElement(CYLPlaceholderHUDHost, { store }));
  });
  const overlay = (renderer.toJSON() as Json).children![0] as Json;
  const root = build(overlay);
  root.setWidth(SCREEN.width);
  root.setHeight(SCREEN.height);
  root.calculateLayout(undefined, undefined, Direction.LTR);
  const panel = root.getChild(0);
  const child = panel.getChild(0);
  if (((overlay.children![0] as Json).children![0] as Json).type !== 'ScrollView') return { panel, stack: child };
  return { panel, scroll: child, stack: child.getChild(0).getChild(0) };
}

const SHORT_LIST = [CYLPlaceholderComponent.hint('One'), CYLPlaceholderComponent.hint('Two'), CYLPlaceholderComponent.button('OK', 'ok')];
const LONG_LIST = Array.from({ length: 40 }, (_, index) => CYLPlaceholderComponent.hint(`Row ${index}`));

test('a short component list gives the HUD panel the height of its rows', () => {
  const { panel, stack } = layOut(SHORT_LIST);
  const rows = childrenOf(stack);
  assert.equal(rows.length, SHORT_LIST.length);
  // A row squeezed below its content would leave its text overflowing it, so each row must be as tall as what it holds.
  for (const row of rows) {
    const content = childrenOf(row).reduce((sum, item) => sum + outerHeight(item), 0);
    assert.equal(row.getComputedHeight(), content, `a row is ${row.getComputedHeight()} high but holds ${content}`);
  }
  // The panel is the stack's vertical padding plus its rows.
  const padding = stack.getComputedPadding(Edge.Top) + stack.getComputedPadding(Edge.Bottom);
  assert.equal(panel.getComputedHeight(), padding + rows.reduce((sum, row) => sum + outerHeight(row), 0));
  // The numbers of the PR body's Cause table: the stack's 24 + 24 padding, then each row's content plus its spacing margin (hint 8, button 16).
  assert.equal(padding, 48);
  assert.deepEqual(rows.map(outerHeight), [25, 25, 55]);
  assert.equal(panel.getComputedHeight(), 153);
});

test('a long component list scrolls inside 80 percent of the screen', () => {
  const { panel, scroll, stack } = layOut(LONG_LIST);
  assert.ok(scroll, 'the rows are not in a ScrollView, so the ones past the panel cannot be reached');
  const viewport = scroll.getComputedHeight();
  // Fixture: the list has to be taller than the panel, or there is nothing to scroll and the checks below prove nothing.
  assert.ok(stack.getComputedHeight() > viewport, `fixture: the list (${stack.getComputedHeight()}) must be taller than its viewport (${viewport})`);
  assert.equal(scroll.getOverflow(), Overflow.Scroll, 'the ScrollView does not scroll');
  // The cap is 80 percent of the screen (692.8 points): a lower limit, such as 50 percent, or no limit gives another height.
  assert.ok(Math.abs(panel.getComputedHeight() - SCREEN.height * 0.8) <= 1, `the panel is ${panel.getComputedHeight()} high, not 80 percent of ${SCREEN.height}`);
  assert.equal(viewport, panel.getComputedHeight(), 'the ScrollView does not fill the panel, so the panel does not cap it');
});

test('the panel scroll view sets keyboardShouldPersistTaps to handled', () => {
  const store = createCYLPlaceholderHUDStore();
  store.call('showComponents', { components: [CYLPlaceholderComponent.button('OK', 'ok')] });
  let renderer!: TestRenderer.ReactTestRenderer;
  TestRenderer.act(() => {
    renderer = TestRenderer.create(createElement(CYLPlaceholderHUDHost, { store }));
  });
  const overlay = (renderer.toJSON() as Json).children![0] as Json;
  const scroll = (overlay.children![0] as Json).children![0] as Json;
  assert.equal(scroll.type, 'ScrollView');
  assert.equal(scroll.props.keyboardShouldPersistTaps, 'handled');
});

/** Renders the HUD on `store` and returns the array that collects the panel ScrollView's `scrollTo` calls. */
function spyOnScroll(store: ReturnType<typeof createCYLPlaceholderHUDStore>): unknown[] {
  const scrollCalls: unknown[] = [];
  TestRenderer.act(() => {
    TestRenderer.create(createElement(CYLPlaceholderHUDHost, { store }), {
      createNodeMock: (element) => (element.type === 'ScrollView' ? { scrollTo: (options: unknown) => scrollCalls.push(options) } : null),
    });
  });
  return scrollCalls;
}

test('a new component list opens at the top of the panel', () => {
  const store = createCYLPlaceholderHUDStore();
  store.call('showComponents', { components: LONG_LIST });
  const scrollCalls = spyOnScroll(store);
  const before = scrollCalls.length;
  TestRenderer.act(() => store.call('showComponents', { components: [CYLPlaceholderComponent.button('OK', 'ok')] }));
  assert.deepEqual(scrollCalls.slice(before), [{ y: 0, animated: false }], 'the second list did not scroll to its top');
});

test('a new component list of the same length still opens at the top of the panel', () => {
  // The same row count with other rows: the reset must follow the list, not its length.
  const first = Array.from({ length: 40 }, (_, index) => CYLPlaceholderComponent.hint(`First ${index}`));
  const second = Array.from({ length: 40 }, (_, index) => CYLPlaceholderComponent.hint(`Second ${index}`));
  const store = createCYLPlaceholderHUDStore();
  store.call('showComponents', { components: first });
  const scrollCalls = spyOnScroll(store);
  const before = scrollCalls.length;
  TestRenderer.act(() => store.call('showComponents', { components: second }));
  assert.deepEqual(scrollCalls.slice(before), [{ y: 0, animated: false }], 'a same-length list did not scroll to its top');
});

test('a status change keeps the scroll offset of a visible list', () => {
  // The list is the same, only its status changes: nothing may scroll it back to the top.
  const store = createCYLPlaceholderHUDStore();
  store.call('showComponents', { components: LONG_LIST });
  const scrollCalls = spyOnScroll(store);
  const before = scrollCalls.length;
  TestRenderer.act(() => store.call('setStatus', { status: 'Saving' }));
  assert.deepEqual(scrollCalls.slice(before), [], 'a status change reset the scroll offset of the list');
});
