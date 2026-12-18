// [EN] UNVERIFIED (static, 2026-12-18): never compiled, never run with React Native for OpenHarmony (RNOH). The RNOH package of the
//      placeholder: the HUD TurboModule and the stack's ArkTS leaf component. The app adds `new CYLPlaceholderRNPackage()` to its
//      package list and registers `CYLPlaceholderStackBuilder` for the component name `CYLPlaceholderStack` (see harmony/README.md).
// [CN] 未验证（静态编写，2026-12-18）：从未编译，从未在 React Native for OpenHarmony（RNOH）上运行。占位的 RNOH 包：HUD 的 TurboModule
//      与占位栈的 ArkTS 叶子组件。应用把 `new CYLPlaceholderRNPackage()` 加入包列表，并把 `CYLPlaceholderStackBuilder` 注册为组件名 `CYLPlaceholderStack`（见 harmony/README.md）。
import { RNOHPackage } from '@rnoh/react-native-openharmony';
import type { UITurboModule, UITurboModuleContext } from '@rnoh/react-native-openharmony';
import { CYLPlaceholderHUDTurboModule } from './CYLPlaceholderHUDTurboModule';

export class CYLPlaceholderRNPackage extends RNOHPackage {
  getUITurboModuleFactoryByNameMap(): Map<string, (ctx: UITurboModuleContext) => UITurboModule | null> {
    const factories = new Map<string, (ctx: UITurboModuleContext) => UITurboModule | null>();
    factories.set(CYLPlaceholderHUDTurboModule.NAME, (ctx: UITurboModuleContext) => new CYLPlaceholderHUDTurboModule(ctx));
    return factories;
  }
}
