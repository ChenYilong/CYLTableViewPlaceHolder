import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { CYLPlaceholderAnimationSetDefaultContext } from 'cyl-table-view-place-holder';
import { cyl_updateColorMode } from 'cyl-tab-bar-controller';
import { ExampleRegisterAnimationEngines } from '../engines/ExampleAnimationEngines';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (e) {
      hilog.warn(DOMAIN, 'testTag', 'setColorMode failed');
    }
    // The tab bar draws its dark colors when it is told the color mode, now and on every change.
    cyl_updateColorMode(this.context.config.colorMode);
    CYLPlaceholderAnimationSetDefaultContext(this.context);
    // The badge a scenario's page puts on its first icon: `aa start ... --ps cylBadge 120` ("dot" is a dot).
    AppStorage.setOrCreate<string>('cylBadge', (want.parameters?.['cylBadge'] as string | undefined) ?? '');
    // The core plays no Lottie, PAG or Rive by itself: the example registers the engines it depends on.
    ExampleRegisterAnimationEngines(this.context);
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onConfigurationUpdate(config: Configuration): void {
    cyl_updateColorMode(config.colorMode);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}