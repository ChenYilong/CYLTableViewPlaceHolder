import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createElement } from 'react';
import TestRenderer from 'react-test-renderer';
import { timings, values } from '../support/react-native-stub.mjs';
import { CYLRefreshClassicIndicator } from '../../src/refresh/CYLRefreshClassicIndicator.tsx';
import { CYLRefreshClassicHeader } from '../../src/refresh/styles.ts';

test('the classic arrow animates over at the pull threshold and back', () => {
  const header = new CYLRefreshClassicHeader();
  let renderer!: TestRenderer.ReactTestRenderer;
  TestRenderer.act(() => {
    renderer = TestRenderer.create(createElement(CYLRefreshClassicIndicator, { component: header }));
  });
  const threshold = header.triggerOffset;
  // `timings` is shared by the module: each pull must add its own entry, or an older one would satisfy the asserts.
  let before = timings.length;
  TestRenderer.act(() => header.handlePull(threshold + 10, true));
  assert.equal(timings.length, before + 1);
  assert.equal(timings.at(-1)?.toValue, 1);
  assert.equal(timings.at(-1)?.duration, 250);
  before = timings.length;
  TestRenderer.act(() => header.handlePull(threshold - 10, true));
  assert.equal(timings.length, before + 1);
  assert.equal(timings.at(-1)?.toValue, 0);
  const arrow = renderer.root.findAllByType('Text' as never).find((node) => node.props.children === '↓')!;
  assert.deepEqual(arrow.props.style.transform[0].rotate.outputRange, ['0deg', '180deg']);
});

test('the classic arrow makes one Animated.Value and keeps it across re-renders', () => {
  const header = new CYLRefreshClassicHeader();
  const element = createElement(CYLRefreshClassicIndicator, { component: header });
  const created = values.length;
  let renderer!: TestRenderer.ReactTestRenderer;
  TestRenderer.act(() => {
    renderer = TestRenderer.create(element);
  });
  // Mounting makes one value; a render that makes another one (an eager `useState(new Animated.Value(...))`) fails here.
  assert.equal(values.length, created + 1);
  const turn = values.at(-1);
  const threshold = header.triggerOffset;
  TestRenderer.act(() => header.handlePull(threshold + 10, true));
  TestRenderer.act(() => renderer.update(element));
  // The animation drives the same value the arrow reads its rotation from.
  assert.equal(turn.value, 1);
  TestRenderer.act(() => header.handlePull(threshold - 10, true));
  TestRenderer.act(() => renderer.update(element));
  assert.equal(turn.value, 0);
  assert.equal(values.length, created + 1);
  const arrow = renderer.root.findAllByType('Text' as never).find((node) => node.props.children === '↓')!;
  assert.equal(arrow.props.style.transform[0].rotate.of, turn);
});
