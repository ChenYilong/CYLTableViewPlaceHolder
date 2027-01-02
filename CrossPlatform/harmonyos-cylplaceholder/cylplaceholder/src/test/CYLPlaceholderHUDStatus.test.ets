// Local (host) unit tests of the non-UI rules: HUD state and timing, configuration parsing, the network monitor's
// status rules, the status bar, the page status display and the list placeholder.
import { describe, expect, it } from '@ohos/hypium';
import {
  CYLPlaceholderHUD,
  CYLPlaceholderHUDDidAppearNotification,
  CYLPlaceholderHUDDidDisappearNotification,
  CYLPlaceholderHUDProgressStyle,
  CYLPlaceholderHUDScheduler,
  CYLPlaceholderHUDState,
  CYLPlaceholderHUDStyle,
  CYLPlaceholderHUDWillAppearNotification
} from '../main/ets/hud/CYLPlaceholderHUD';
import { CYLPlaceholderConfiguration } from '../main/ets/CYLPlaceholderConfiguration';
import { CYLPlaceholderStackViewModel } from '../main/ets/CYLPlaceholderStackView';
import { CYLPlaceholderActions, CYLPlaceholderScenario, CYLPlaceholderScenarioCatalog } from '../main/ets/CYLPlaceholderScenario';
import { CYLPlaceholderLocalization } from '../main/ets/CYLPlaceholderLocalization';
import { CYLPlaceholderTapHighlightStyle } from '../main/ets/CYLPlaceholderViewTypes';
import { CYLPlaceholderNetworkMonitor, CYLPlaceholderNetworkStatus } from '../main/ets/CYLPlaceholderNetworkMonitor';
import { CYLPlaceholderStatusViewModel } from '../main/ets/CYLPlaceholderStatusView';
import { CYLPlaceholderStatusController, CYLPlaceholderStatusDisplay } from '../main/ets/CYLPlaceholderStatus';
import { CYLPlaceholderListController } from '../main/ets/CYLPlaceholderList';
import { CYLRefreshScrollViewModel } from '../main/ets/refresh/CYLRefreshComponent';
import {
  CYLRefreshAutoNormalFooterModel,
  CYLRefreshNormalHeaderModel,
  CYLRefreshNormalTrailerModel
} from '../main/ets/refresh/CYLRefreshClassics';

class FakeTask {
  id: number;
  due: number;
  callback: () => void;

  constructor(id: number, due: number, callback: () => void) {
    this.id = id;
    this.due = due;
    this.callback = callback;
  }
}

/** A manual clock for the HUD's timers. */
class FakeScheduler implements CYLPlaceholderHUDScheduler {
  now: number = 0;
  tasks: FakeTask[] = [];
  nextId: number = 1;
  schedule: (callback: () => void, milliseconds: number) => number = (callback: () => void, milliseconds: number) => {
    const id = this.nextId++;
    this.tasks.push(new FakeTask(id, this.now + milliseconds, callback));
    return id;
  };
  cancel: (id: number) => void = (id: number) => {
    this.tasks = this.tasks.filter((t: FakeTask) => t.id !== id);
  };

  advance(milliseconds: number): void {
    const end = this.now + milliseconds;
    for (;;) {
      let next: FakeTask | null = null;
      for (let i = 0; i < this.tasks.length; i++) {
        if (this.tasks[i].due <= end && (next === null || this.tasks[i].due < next.due)) {
          next = this.tasks[i];
        }
      }
      if (next === null) {
        break;
      }
      const task = next;
      this.tasks = this.tasks.filter((t: FakeTask) => t.id !== task.id);
      this.now = task.due;
      task.callback();
    }
    this.now = end;
  }
}

function makeHUD(): FakeScheduler {
  return new FakeScheduler();
}

