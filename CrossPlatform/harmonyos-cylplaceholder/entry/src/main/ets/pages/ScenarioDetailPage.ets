// CYLScenarioDetailViewController: one scenario on an empty plain table; the right bar items read "Tap: on | Clear".
//
// - retry:          the Loading scenario for 1.2 s, then 12 rows and a feedback; "Clear" empties the table again
// - contactSupport: opens the support page
// - openSettings:   opens the app's page in Settings
// - goShopping:     a short confirmation
// - chooseManually: a short confirmation (the location permission scenario offers to pick an address by hand)
// - done:           goes back
// "Tap: on/off" switches every component's tap (off keeps the components visible but inert).
// Under the placeholder, the playback controls of docs/Example-Animation-Playback.md act on every animated component:
// Play all restarts them from 0, the speed and the loop apply live (the loop starts as the scenario's own setting).
import { common, Want } from '@kit.AbilityKit';
import {
  CYLPlaceholderAction,
  CYLPlaceholderActionHandler,
  CYLPlaceholderActions,
  CYLPlaceholderScenario,
  CYLPlaceholderScenarioCatalog,
  CYLPlaceholderStackView,
  CYLPlaceholderStackViewModel,
  CYLPlaceholderViewModel
} from 'cyl-table-view-place-holder';
import { effectiveLanguage, showFeedback, t } from '../common/L10n';
import { PlaybackControls, repeatCountForLoop } from '../common/Playback';
import { Route, RouteParam, pop, push } from '../common/Routes';
import { BarButton, UiColor, NavTitle } from '../common/Ui';

/** Opens the app's page in the Settings app (UIApplication.openSettingsURLString). */
export function openAppSettings(context: UIContext): void {
  const host = context.getHostContext() as common.UIAbilityContext;
  const want: Want = {
    bundleName: 'com.huawei.hmos.settings',
    abilityName: 'com.huawei.hmos.settings.MainAbility',
    uri: 'application_info_entry',
    parameters: { 'pushParams': host.abilityInfo.bundleName }
  };
  host.startAbility(want).catch(() => {
  });
}

/** The detail of the PageLoadFailed demo: an address and a WebView error name (identifiers, not translated). */
const PAGE_LOAD_FAILED_DETAIL: string = 'https://example.invalid/articles/2026/12/a-long-address-that-wraps\nERR_NAME_NOT_RESOLVED';

@Component
export struct ScenarioDetailPage {
  param: RouteParam = new RouteParam();
  @State placeholder: CYLPlaceholderStackViewModel = new CYLPlaceholderStackViewModel();
  @State rows: string[] = [];
  @State interactionEnabled: boolean = true;
  @State speed: number = 1;
  @State loop: boolean = false;
  /** Whether the loop switch was touched; until then each component keeps the scenario's repeat count. */
  private loopChosen: boolean = false;
  private isLoading: boolean = false;
  private scenario: CYLPlaceholderScenario = CYLPlaceholderScenario.NoContent;
  private timer: number = -1;

  aboutToAppear(): void {
    const scenario = CYLPlaceholderScenarioCatalog.scenarioNamed(this.param.value);
    if (scenario !== null) {
      this.scenario = scenario;
    }
    this.reloadData();
    this.loop = this.placeholder.componentViews.some((c: CYLPlaceholderViewModel) => c.animationRepeatCount === 0);
  }

  aboutToDisappear(): void {
    clearTimeout(this.timer);
  }

  /** tableView.reloadData(): the placeholder is made again (cyl_placeholderViewBlock). */
  private reloadData(): void {
    if (this.isLoading) {
      this.placeholder = CYLPlaceholderStackViewModel.initWithScenario(CYLPlaceholderScenario.Loading);
      return;
    }
    const placeholder = this.makeScenarioPlaceholder();
    placeholder.componentViews.forEach((component: CYLPlaceholderViewModel) => {
      component.tapInteractionEnabled = this.interactionEnabled;
    });
    // The launch parameter `cylBadge` (EntryAbility): empty, the default, shows no badge.
    const badge = AppStorage.get<string>('cylBadge') ?? '';
    if (badge.length > 0 && placeholder.componentViews.length > 0) {
      placeholder.componentViews[0].badgeValue = badge === 'dot' ? '' : badge;
    }
    this.placeholder = placeholder;
    this.applyPlayback();
  }

  /** The current speed (and the loop, once chosen) on every component of the placeholder. */
  private applyPlayback(): void {
    this.placeholder.componentViews.forEach((c: CYLPlaceholderViewModel) => {
      c.setPlaceholderAnimationSpeed(this.speed);
      if (this.loopChosen) {
        c.animationRepeatCount = repeatCountForLoop(this.loop);
      }
    });
  }

