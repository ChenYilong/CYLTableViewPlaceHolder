import assert from 'node:assert/strict';
import test from 'node:test';
import { CYLPlaceholderComponent } from '../src/placeholder/components.ts';
import { cylIsHarmonyOS, cylPlaceholderNativeComponentProps } from '../src/placeholder/harmonyProps.ts';

const components = [CYLPlaceholderComponent.hint('Hi'), CYLPlaceholderComponent.button('Retry', 'retry')];

test('on HarmonyOS the components go as JSON text and round-trip', () => {
  const props = cylPlaceholderNativeComponentProps(components, true);
  assert.equal(props.components, undefined);
  const parsed = JSON.parse(props.componentsJson as string);
  assert.equal(parsed.length, 2);
  assert.equal(parsed[1].action, 'retry');
});

test('elsewhere the components go as the object array, and nothing is sent without components', () => {
  assert.deepEqual(cylPlaceholderNativeComponentProps(components, false), { components });
  assert.deepEqual(cylPlaceholderNativeComponentProps(undefined, true), {});
});

test('only the OS string harmony selects the HarmonyOS component props', () => {
  assert.equal(cylIsHarmonyOS('harmony'), true);
  for (const os of ['ios', 'android', 'web', 'windows', 'macos', 'Harmony', '']) assert.equal(cylIsHarmonyOS(os), false, os);
});