export default function placeholderHUDStatusTest() {
  describe('CYLPlaceholderHUDStatus', () => {
    it('hudCountsActivities', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.show();
      hud.showWithStatus('Loading');
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(hud.status).assertEqual('Loading');
      expect(hud.activityCount).assertEqual(2);
      expect(hud.visible).assertTrue();
      hud.popActivity();
      expect(hud.visible).assertTrue();
      hud.popActivity();
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Hidden);
      expect(hud.activityCount).assertEqual(0);
    });

    it('hudGraceTimeDelaysAProgressAndKeepsItsNewestValue', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 0.3;
      hud.showProgressStatus(0.1, 'Downloading');
      expect(hud.visible).assertFalse();
      clock.advance(200);
      // A newer progress and status while waiting: the wait does not start again.
      hud.showProgress(0.4);
      hud.setStatus('Almost');
      expect(hud.visible).assertFalse();
      clock.advance(100);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(hud.progress).assertClose(0.4, 0.0001);
      expect(hud.status).assertEqual('Almost');
      expect(hud.activityCount).assertEqual(1);
      hud.dismiss();
      clock.advance(1000);
      // A dismiss while waiting shows nothing.
      hud.showProgressStatus(0.2, null);
      hud.dismiss();
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Hidden);
      // Without a grace time a progress shows at once, as before.
      hud.graceTimeInterval = 0;
      hud.showProgress(0.2);
      expect(hud.visible).assertTrue();
    });

    it('hudDelayedDismissEndingAfterTheGraceTimeShowsThenHidesTheWaitingHUD', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      let completions = 0;
      hud.showProgress(0.4);
      expect(hud.visible).assertFalse();
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      // The grace time ends at 1 s, while the delay still runs: the waiting box appears at the grace deadline (as iOS).
      clock.advance(1500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(completions).assertEqual(0);
      // The delay ends at 2 s, after the grace time: the box is hidden at its own time, and the completion runs once.
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Hidden);
      expect(completions).assertEqual(1);
    });

    it('hudDelayedDismissEndingBeforeTheGraceTimeDropsTheWaitingHUD', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      let completions = 0;
      hud.showProgress(0.4);
      hud.dismissWithDelayCompletion(0.5, () => {
        completions++;
      });
      // The delay ends at 0.5 s, before the grace time: nothing was shown, so nothing appears at 1 s.
      clock.advance(500);
      expect(completions).assertEqual(1);
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Hidden);
      expect(completions).assertEqual(1);
    });

    it('hudDelayedDismissSupersededByANewShowRunsItsCompletionAtItsTime', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      let completions = 0;
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      // A show that starts a grace wait after the dismiss was asked for supersedes that dismiss (iOS `generation`).
      hud.showWithStatus('Wait');
      expect(hud.visible).assertFalse();
      clock.advance(1000);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(completions).assertEqual(0);
      // At 2 s, the delay's own time: the completion runs once, and the new show is not hidden by it.
      clock.advance(1000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      clock.advance(5000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
    });

    it('hudDelayedDismissSupersededByAShowOfAnotherStateKeepsTheNewShow', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.showProgress(0.4);
      expect(hud.visible).assertTrue();
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A show of another state after the dismiss was asked for is a new presentation (iOS present() bumps the
      // generation): the dismiss runs only its completion at 2 s, and the new show stays.
      hud.show();
      clock.advance(1000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      clock.advance(5000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
    });

    it('hudTwoDelayedDismissesRunTheirCompletionsAtTheirOwnTimes', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.show();
      let first = 0;
      let second = 0;
      hud.dismissWithDelayCompletion(1, () => {
        first++;
      });
      hud.dismissWithDelayCompletion(2, () => {
        second++;
      });
      clock.advance(999);
      expect(first).assertEqual(0);
      // At 1 s the first delay hides the HUD; its completion runs when the fade ends (0.15 s later).
      clock.advance(151);
      expect(first).assertEqual(1);
      expect(second).assertEqual(0);
      expect(hud.visible).assertFalse();
      // The second delay runs its completion at its own time, once, and nothing is hidden again.
      clock.advance(849);
      expect(second).assertEqual(0);
      clock.advance(1);
      expect(second).assertEqual(1);
      clock.advance(5000);
      expect(first).assertEqual(1);
      expect(second).assertEqual(1);
    });

    it('hudRepeatShowWhileWaitingKeepsTheGraceDeadlineAndItsDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      let completions = 0;
      hud.show();
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(500);
      // A repeat show of the same state while the HUD waits is an in-place update (iOS show(progress:status:)): the
      // grace wait is not started again, and the delayed dismiss is not superseded.
      hud.showWithStatus('Again');
      expect(hud.visible).assertFalse();
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(hud.status).assertEqual('Again');
      expect(completions).assertEqual(0);
      clock.advance(1200);
      expect(hud.visible).assertFalse();
      expect(completions).assertEqual(1);
    });

    it('hudRepeatShowWhileVisibleKeepsTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.show();
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A repeat show of the same state while the HUD shows is an in-place update (iOS show(progress:status:) returns
      // before present()): it does not supersede the delayed dismiss, which hides the HUD at 2 s and runs its
      // completion when the fade ends.
      hud.showWithStatus('Again');
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(hud.status).assertEqual('Again');
      clock.advance(999);
      expect(hud.visible).assertTrue();
      expect(completions).assertEqual(0);
      clock.advance(1);
      expect(completions).assertEqual(0);
      clock.advance(150);
      expect(hud.visible).assertFalse();
      expect(completions).assertEqual(1);
      clock.advance(5000);
      expect(completions).assertEqual(1);
    });

    it('hudRepeatProgressWhileVisibleKeepsTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.showProgressStatus(0.5, 'Half');
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A repeat progress of the same state while the HUD shows is an in-place update (iOS show(progress:status:)): it
      // does not supersede the delayed dismiss, which hides the HUD at 2 s and runs its completion when the fade ends.
      hud.showProgressStatus(0.75, 'Three quarters');
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(hud.progress).assertEqual(0.75);
      expect(hud.status).assertEqual('Three quarters');
      clock.advance(999);
      expect(hud.visible).assertTrue();
      expect(completions).assertEqual(0);
      clock.advance(1);
      expect(completions).assertEqual(0);
      clock.advance(150);
      expect(hud.visible).assertFalse();
      expect(completions).assertEqual(1);
      clock.advance(5000);
      expect(completions).assertEqual(1);
    });

    it('hudTopBarOverABoxProgressSupersedesTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.showProgress(0.4);
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A top bar over a box progress is a new presentation (iOS show(progress:status:) sends it through present(),
      // which bumps the generation): the dismiss runs only its completion at 2 s, and the bar stays on screen.
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      hud.showProgressStatus(0.5, 'Loading');
      expect(hud.showsTopBar).assertTrue();
      clock.advance(1000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.showsTopBar).assertTrue();
      clock.advance(5000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.showsTopBar).assertTrue();
    });

    it('hudTopBarEndingAtFullProgressSupersedesTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      let completions = 0;
      hud.showProgressStatus(0.5, 'Loading');
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1900);
      // A progress of 1 starts the bar's end, which is a hide (iOS dismissAnimated bumps the generation when it starts
      // the fill): the dismiss at 2 s runs only its completion, not after the fill and the fade.
      hud.showProgressStatus(1, 'Loading');
      clock.advance(100);
      expect(completions).assertEqual(1);
      clock.advance(1000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertFalse();
    });

    it('hudDismissAskedDuringTheTopBarFillRunsItsCompletionAtItsOwnTime', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      let completions = 0;
      hud.showProgressStatus(0.5, 'Loading');
      hud.showProgressStatus(1, 'Loading');
      // The bar fills until 200 ms and fades until 350 ms. A dismiss asked while it fills, with a delay that ends while it
      // fades, is superseded when the fill ends (iOS dismissAnimated bumps the generation then): at its own time it runs
      // only its completion, not when the fade ends.
      hud.dismissWithDelayCompletion(0.25, () => {
        completions++;
      });
      clock.advance(240);
      expect(completions).assertEqual(0);
      clock.advance(20);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      clock.advance(500);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertFalse();
    });

    it('hudTopBarShownAgainWhileItFadesSupersedesADelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      let completions = 0;
      hud.showProgressStatus(0.5, 'Loading');
      hud.showProgressStatus(1, 'Loading');
      // The bar fills until 200 ms and fades until 350 ms. The dismiss is asked while it fades.
      clock.advance(250);
      hud.dismissWithDelayCompletion(5, () => {
        completions++;
      });
      clock.advance(50);
      // A top bar shown again while it fades supersedes the dismiss asked before it (owner decision, docs row 125; iOS
      // present() while fadingOut): the bar stays, and the dismiss runs only its completion at its own time.
      hud.showProgressStatus(0.5, 'Again');
      expect(hud.showsTopBar).assertTrue();
      clock.advance(5000);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.showsTopBar).assertTrue();
    });

    it('hudTimedResultSupersededByAShowKeepsTheNewShow', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.showSuccessWithStatus('Saved');
      clock.advance(500);
      // A show of another state supersedes the result (iOS present() bumps the generation): the result's hide at its
      // display time does not hide the new show.
      hud.showWithStatus('Again');
      clock.advance(5000);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
    });

    it('hudTimedResultSupersededByADismissDoesNotHideALaterShow', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.showSuccessWithStatus('Saved');
      clock.advance(500);
      hud.dismissWithCompletion(() => {
        completions++;
      });
      clock.advance(150);
      expect(hud.visible).assertFalse();
      expect(completions).assertEqual(1);
      hud.showWithStatus('Again');
      // The result's hide, at its display time, must not hide the show made after it: that show is a new presentation.
      clock.advance(5000);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(completions).assertEqual(1);
    });

    it('hudTimedResultIsNotExtendedByALaterDismissWithDelay', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      const duration = hud.displayDurationForString('Saved');
      hud.showSuccessWithStatus('Saved');
      clock.advance(500);
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      // As iOS: the result hides at its own display time; the later delayed dismiss does not extend it. Its completion
      // runs at its own delay (2.5 s), and it does not hide the HUD again.
      clock.advance(duration * 1000 - 500 + 150);
      expect(hud.visible).assertFalse();
      expect(completions).assertEqual(0);
      clock.advance(2500 - (duration * 1000 + 150));
      expect(completions).assertEqual(1);
      expect(hud.visible).assertFalse();
      clock.advance(5000);
      expect(completions).assertEqual(1);
    });

    it('hudComponentsSupersedeAPendingDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.show();
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A components show is a new presentation (iOS present()): the dismiss keeps its completion, not its hide.
      hud.showComponentsActions(CYLPlaceholderScenarioCatalog.componentsForScenario(CYLPlaceholderScenario.NoContent),
        null);
      clock.advance(1500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Custom);
      expect(completions).assertEqual(1);
    });

    it('hudScenarioSupersedesAPendingDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.show();
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A scenario show is a new presentation (iOS present()): the dismiss keeps its completion, not its hide.
      hud.showScenarioActions(CYLPlaceholderScenario.NoContent, null);
      clock.advance(1500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Custom);
      expect(completions).assertEqual(1);
    });

    it('hudTopBarRepeatWhileVisibleKeepsTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      let completions = 0;
      hud.showProgressStatus(0.5, 'Half');
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A repeat of a bar that shows and is not fading updates it in place (iOS showTopBar): it does not supersede the
      // delayed dismiss, which ends the bar at 2 s and runs its completion once the bar has faded.
      hud.showProgressStatus(0.75, 'Three quarters');
      expect(hud.showsTopBar).assertTrue();
      expect(hud.progress).assertClose(0.75, 0.0001);
      clock.advance(999);
      expect(completions).assertEqual(0);
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      expect(completions).assertEqual(1);
    });

    it('hudTopBarOverAWaitingBoxSupersedesTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      let completions = 0;
      hud.showProgressStatus(0.5, 'Box');
      hud.dismissWithDelayCompletion(3, () => {
        completions++;
      });
      clock.advance(500);
      // A top bar over the waiting box progress is a new presentation (iOS show(progress:status:) with .topBar calls
      // present()): the delayed dismiss keeps its completion but does not hide the bar.
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      hud.showProgressStatus(0.6, 'Bar');
      clock.advance(1000);
      expect(hud.showsTopBar).assertTrue();
      clock.advance(1000);
      expect(hud.visible).assertTrue();
      expect(completions).assertEqual(0);
      clock.advance(500);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.showsTopBar).assertTrue();
    });

    it('hudBoxProgressShownDuringItsFadeOutShowsAgain', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.showProgressStatus(0.5, 'Box');
      hud.dismiss();
      clock.advance(50);
      // The box is fading out: a progress shown now shows the box again and stops the fade (iOS `!fadingOut`). It bumps
      // no generation, as the Known limit in the docs states.
      hud.showProgress(0.6);
      clock.advance(1000);
      expect(hud.visible).assertTrue();
      expect(hud.opacity).assertEqual(1);
      expect(hud.progress).assertClose(0.6, 0.0001);
      expect(hud.activityCount).assertEqual(1);
      hud.popActivity();
      clock.advance(1000);
      expect(hud.visible).assertFalse();
    });

    it('hudIndeterminateProgressShownDuringItsFadeOutShowsAgain', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.showProgressStatus(-1, 'Loading');
      hud.dismiss();
      clock.advance(50);
      // The same state while the box fades: it shows the box again (iOS `!fadingOut`), as the box test above does.
      hud.showProgressStatus(-1, 'Loading');
      clock.advance(1000);
      expect(hud.visible).assertTrue();
      expect(hud.opacity).assertEqual(1);
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(hud.activityCount).assertEqual(1);
    });

    it('hudTopBarProgressOfOneKeepsAWaitingResult', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 0.5;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      hud.showSuccessWithStatus('Saved');
      expect(hud.visible).assertFalse();
      // A progress of 1 drops only a waiting top bar (iOS showTopBar): the waiting result still appears at its deadline.
      hud.showProgressStatus(1, null);
      clock.advance(499);
      expect(hud.visible).assertFalse();
      clock.advance(1);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Success);
    });

    it('hudTopBarProgressOfOneKeepsAWaitingBox', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 0.5;
      hud.show();
      expect(hud.visible).assertFalse();
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      hud.showProgressStatus(1, null);
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
    });

    it('hudImmediateProgressReplacesAWaitingShow', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 0.5;
      hud.show();
      expect(hud.visible).assertFalse();
      // Without a grace time a progress shows at once and cancels the wait, so the loading box that the wait would show
      // at its deadline does not come back. iOS keeps the wait's deadline here (a difference, see the docs).
      hud.graceTimeInterval = 0;
      hud.showProgress(0.3);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      clock.advance(500);
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(hud.progress).assertClose(0.3, 0.0001);
      expect(hud.activityCount).assertEqual(1);
    });

    it('hudResultWaitsForTheGraceTimeAndHidesAtItsDisplayTime', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      const duration = hud.displayDurationForString('Saved');
      hud.showSuccessWithStatus('Saved');
      // As iOS present(): a result waits for the grace time like any show, and its hide is counted from the call.
      clock.advance(500);
      expect(hud.visible).assertFalse();
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Success);
      clock.advance(duration * 1000 - 1000);
      expect(hud.visible).assertTrue();
      clock.advance(150);
      expect(hud.visible).assertFalse();
    });

    it('hudComponentsWaitForTheGraceTime', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      hud.showComponentsActions(CYLPlaceholderScenarioCatalog.componentsForScenario(CYLPlaceholderScenario.NoContent),
        null);
      clock.advance(500);
      expect(hud.visible).assertFalse();
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Custom);
    });

    it('hudScenarioWaitsForTheGraceTime', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      hud.showScenarioActions(CYLPlaceholderScenario.RetryButton, null);
      clock.advance(500);
      expect(hud.visible).assertFalse();
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Custom);
    });

    it('hudComponentsReplaceAPendingLoadingShowAtTheGraceDeadline', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      hud.showWithStatus('Loading');
      clock.advance(500);
      // iOS present() replaces the content that waits (pendingShow keeps its deadline): the deadline shows the components,
      // not the loading box.
      hud.showComponentsActions(CYLPlaceholderScenarioCatalog.componentsForScenario(CYLPlaceholderScenario.RetryButton),
        null);
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Custom);
    });

    it('hudResultAtItsGraceTimeEqualToItsDisplayTimeNeverShows', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      const appeared: string[] = [];
      const observer = (name: string, h: CYLPlaceholderHUD, status: string | null) => {
        if (h === hud) {
          appeared.push(name);
        }
      };
      CYLPlaceholderHUD.addObserver(observer);
      const duration = hud.displayDurationForString('Saved');
      // As iOS present(dismissAfter:): the hide is scheduled before the grace wait, so at an equal time the hide wins and
      // the result never appears (the docs: a grace time at least the display time never shows a result).
      hud.graceTimeInterval = duration;
      hud.showSuccessWithStatus('Saved');
      clock.advance(2000);
      expect(appeared.indexOf(CYLPlaceholderHUDWillAppearNotification)).assertEqual(-1);
      expect(hud.visible).assertFalse();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Hidden);
      // A grace time beyond the display time never shows it either.
      hud.graceTimeInterval = duration + 1;
      hud.showSuccessWithStatus('Saved');
      clock.advance(3000);
      CYLPlaceholderHUD.removeObserver(observer);
      expect(appeared.indexOf(CYLPlaceholderHUDWillAppearNotification)).assertEqual(-1);
      expect(hud.visible).assertFalse();
    });

    it('hudSetStatusDuringAPendingResultShowsTheLatestStatus', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 0.5;
      hud.showSuccessWithStatus('Saved');
      clock.advance(200);
      hud.setStatus('Almost');
      expect(hud.status).assertEqual('Almost');
      // The result appears at the grace deadline with the text set while it waited, the text hud.status returns.
      clock.advance(400);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Success);
      expect(hud.status).assertEqual('Almost');
      expect(hud.contentView !== null && hud.contentView.text === 'Almost').assertTrue();
    });

    it('hudPendingResultShowsItsOwnStatusNotAnEarlierOne', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.showSuccessWithStatus('Earlier');
      hud.dismiss();
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      hud.graceTimeInterval = 0.5;
      hud.showSuccessWithStatus('Saved');
      // No setStatus here: the status of the waiting result is the one it keeps, not the one of the earlier show.
      expect(hud.status).assertEqual('Saved');
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.contentView !== null && hud.contentView.text === 'Saved').assertTrue();
    });

    it('hudSetStatusDuringAPendingComponentsShowsTheLatestStatus', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      hud.showComponentsActions(CYLPlaceholderScenarioCatalog.componentsForScenario(CYLPlaceholderScenario.NoContent),
        null);
      clock.advance(500);
      hud.setStatus('Almost');
      expect(hud.status).assertEqual('Almost');
      clock.advance(600);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Custom);
      expect(hud.status).assertEqual('Almost');
    });

    it('hudSetStatusDuringAPendingLoadingShowShowsTheLatestStatus', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      hud.showWithStatus('Loading');
      clock.advance(500);
      hud.setStatus('Almost');
      clock.advance(500);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(hud.status).assertEqual('Almost');
      expect(hud.contentView !== null && hud.contentView.text === 'Almost').assertTrue();
    });

    it('hudGraceWaitOfAnotherStateSupersedesTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 1;
      let completions = 0;
      hud.show();
      hud.dismissWithDelayCompletion(3, () => {
        completions++;
      });
      clock.advance(500);
      // A progress that replaces the loading wait is a new presentation (iOS present()): the delayed dismiss runs only its
      // completion at 3 s, and the progress appears at the grace deadline and stays.
      hud.showProgressStatus(0.5, 'Half');
      clock.advance(3000);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(completions).assertEqual(1);
    });

    it('hudBoxProgressOfAnotherStateSupersedesTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.show();
      hud.dismissWithDelayCompletion(2, () => {
        completions++;
      });
      clock.advance(1000);
      // A box progress over the loading HUD is a new presentation (iOS present()): the delayed dismiss runs only its
      // completion at 2 s, and the progress stays.
      hud.showProgressStatus(0.5, 'Half');
      clock.advance(1200);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(completions).assertEqual(1);
    });

    it('hudTimedResultSupersedesADelayedDismissAskedBeforeIt', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      let completions = 0;
      hud.show();
      hud.dismissWithDelayCompletion(1, () => {
        completions++;
      });
      clock.advance(500);
      // A result is a new presentation (iOS present(dismissAfter:)) even over the HUD shown: the delayed dismiss runs only
      // its completion at 1 s, and the result stays until its own display time.
      hud.showSuccessWithStatus('Saved');
      clock.advance(700);
      expect(completions).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Success);
    });

    it('hudTopBarShownWhileItFadesSupersedesTheDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      let first = 0;
      let second = 0;
      hud.showProgress(0.5);
      hud.dismissWithCompletion(() => {
        first++;
      });
      clock.advance(250);
      // The bar is fading. The delay asked now is superseded by the bar shown again, a new presentation (iOS present()):
      // it runs only its completion at its own time, and the bar stays.
      hud.dismissWithDelayCompletion(1, () => {
        second++;
      });
      hud.showProgress(0.3);
      expect(first).assertEqual(1);
      clock.advance(2000);
      expect(second).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.showsTopBar).assertTrue();
    });

    it('hudTopBarFillHideSupersedesALaterDelayedDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      let first = 0;
      let second = 0;
      hud.showProgress(0.5);
      hud.dismissWithDelayCompletion(1, () => {
        first++;
      });
      hud.dismissWithDelayCompletion(2, () => {
        second++;
      });
      clock.advance(1100);
      // The first delay's hide (iOS dismissAnimated bumps the generation) supersedes the second delay, although the bar
      // was shown again while it filled: the second runs only its completion at 2 s, and the bar stays.
      hud.showProgress(0.3);
      expect(first).assertEqual(1);
      clock.advance(1300);
      expect(second).assertEqual(1);
      expect(hud.visible).assertTrue();
      expect(hud.showsTopBar).assertTrue();
    });

    it('hudTopBarIsABarWithoutTheBox', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      expect(hud.progressStyle).assertEqual(CYLPlaceholderHUDProgressStyle.Box);
      expect(hud.topBarHeight).assertEqual(3);
      hud.showProgressStatus(0.3, 'Loading');
      expect(hud.showsTopBar).assertFalse();
      expect(hud.contentView !== null).assertTrue();
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      hud.showProgressStatus(0.5, 'Loading');
      expect(hud.showsTopBar).assertTrue();
      expect(hud.contentView === null).assertTrue();
      expect(hud.placeholderView === null).assertTrue();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(hud.status).assertEqual('Loading');
      expect(hud.topBarProgress).assertClose(0.5, 0.0001);
      expect(hud.topBarAnimates).assertTrue();
      // A new page starts again from the left, at once.
      hud.showProgress(0.1);
      expect(hud.topBarProgress).assertClose(0.1, 0.0001);
      expect(hud.topBarAnimates).assertFalse();
      expect(hud.status).assertEqual('Loading');
      // The Custom style colors the bar with foregroundColor.
      expect(hud.topBarColor).assertEqual('#007AFF');
      hud.foregroundColor = '#FF0000';
      expect(hud.topBarColor).assertEqual('#FF0000');
      // A box replaces the bar; an indeterminate progress is the loading box.
      hud.showProgress(-1);
      expect(hud.showsTopBar).assertFalse();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      expect(hud.contentView !== null).assertTrue();
      // The view of an app's own container takes the bar over from the window overlay.
      const view = () => {
      };
      expect(hud.hasTopBarHost).assertFalse();
      hud.cylAttachTopBarView(view, true);
      hud.cylAttachTopBarView(view, true);
      expect(hud.hasTopBarHost).assertTrue();
      hud.cylDetachTopBarView(view, true);
      expect(hud.hasTopBarHost).assertFalse();
    });

    it('hudTopBarFillsThenFadesAt100PercentAndOnDismiss', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      // 1 while nothing is shown shows nothing.
      hud.showProgress(1);
      expect(hud.visible).assertFalse();
      expect(hud.activityCount).assertEqual(0);
      // Within the grace time too.
      hud.graceTimeInterval = 0.3;
      hud.showProgress(0.2);
      hud.showProgress(1);
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      expect(hud.activityCount).assertEqual(0);
      hud.graceTimeInterval = 0;
      // At 1 the bar fills (200 ms), fades (fadeOutAnimationDuration), then the HUD is hidden.
      hud.showProgress(0.6);
      hud.showProgress(1);
      expect(hud.topBarProgress).assertEqual(1);
      expect(hud.opacity).assertEqual(1);
      clock.advance(199);
      expect(hud.opacity).assertEqual(1);
      clock.advance(1);
      expect(hud.opacity).assertEqual(0);
      expect(hud.visible).assertTrue();
      clock.advance(150);
      expect(hud.visible).assertFalse();
      expect(hud.showsTopBar).assertFalse();
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Hidden);
      // A dismiss before 1 fills first too; its completion runs once, after the fade.
      let completions = 0;
      hud.showProgress(0.3);
      hud.dismissWithCompletion(() => {
        completions++;
      });
      expect(hud.visible).assertTrue();
      expect(hud.topBarProgress).assertEqual(1);
      // A dismiss while the bar already ends only adds its completion.
      clock.advance(100);
      hud.dismissWithCompletion(() => {
        completions += 10;
      });
      clock.advance(100);
      expect(hud.opacity).assertEqual(0);
      expect(completions).assertEqual(0);
      clock.advance(150);
      expect(hud.visible).assertFalse();
      expect(completions).assertEqual(11);
    });

    it('hudProgressShownWhileTheTopBarEndsSurvives', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.progressStyle = CYLPlaceholderHUDProgressStyle.TopBar;
      let completions = 0;
      // While it fills.
      hud.showProgress(0.5);
      hud.dismissWithCompletion(() => {
        completions++;
      });
      clock.advance(100);
      hud.showProgress(0.1);
      expect(completions).assertEqual(1);
      clock.advance(1000);
      expect(hud.visible).assertTrue();
      expect(hud.showsTopBar).assertTrue();
      expect(hud.opacity).assertEqual(1);
      expect(hud.topBarProgress).assertClose(0.1, 0.0001);
      // While it fades.
      hud.dismissWithCompletion(() => {
        completions++;
      });
      clock.advance(250);
      expect(hud.opacity).assertEqual(0);
      hud.showProgress(0.2);
      expect(completions).assertEqual(2);
      expect(hud.opacity).assertEqual(1);
      clock.advance(1000);
      expect(hud.visible).assertTrue();
      expect(hud.topBarProgress).assertClose(0.2, 0.0001);
      // A progress of 1 while the bar already ends does not start the end again.
      hud.showProgress(1);
      clock.advance(100);
      hud.showProgress(1);
      clock.advance(100);
      expect(hud.opacity).assertEqual(0);
      clock.advance(150);
      expect(hud.visible).assertFalse();
    });

    it('hudTimedStatesUseDisplayDuration', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      expect(hud.displayDurationForString(null)).assertEqual(1.5);
      expect(hud.displayDurationForString('x'.repeat(50))).assertClose(3.5, 0.0001);
      expect(hud.displayDurationForString('x'.repeat(500))).assertEqual(5);
      hud.show();
      hud.showSuccessWithStatus('Saved');
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Success);
      expect(hud.activityCount).assertEqual(0);
      expect(hud.contentView !== null).assertTrue();
      clock.advance(1400);
      expect(hud.visible).assertTrue();
      clock.advance(300);
      expect(hud.visible).assertFalse();
      hud.showErrorWithStatus('x'.repeat(50));
      clock.advance(3400);
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Error);
      clock.advance(300);
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Hidden);
    });

    it('hudGraceAndProgress', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      hud.graceTimeInterval = 0.5;
      hud.showWithStatus('Wait');
      expect(hud.visible).assertFalse();
      hud.popActivity();
      clock.advance(1000);
      expect(hud.visible).assertFalse();
      hud.graceTimeInterval = 0;
      hud.showProgressStatus(1.7, 'Uploading');
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Progress);
      expect(hud.progress).assertEqual(1);
      expect(hud.activityCount).assertEqual(1);
      hud.showProgress(0.25);
      expect(hud.progress).assertEqual(0.25);
      expect(hud.status).assertEqual('Uploading');
      expect(hud.activityCount).assertEqual(1);
      hud.showProgressStatus(-1, 'Working');
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Loading);
      hud.setStatus('Almost');
      expect(hud.contentView !== null && hud.contentView.text === 'Almost').assertTrue();
    });

    it('hudDismissDelayCompletionAndNotifications', 0, () => {
      const clock = makeHUD();
      const hud = new CYLPlaceholderHUD(null);
      hud.scheduler = clock;
      const names: string[] = [];
      const observer = (name: string, h: CYLPlaceholderHUD, status: string | null) => {
        if (h === hud) {
          names.push(name);
        }
      };
      CYLPlaceholderHUD.addObserver(observer);
      let completed = 0;
      hud.showScenarioActions(CYLPlaceholderScenario.RetryButton, null);
      expect(hud.state).assertEqual(CYLPlaceholderHUDState.Custom);
      expect(hud.placeholderView !== null).assertTrue();
      clock.advance(200);
      hud.dismissWithDelayCompletion(1, () => {
        completed++;
      });
      clock.advance(900);
      expect(hud.visible).assertTrue();
      clock.advance(300);
      expect(hud.visible).assertFalse();
      expect(completed).assertEqual(1);
      CYLPlaceholderHUD.removeObserver(observer);
      expect(names[0]).assertEqual(CYLPlaceholderHUDWillAppearNotification);
      expect(names[1]).assertEqual(CYLPlaceholderHUDDidAppearNotification);
      expect(names[names.length - 1]).assertEqual(CYLPlaceholderHUDDidDisappearNotification);
    });

    it('hudColorsSelectCustomStyle', 0, () => {
      const hud = new CYLPlaceholderHUD(null);
      expect(hud.style).assertEqual(CYLPlaceholderHUDStyle.Automatic);
      hud.foregroundColor = '#FF0000';
      expect(hud.style).assertEqual(CYLPlaceholderHUDStyle.Custom);
      expect(hud.contentColor).assertEqual('#FF0000');
      hud.font = null;
      expect(hud.font).assertEqual(15);
      hud.style = CYLPlaceholderHUDStyle.Dark;
      expect(hud.isDark).assertTrue();
      expect(CYLPlaceholderHUD.sharedHUD === CYLPlaceholderHUD.sharedHUD).assertTrue();
    });

    it('parsesConfigurations', 0, () => {
      CYLPlaceholderLocalization.language = 'en';
      const json = CYLPlaceholderConfiguration.parseJSON('{"scenario":"retryButton","overrides":[{"index":1,' +
        '"highlightStyle":"shrink","spacingBefore":12}],"backgroundAction":"","accessibilityIdentifier":"p"}');
      expect(json !== null).assertTrue();
      let error = '';
      const m = CYLPlaceholderStackViewModel.initWithConfiguration(json, null, (e: string) => {
        error = e;
      });
      expect(m !== null).assertTrue();
      if (m !== null) {
        expect(m.scenario).assertEqual(CYLPlaceholderScenario.RetryButton);
        expect(m.backgroundAction === null).assertTrue();
        expect(m.accessibilityIdentifier).assertEqual('p');
        expect(m.entries[1].spacingBefore).assertEqual(12);
        expect(m.entries[1].view.tapHighlightStyle).assertEqual(CYLPlaceholderTapHighlightStyle.Shrink);
        expect(m.componentViewForAction(CYLPlaceholderActions.Retry) !== null).assertTrue();
      }
      const bad = CYLPlaceholderConfiguration.parseJSON('{"overrides":[]}');
      expect(CYLPlaceholderStackViewModel.initWithConfiguration(bad, null, (e: string) => {
        error = e;
      }) === null).assertTrue();
      expect(error).assertEqual('The configuration needs a "scenario" or "components".');
      expect(CYLPlaceholderConfiguration.parseJSON('[1]') === null).assertTrue();
      const plist = CYLPlaceholderConfiguration.parseText('<?xml version="1.0"?><plist version="1.0"><dict>' +
        '<key>components</key><array><dict><key>type</key><string>hint</string><key>text</key>' +
        '<string>A &amp; B</string></dict></array><key>n</key><integer>3</integer><key>t</key><true/></dict></plist>',
        'a.plist');
      expect(plist !== null).assertTrue();
      if (plist !== null) {
        expect(plist['n'] as number).assertEqual(3);
        expect(plist['t'] as boolean).assertTrue();
        const fromPlist = CYLPlaceholderStackViewModel.initWithConfiguration(plist);
        expect(fromPlist !== null && fromPlist.entries[0].view.text === 'A & B').assertTrue();
      }
      expect(CYLPlaceholderConfiguration.parsePropertyList('bplist00') === null).assertTrue();
      const text: Record<string, Object> = { 'textKey': 'CYLPlaceholderStatusNetworkUnavailable', 'text': 'x' };
      expect(CYLPlaceholderConfiguration.configuredText(text, 'text', 'textKey'))
        .assertEqual('Network unavailable, Check network');
      expect(CYLPlaceholderStackViewModel.initWithContentsOfURL('/nonexistent/a.json') === null).assertTrue();
    });

    it('networkMonitorRules', 0, () => {
      const monitor = new CYLPlaceholderNetworkMonitor();
      expect(monitor.networkStatus).assertEqual(CYLPlaceholderNetworkStatus.Unknown);
      expect(monitor.reachable).assertTrue();
      expect(CYLPlaceholderNetworkMonitor.statusForBearerTypes([1])).assertEqual(
        CYLPlaceholderNetworkStatus.ReachableViaWiFi);
      expect(CYLPlaceholderNetworkMonitor.statusForBearerTypes([0])).assertEqual(
        CYLPlaceholderNetworkStatus.ReachableViaWWAN);
      expect(CYLPlaceholderNetworkMonitor.statusForBearerTypes([3])).assertEqual(
        CYLPlaceholderNetworkStatus.ReachableViaWiredEthernet);
      expect(CYLPlaceholderNetworkMonitor.statusForBearerTypes([4])).assertEqual(
        CYLPlaceholderNetworkStatus.ReachableViaOther);
      expect(CYLPlaceholderNetworkMonitor.nameForStatus(CYLPlaceholderNetworkStatus.NotReachable))
        .assertEqual('not reachable');
      const seen: CYLPlaceholderNetworkStatus[] = [];
      monitor.setNetworkStatusChangeBlock((s: CYLPlaceholderNetworkStatus) => {
        seen.push(s);
      });
      monitor.applyCapabilities(null, null);
      expect(seen.length).assertEqual(0);
      monitor.beginManualMonitoringForTesting();
      expect(monitor.monitoring).assertTrue();
      monitor.applyCapabilities([0], [12]);
      expect(monitor.expensive).assertTrue();
      monitor.applyCapabilities([0], [12]);
      monitor.applyCapabilities(null, null);
      expect(monitor.reachable).assertFalse();
      expect(seen.length).assertEqual(2);
    });

    it('statusBarAndPageDisplay', 0, () => {
      CYLPlaceholderLocalization.language = 'en';
      const bar = CYLPlaceholderStatusViewModel.initWithFrame();
      expect(bar.text).assertEqual('Network unavailable, Check network');
      const order: string[] = [];
      bar.delegate = {
        statusViewClicked: (sender: CYLPlaceholderStatusViewModel) => {
          order.push('delegate');
        }
      };
      bar.tapHandler = (v: CYLPlaceholderStatusViewModel) => {
        order.push('handler');
      };
      bar.performTap();
      expect(order.join(',')).assertEqual('delegate,handler');
      let error = '';
      const config: Record<string, Object> = { 'text': 'Offline', 'backgroundColor': '#FFC7C7' };
      const custom = CYLPlaceholderStatusViewModel.initWithConfiguration(config);
      expect(custom !== null && custom.text === 'Offline').assertTrue();
      const wrong: Record<string, Object> = { 'titleColor': 'red-ish' };
      expect(CYLPlaceholderStatusViewModel.initWithConfiguration(wrong, (e: string) => {
        error = e;
      }) === null).assertTrue();
      expect(error).assertEqual('"titleColor" is not a color.');

      let items = 0;
      const list = new CYLPlaceholderListController(() => items);
      list.cyl_placeholderViewBlock((t: CYLPlaceholderListController) =>
      CYLPlaceholderStackViewModel.initWithScenario(CYLPlaceholderScenario.NoContent));
      const page = new CYLPlaceholderStatusController();
      const monitor = new CYLPlaceholderNetworkMonitor();
      page.networkMonitor = monitor;
      page.cyl_placeholderScrollView = list;
      expect(page.cyl_statusDisplay).assertEqual(CYLPlaceholderStatusDisplay.Placeholder);
      expect(list.placeholder !== null).assertTrue();
      page.cyl_statusDisplay = CYLPlaceholderStatusDisplay.StatusBar;
      expect(page.statusBarVisible).assertTrue();
      expect(list.cyl_placeholderHidden).assertTrue();
      expect(list.placeholder === null).assertTrue();
      const applied: Record<string, Object> = { 'display': 'none' };
      expect(page.cyl_applyStatusConfiguration(applied)).assertTrue();
      expect(page.statusBarVisible).assertFalse();
      const barOnly: Record<string, Object> = { 'statusBar': true };
      expect(page.cyl_applyStatusConfiguration(barOnly)).assertTrue();
      expect(page.cyl_statusDisplay).assertEqual(CYLPlaceholderStatusDisplay.All);
      const invalid: Record<string, Object> = { 'display': 'sometimes' };
      expect(page.cyl_applyStatusConfiguration(invalid)).assertFalse();
      expect(page.cyl_statusDisplay).assertEqual(CYLPlaceholderStatusDisplay.All);

      page.cyl_statusDisplay = CYLPlaceholderStatusDisplay.Placeholder;
      monitor.beginManualMonitoringForTesting();
      page.cyl_showsStatusViewWhenOffline = true;
      monitor.applyCapabilities(null, null);
      expect(page.cyl_statusDisplay).assertEqual(CYLPlaceholderStatusDisplay.All);
      expect(page.statusBarAnimated).assertTrue();
      monitor.applyCapabilities([1], [11, 12]);
      expect(page.cyl_statusDisplay).assertEqual(CYLPlaceholderStatusDisplay.Placeholder);
      page.cyl_showsStatusViewWhenOffline = false;
      monitor.stopMonitoring();
    });

    it('listPlaceholderHidesLoadMore', 0, () => {
      // An empty list has nothing more to load: its footer and trailer hide while the placeholder shows (the header
      // stays) and show again with the data; a footer the app hid itself stays hidden (iOS bbd1190).
      let items = 0;
      const list = new CYLPlaceholderListController(() => items);
      const scrollView = new CYLRefreshScrollViewModel();
      const header = new CYLRefreshNormalHeaderModel();
      const footer = new CYLRefreshAutoNormalFooterModel();
      const trailer = new CYLRefreshNormalTrailerModel();
      scrollView.cyl_header = header;
      scrollView.cyl_footer = footer;
      scrollView.cyl_trailer = trailer;
      list.refreshScrollView = scrollView;
      list.cyl_placeholderViewBlock((t: CYLPlaceholderListController) =>
      CYLPlaceholderStackViewModel.initWithScenario(CYLPlaceholderScenario.RetryButton));
      expect(list.placeholder !== null).assertTrue();
      expect(footer.hidden).assertTrue();
      expect(trailer.hidden).assertTrue();
      expect(header.hidden).assertFalse();
      items = 3;
      list.cyl_reloadData();
      expect(list.placeholder === null).assertTrue();
      expect(footer.hidden).assertFalse();
      expect(trailer.hidden).assertFalse();
      footer.hidden = true;
      items = 0;
      list.cyl_reloadData();
      items = 3;
      list.cyl_reloadData();
      expect(footer.hidden).assertTrue();
    });

    it('listPlaceholderRules', 0, () => {
      let items = 0;
      let made = 0;
      let normal = 0;
      const list = new CYLPlaceholderListController(() => items);
      list.cyl_placeholderViewBlockBackToNormalBlock((t: CYLPlaceholderListController) => {
        made++;
        return CYLPlaceholderStackViewModel.initWithScenario(CYLPlaceholderScenario.NoContent);
      }, (t: CYLPlaceholderListController) => {
        normal++;
      });
      expect(made).assertEqual(1);
      list.reloadData();
      expect(made).assertEqual(1);
      list.cyl_reloadData();
      expect(made).assertEqual(2);
      items = 3;
      list.cyl_reloadData();
      expect(list.placeholder === null).assertTrue();
      expect(normal).assertEqual(1);
      items = 0;
      list.cyl_placeholderHidden = true;
      list.cyl_reloadData();
      expect(list.placeholder === null).assertTrue();
      list.cyl_placeholderHidden = false;
      expect(list.placeholder !== null).assertTrue();
      list.cyl_placeholderViewBlock(null);
      expect(list.placeholder === null).assertTrue();
    });
  });
}
