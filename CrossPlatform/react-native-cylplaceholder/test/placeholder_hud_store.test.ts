import assert from 'node:assert/strict';
import test from 'node:test';
import { CYLPlaceholderHUDBase } from '../src/hud/hudBase.ts';
import { createCYLPlaceholderHUDStore, CYLPlaceholderHUDIconDuration, type CYLPlaceholderHUDTimers } from '../src/hud/hudStore.ts';

/** A fake clock: `advance` runs the timers that are due. */
function fakeClock() {
  let now = 0;
  let next = 1;
  const timers = new Map<number, { due: number; run: () => void }>();
  const clock: CYLPlaceholderHUDTimers = {
    set: (run, ms) => {
      timers.set(next, { due: now + ms, run });
      return next++;
    },
    clear: (handle) => void timers.delete(handle as number),
  };
  return {
    clock,
    pending: () => timers.size,
    advance(ms: number) {
      now += ms;
      for (const [id, timer] of [...timers]) {
        // A timer a run before it cleared is gone: it must not run.
        if (!timers.has(id)) continue;
        if (timer.due <= now) {
          timers.delete(id);
          timer.run();
        }
      }
    },
  };
}

function setup() {
  const { clock, advance, pending } = fakeClock();
  const store = createCYLPlaceholderHUDStore(clock);
  return { store, hud: new CYLPlaceholderHUDBase(store), advance, pending };
}

test('show counts activities: the HUD hides when the last popActivity ends', () => {
  const { store, hud } = setup();
  hud.show();
  hud.showWithStatus('Loading');
  assert.deepEqual([store.getState().visible, store.getState().kind, store.getState().status], [true, 'spinner', 'Loading']);
  hud.popActivity();
  assert.equal(store.getState().visible, true);
  hud.popActivity();
  assert.equal(store.getState().visible, false);
  hud.popActivity();
  assert.equal(store.getState().visible, false, 'an extra pop never goes below zero');
});

test('showProgress draws the progress, clamps above 1, and a negative value is a spinner; setStatus keeps the kind', () => {
  const { store, hud } = setup();
  hud.showProgress(0.4, 'Downloading');
  assert.deepEqual([store.getState().kind, store.getState().progress, store.getState().status], ['progress', 0.4, 'Downloading']);
  hud.showProgress(7);
  assert.equal(store.getState().progress, 1);
  hud.showProgress(-1);
  assert.equal(store.getState().kind, 'spinner');
  hud.setStatus('Almost');
  assert.deepEqual([store.getState().kind, store.getState().status], ['spinner', 'Almost']);
});

test('setStatus on a hidden HUD does nothing', () => {
  const { store, hud } = setup();
  hud.setStatus('x');
  assert.equal(store.getState().visible, false);
});

test('success, error and info show their icon and hide by themselves after the icon duration', () => {
  const { store, hud, advance } = setup();
  hud.showSuccessWithStatus('Saved');
  assert.deepEqual([store.getState().kind, store.getState().status], ['success', 'Saved']);
  advance(CYLPlaceholderHUDIconDuration - 1);
  assert.equal(store.getState().visible, true);
  advance(1);
  assert.equal(store.getState().visible, false);
  hud.showErrorWithStatus('Failed');
  assert.equal(store.getState().kind, 'error');
  hud.showInfoWithStatus('FYI');
  assert.equal(store.getState().kind, 'info');
});

test('dismiss hides at once and resets the activity count; dismissWithDelay waits; something newer cancels the pending hide', () => {
  const { store, hud, advance, pending } = setup();
  hud.show();
  hud.show();
  hud.dismiss();
  assert.equal(store.getState().visible, false);
  hud.show();
  hud.popActivity();
  assert.equal(store.getState().visible, false, 'after dismiss the count started again from zero');

  hud.showWithStatus('Working');
  hud.dismissWithDelay(2);
  advance(1999);
  assert.equal(store.getState().visible, true);
  // A progress is another kind than the spinner shown, so it is not in place and cancels the pending hide.
  hud.showProgress(0.5, 'Again');
  assert.equal(pending(), 0, 'another kind cancels the pending hide');
  advance(5000);
  assert.deepEqual([store.getState().visible, store.getState().kind, store.getState().status], [true, 'progress', 'Again']);
  hud.dismissWithDelay(0);
  assert.equal(store.getState().visible, false);
});

// As the core (`updatesInPlace`): a spinner shown again while a spinner is shown updates in place and keeps the pending
// delayed dismiss, so the HUD still hides when that delay ends.
test('a spinner shown again in place keeps the pending delayed dismiss: the HUD hides at the delay', () => {
  const { store, hud, advance, pending } = setup();
  hud.showWithStatus('Working');
  hud.dismissWithDelay(2);
  advance(1000);
  hud.showWithStatus('Again');
  assert.equal(pending(), 1, 'the repeat spinner updates in place and keeps the pending hide');
  assert.deepEqual([store.getState().visible, store.getState().status], [true, 'Again']);
  advance(999);
  assert.equal(store.getState().visible, true);
  advance(1);
  assert.equal(store.getState().visible, false, 'hidden at 2 s, as the Android core');
});

