import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createElement, type ComponentType } from 'react';
import TestRenderer from 'react-test-renderer';
import { state } from '../support/react-native-stub.mjs';
import { CYLPlaceholderComponent } from '../../src/placeholder/components.ts';
import type { CYLPlaceholderStackProps } from '../../src/placeholder/CYLPlaceholderStack.tsx';

const components = [CYLPlaceholderComponent.hint('Empty')];

/** `isHarmony` is read once at module load, so each platform loads a fresh copy of the component (the query makes a new module). */
async function nativeProps(os: string): Promise<Record<string, unknown>> {
  state.os = os;
  const module = (await import(`../../src/placeholder/CYLPlaceholderStack.tsx?os=${os}`)) as {
    CYLPlaceholderStack: ComponentType<CYLPlaceholderStackProps>;
  };
  let renderer!: TestRenderer.ReactTestRenderer;
  TestRenderer.act(() => {
    renderer = TestRenderer.create(createElement(module.CYLPlaceholderStack, { components }));
  });
  return renderer.root.findByType('CYLPlaceholderStack' as never).props;
}

test('on HarmonyOS the native stack gets the components as JSON text', async () => {
  const props = await nativeProps('harmony');
  assert.equal(props.componentsJson, JSON.stringify(components));
  assert.equal(props.components, undefined);
});

test('on iOS the native stack gets the components array', async () => {
  const props = await nativeProps('ios');
  assert.deepEqual(props.components, components);
  assert.equal(props.componentsJson, undefined);
});