  private playAll(): void {
    this.placeholder.componentViews.forEach((c: CYLPlaceholderViewModel) => c.playPlaceholderAnimation());
  }

  private applyLoop(loop: boolean): void {
    this.loopChosen = true;
    this.applyPlayback();
    if (loop) {
      this.playAll();
    }
  }

  private makeScenarioPlaceholder(): CYLPlaceholderStackViewModel {
    const context = this.getUIContext();
    const actions: Map<CYLPlaceholderAction, CYLPlaceholderActionHandler> = new Map();
    actions.set(CYLPlaceholderActions.Retry, (p: CYLPlaceholderStackViewModel, a: CYLPlaceholderAction) => this.retry());
    actions.set(CYLPlaceholderActions.ContactSupport,
      (p: CYLPlaceholderStackViewModel, a: CYLPlaceholderAction) => push(Route.Support));
    actions.set(CYLPlaceholderActions.OpenSettings,
      (p: CYLPlaceholderStackViewModel, a: CYLPlaceholderAction) => openAppSettings(context));
    actions.set(CYLPlaceholderActions.GoShopping, (p: CYLPlaceholderStackViewModel, a: CYLPlaceholderAction) =>
    showFeedback(context, t('CYLScenarioFeedbackGoShopping')));
    actions.set(CYLPlaceholderActions.ChooseManually, (p: CYLPlaceholderStackViewModel, a: CYLPlaceholderAction) =>
    showFeedback(context, t('CYLScenarioFeedbackChooseManually')));
    actions.set(CYLPlaceholderActions.Done, (p: CYLPlaceholderStackViewModel, a: CYLPlaceholderAction) => pop());
    if (this.scenario === CYLPlaceholderScenario.PageLoadFailed) {
      // The caller's detail: the address and the error (sample data, as a web view would pass them).
      return CYLPlaceholderStackViewModel.initWithComponents(
        CYLPlaceholderScenarioCatalog.componentsForPageLoadFailed(PAGE_LOAD_FAILED_DETAIL), actions);
    }
    return CYLPlaceholderStackViewModel.initWithScenario(this.scenario, actions);
  }

  private retry(): void {
    this.isLoading = true;
    this.reloadData();
    clearTimeout(this.timer);
    this.timer = setTimeout(() => {
      this.isLoading = false;
      const rows: string[] = [];
      for (let i = 1; i <= 12; i++) {
        rows.push(t('CYLScenarioFormatItem', i));
      }
      this.rows = rows;
      this.reloadData();
      showFeedback(this.getUIContext(), t('CYLScenarioFeedbackRetry'));
    }, 1200);
  }

  private clear(): void {
    clearTimeout(this.timer);
    this.isLoading = false;
    this.rows = [];
    this.reloadData();
  }

  private toggleInteraction(): void {
    this.interactionEnabled = !this.interactionEnabled;
    this.reloadData();
  }

  @Builder
  barItems() {
    Row() {
      Text(t(this.interactionEnabled ? 'CYLScenarioInteractionOn' : 'CYLScenarioInteractionOff'))
        .accessibilityRole(AccessibilityRoleType.BUTTON)
        .fontSize(17)
        .fontColor(UiColor.teal)
        .padding({ left: 8, right: 8, top: 6, bottom: 6 })
        .id('interactionToggle')
        .onClick(() => this.toggleInteraction())
      BarButton(t('CYLScenarioActionClear'), () => this.clear())
    }
    .height('100%')
  }


  @Builder
  navTitle() {
    NavTitle(CYLPlaceholderScenarioCatalog.localizedNameForScenario(this.scenario))
  }

  build() {
    NavDestination() {
      if (this.rows.length > 0) {
        List() {
          ForEach(this.rows, (row: string) => {
            ListItem() {
              Row() {
                Text('📄').fontSize(18).fontColor(UiColor.teal).width(26).margin({ right: 12 })
                Text(row).fontSize(17)
              }
              .width('100%')
              .height(44)
              .padding({ left: 16, right: 16 })
            }
          }, (row: string) => row)
        }
        .divider({ strokeWidth: 0.5, color: UiColor.separator, startMargin: 54 })
        .width('100%')
        .height('100%')
      } else {
        Column() {
          CYLPlaceholderStackView({ model: this.placeholder })
            .layoutWeight(1)
          PlaybackControls({
            language: effectiveLanguage(),
            speed: $speed,
            loop: $loop,
            onPlayAll: () => this.playAll(),
            onSpeed: (speed: number) => this.applyPlayback(),
            onLoop: (loop: boolean) => this.applyLoop(loop)
          })
        }
        .width('100%')
        .height('100%')
      }
    }
    .title(this.navTitle)
    .menus(this.barItems)
    .backgroundColor(UiColor.background)
  }
}
