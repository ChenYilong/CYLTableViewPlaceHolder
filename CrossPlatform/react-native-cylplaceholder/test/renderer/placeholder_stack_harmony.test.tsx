import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createElement, createRef, type ComponentType, type Ref } from 'react';
import TestRenderer from 'react-test-renderer';
import { NODE_TAG, state } from '../support/react-native-stub.mjs';
import { CYLPlaceholderComponent } from '../../src/placeholder/components.ts';
import type { CYLPlaceholderStackHandle, CYLPlaceholderStackProps } from '../../src/placeholder/CYLPlaceholderStack.tsx';

const components = [CYLPlaceholderComponent.hint('Empty')];

type StackComponent = ComponentType<CYLPlaceholderStackProps & { ref?: Ref<CYLPlaceholderStackHandle> }>;

/**
 * `isHarmony` and the native component are read once at module load, so each platform / installed pair loads a fresh copy of the component
 * (the query makes a new module).
 */
async function render(os: string, installed: boolean, props: CYLPlaceholderStackProps, ref?: Ref<CYLPlaceholderStackHandle>) {
  state.os = os;
  state.installed = installed;
  state.commands = [];
  const module = (await import(`../../src/placeholder/CYLPlaceholderStack.tsx?os=${os}&installed=${installed}`)) as {
    CYLPlaceholderStack: StackComponent;
  };
  let renderer!: TestRenderer.ReactTestRenderer;
  TestRenderer.act(() => {
    renderer = TestRenderer.create(createElement(module.CYLPlaceholderStack, { ...props, ref }), { createNodeMock: () => ({}) });
  });
  return renderer;
}

async function nativeProps(os: string, props: CYLPlaceholderStackProps = { components }): Promise<Record<string, unknown>> {
  const renderer = await render(os, true, props);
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

test('the native stack gets the scenario, background action and restart token as given', async () => {
  const props = await nativeProps('ios', { scenario: 'noData', backgroundAction: 'retry', restartToken: 3 });
  assert.equal(props.scenario, 'noData');
  assert.equal(props.backgroundAction, 'retry');
  assert.equal(props.restartToken, 3);
  assert.equal(props.onAction, undefined, 'without onAction nothing is attached');
});

test('onAction receives the action name of the native event', async () => {
  const actions: string[] = [];
  const props = await nativeProps('ios', { components, onAction: (action) => actions.push(action) });
  (props.onAction as (event: { nativeEvent: { action: string } }) => void)({ nativeEvent: { action: 'retry' } });
  assert.deepEqual(actions, ['retry']);
});

test('without the native half the JavaScript fallback draws the components and reports the tapped action', async () => {
  const actions: string[] = [];
  const withButton = [CYLPlaceholderComponent.hint('Empty'), CYLPlaceholderComponent.button('Retry', 'retry')];
  const renderer = await render('ios', false, { components: withButton, onAction: (action) => actions.push(action) });
  assert.equal(renderer.root.findAllByType('CYLPlaceholderStack' as never).length, 0, 'no native view');
  const texts = renderer.root.findAllByType('Text' as never).map((node) => node.props.children);
  assert.ok(texts.includes('Empty') && texts.includes('Retry'), `the fallback shows the hint and the button, got ${JSON.stringify(texts)}`);
  const pressable = renderer.root.findAllByType('Pressable' as never).find((node) => node.props.accessibilityLabel === 'Retry');
  assert.ok(pressable, 'the button is a pressable');
  TestRenderer.act(() => pressable.props.onPress());
  assert.deepEqual(actions, ['retry']);
});

test('restartAnimation() dispatches the native command to the stack node', async () => {
  const ref = createRef<CYLPlaceholderStackHandle>();
  await render('ios', true, { components }, ref);
  assert.ok(ref.current, 'the ref has the handle');
  ref.current.restartAnimation();
  assert.deepEqual(state.commands, [{ tag: NODE_TAG, command: 'restartAnimation', args: [] }]);
});

test('restartAnimation() of the fallback does nothing (there is no native node)', async () => {
  const ref = createRef<CYLPlaceholderStackHandle>();
  await render('ios', false, { components }, ref);
  ref.current?.restartAnimation();
  assert.deepEqual(state.commands, []);
});
