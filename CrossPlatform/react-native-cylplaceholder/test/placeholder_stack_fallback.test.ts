import assert from 'node:assert/strict';
import test from 'node:test';
import { CYLPlaceholderStyleGlyphs } from '../src/placeholder/attributes.ts';
import { CYLPlaceholderComponent } from '../src/placeholder/components.ts';
import { cylPlaceholderFallbackItems } from '../src/placeholder/fallbackStack.ts';

test('the fallback draws the rows of a failed load: icon, hint, button, in order, with the native default spacing', () => {
  const rows = cylPlaceholderFallbackItems([
    CYLPlaceholderComponent.icon({ style: 'error', title: 'Page failed' }),
    CYLPlaceholderComponent.hint('example.invalid'),
    CYLPlaceholderComponent.button('Retry', 'retry', { buttonStyle: 'capsule' }),
  ]);
  assert.deepEqual(rows.map((r) => [r.kind, r.text, r.spacingBefore]), [
    ['icon', 'Page failed', 0],
    ['hint', 'example.invalid', 8],
    ['button', 'Retry', 16],
  ]);
  assert.equal(rows[0].glyph, CYLPlaceholderStyleGlyphs.error);
  assert.equal(rows[1].glyph, undefined);
  assert.equal(rows[2].buttonStyle, 'capsule');
});

test('a button is interactive with its action; interactionEnabled false makes it inert but still drawn', () => {
  const [on, off] = cylPlaceholderFallbackItems([
    CYLPlaceholderComponent.button('Retry', 'retry'),
    CYLPlaceholderComponent.button('Later', 'later', { interactionEnabled: false }),
  ]);
  assert.deepEqual([on.interactive, on.action, on.buttonStyle], [true, 'retry', 'filled']);
  assert.deepEqual([off.interactive, off.action], [false, 'later']);
});

test('an icon is tappable only when it has an action; without a style it uses the empty glyph', () => {
  const [plain, tappable] = cylPlaceholderFallbackItems([
    CYLPlaceholderComponent.icon({}),
    CYLPlaceholderComponent.icon({ style: 'wifiOff', action: 'settings' }),
  ]);
  assert.equal(plain.glyph, CYLPlaceholderStyleGlyphs.empty);
  assert.equal(plain.interactive, false);
  assert.deepEqual([tappable.interactive, tappable.action], [true, 'settings']);
});

test('an explicit spacingBefore wins, an item is an icon, an empty action is no action, a separator keeps its text', () => {
  const rows = cylPlaceholderFallbackItems([
    { type: 'item', style: 'help', title: 'Help', action: '' },
    CYLPlaceholderComponent.separator('or', { spacingBefore: 40 }),
  ]);
  assert.deepEqual([rows[0].kind, rows[0].glyph, rows[0].action, rows[0].interactive], ['icon', CYLPlaceholderStyleGlyphs.help, undefined, false]);
  assert.deepEqual([rows[1].kind, rows[1].text, rows[1].spacingBefore], ['separator', 'or', 40]);
});

test('no components, a scenario name only, or an unknown type give no rows (the fallback has no scenario catalog)', () => {
  assert.deepEqual(cylPlaceholderFallbackItems(undefined), []);
  assert.deepEqual(cylPlaceholderFallbackItems([]), []);
  assert.deepEqual(cylPlaceholderFallbackItems([{ type: 'video' } as unknown as CYLPlaceholderComponent]), []);
});
