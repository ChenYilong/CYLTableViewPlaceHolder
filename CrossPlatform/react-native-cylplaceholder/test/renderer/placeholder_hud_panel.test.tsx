import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createElement } from 'react';
import TestRenderer from 'react-test-renderer';
import Yoga, { Align, Direction, Edge, Errata, FlexDirection, Justify, Overflow, type Node } from 'yoga-layout';
import { CYLPlaceholderComponent } from '../../src/placeholder/components.ts';
import { CYLPlaceholderHUDHost } from '../../src/hud/CYLPlaceholderHUDHost.tsx';
import { createCYLPlaceholderHUDStore } from '../../src/hud/hudStore.ts';

// The HUD panel takes its height from its content, so only a layout engine can tell its height: this lays out the rendered
// JavaScript HUD with Yoga, the engine React Native uses, with the layout styles the host and the stack pass (`apply`). The
// overlay is the root here and is sized to the screen, so its absolute fill is not modelled.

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

/** Shows `components` on the JavaScript HUD and returns the laid out heights of the panel and of what it holds. */
function layOut(components: CYLPlaceholderComponent[]): { panel: number; content: number; viewport: number; scrolls: boolean } {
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
  const scrolls = (overlay.children![0] as Json).children![0] as Json;
  const content = scrolls.type === 'ScrollView' ? child.getChild(0) : child;
  return {
    panel: panel.getComputedHeight(),
    content: content.getComputedHeight(),
    viewport: child.getComputedHeight(),
    scrolls: scrolls.type === 'ScrollView',
  };
}

test('a short component list gives the HUD panel the height of its rows', () => {
  const { panel, content } = layOut([CYLPlaceholderComponent.hint('One'), CYLPlaceholderComponent.hint('Two'), CYLPlaceholderComponent.button('OK', 'ok')]);
  assert.equal(panel, content);
  assert.ok(panel > 100, `the panel is ${panel} high: the rows collapsed`);
});

test('a long component list scrolls inside 80 percent of the screen', () => {
  const { panel, content, viewport, scrolls } = layOut(Array.from({ length: 40 }, (_, i) => CYLPlaceholderComponent.hint(`Row ${i}`)));
  assert.ok(scrolls, 'the rows are not in a ScrollView, so the ones past the panel cannot be reached');
  assert.ok(panel <= Math.ceil(SCREEN.height * 0.8), `the panel is ${panel} high`);
  assert.equal(viewport, panel);
  assert.ok(content > viewport, `the content (${content}) fits the viewport (${viewport})`);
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
