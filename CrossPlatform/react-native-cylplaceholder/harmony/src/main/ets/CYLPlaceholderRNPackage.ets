// [EN] UNVERIFIED (static, 2026-12-18): never compiled, never run with React Native for OpenHarmony (RNOH). The RNOH package of the
//      placeholder: the HUD TurboModule and the stack's ArkTS leaf component. The app adds `new CYLPlaceholderRNPackage()` to its
//      package list and registers `CYLPlaceholderStackBuilder` for the component name `CYLPlaceholderStack` (see harmony/README.md).
// [CN] 未验证（静态编写，2026-12-18）：从未编译，从未在 React Native for OpenHarmony（RNOH）上运行。占位的 RNOH 包：HUD 的 TurboModule
//      与占位栈的 ArkTS 叶子组件。应用把 `new CYLPlaceholderRNPackage()` 加入包列表，并把 `CYLPlaceholderStackBuilder` 注册为组件名 `CYLPlaceholderStack`（见 harmony/README.md）。
import { RNPackage, TurboModulesFactory } from '@rnoh/react-native-openharmony/ts';
import type { TurboModule, TurboModuleContext } from '@rnoh/react-native-openharmony/ts';
import { CYLPlaceholderHUDTurboModule } from './CYLPlaceholderHUDTurboModule';

const HUD_MODULE_NAME = 'CYLPlaceholderHUD';

class CYLPlaceholderTurboModulesFactory extends TurboModulesFactory {
  createTurboModule(name: string): TurboModule | null {
    if (name === HUD_MODULE_NAME) {
      return new CYLPlaceholderHUDTurboModule(this.ctx);
    }
    return null;
  }

  hasTurboModule(name: string): boolean {
    return name === HUD_MODULE_NAME;
  }
}

export class CYLPlaceholderRNPackage extends RNPackage {
  createTurboModulesFactory(ctx: TurboModuleContext): TurboModulesFactory {
    return new CYLPlaceholderTurboModulesFactory(ctx);
  }
}