// As the core: a progress shown again while a progress is shown is in place too, and keeps the pending delayed dismiss.
test('a progress shown again in place keeps the pending delayed dismiss', () => {
  const { store, hud, advance, pending } = setup();
  hud.showProgress(0.2, 'Downloading');
  hud.dismissWithDelay(2);
  advance(1000);
  hud.showProgress(0.6, 'Downloading');
  assert.equal(pending(), 1, 'the repeat progress updates in place and keeps the pending hide');
  assert.equal(store.getState().progress, 0.6);
  advance(1000);
  assert.equal(store.getState().visible, false, 'hidden at 2 s');
});

// As the core: a second dismissWithDelay does not replace the first one; the HUD hides at the first deadline.
test('a second dismissWithDelay keeps the first deadline: the HUD hides at 2 s, not at the later 4 s', () => {
  const { store, hud, advance } = setup();
  hud.showWithStatus('Working');
  hud.dismissWithDelay(2);
  advance(1000);
  hud.dismissWithDelay(3);
  advance(999);
  assert.equal(store.getState().visible, true);
  advance(1);
  assert.equal(store.getState().visible, false, 'hidden at the first deadline, 2 s, as the Android core');
});

// As the core: a delayed dismiss drops an icon's own auto-hide, so the HUD hides at the delay, not at the icon's 1.5 s.
// As the Android core's displayDurationForString: 0.06 s a character, at least 1.5 s, at most 5 s.
test('an icon stays as long as its status takes to read: a 34-character status holds 2.54 s, a long one 5 s', () => {
  const { store, hud, advance } = setup();
  const thirtyFour = 'x'.repeat(34);
  hud.showInfoWithStatus(thirtyFour);
  advance(CYLPlaceholderHUDIconDuration);
  assert.equal(store.getState().visible, true, 'still shown at 1.5 s: a 34-character status is longer');
  advance(1000);
  assert.equal(store.getState().visible, true, 'still shown at 2.5 s');
  advance(40);
  assert.equal(store.getState().visible, false, 'hidden at 2.54 s');
  hud.showSuccessWithStatus('x'.repeat(200));
  advance(4999);
  assert.equal(store.getState().visible, true, 'still shown at 4.999 s: capped at 5 s');
  advance(1);
  assert.equal(store.getState().visible, false, 'hidden at 5 s');
});

test('a dismissWithDelay after an icon drops the icon auto-hide: the HUD hides at the delay, not at 1.5 s', () => {
  const { store, hud, advance } = setup();
  hud.showSuccessWithStatus('Done');
  advance(100);
  hud.dismissWithDelay(3);
  advance(1400);
  assert.equal(store.getState().visible, true, 'still shown at 1.5 s: the icon auto-hide is dropped');
  advance(1599);
  assert.equal(store.getState().visible, true, 'still shown at 3.099 s');
  advance(1);
  assert.equal(store.getState().visible, false, 'hidden at 3.1 s, the delayed dismiss');
});

test('showComponents lists the components and a fired action name runs the component action once per tap', () => {
  const { store, hud } = setup();
  const taps: string[] = [];
  hud.showComponents([
    { type: 'icon', title: 'Uploading' },
    { type: 'button', title: 'Cancel', action: () => void taps.push('cancel') },
  ]);
  assert.equal(store.getState().kind, 'components');
  assert.deepEqual(store.getState().components.map((c) => [c.type, c.action]), [['icon', undefined], ['button', 'component-1']]);
  store.fireAction('component-1');
  store.fireAction('unknown');
  assert.deepEqual(taps, ['cancel']);
  hud.dispose();
  store.fireAction('component-1');
  assert.deepEqual(taps, ['cancel'], 'a disposed HUD stops listening');
});

// As the core: showComponents is one activity, like show, and it does not reset the count.
test('showComponents counts an activity: after a show, one popActivity leaves the components up', () => {
  const { store, hud } = setup();
  hud.show();
  hud.showComponents([{ type: 'icon', title: 'Uploading' }]);
  assert.equal(store.getState().kind, 'components');
  hud.popActivity();
  assert.equal(store.getState().visible, true, 'the components are a second activity');
  hud.popActivity();
  assert.equal(store.getState().visible, false);
});

// As the core: a progress counts once until popActivity; a second progress does not add a count.
test('a progress counts once until popActivity, so a show after it needs one more pop', () => {
  const { store, hud } = setup();
  hud.showProgress(0.2);
  hud.showProgress(0.6);
  hud.show();
  hud.popActivity();
  assert.equal(store.getState().visible, true, 'the progress and the show are two activities');
  hud.popActivity();
  assert.equal(store.getState().visible, false);
});

test('subscribers are told after every change and stop after unsubscribing', () => {
  const { store, hud } = setup();
  let calls = 0;
  const stop = store.subscribe(() => void calls++);
  hud.show();
  hud.dismiss();
  assert.equal(calls, 2);
  stop();
  hud.show();
  assert.equal(calls, 2);
});
