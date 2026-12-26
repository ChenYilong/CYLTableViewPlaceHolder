// [EN] UNVERIFIED (static, 2026-12-18): the codegen spec of the HUD TurboModule for React Native for OpenHarmony. It has the shape of the
//      JavaScript side that already exists (`NativeModules.CYLPlaceholderHUD.call(method, args)` and the event "CYLPlaceholderHUDAction").
// [CN] 未验证（静态编写，2026-12-18）：React Native for OpenHarmony 的 HUD TurboModule 的 codegen 规格，形状与已有的 JavaScript 侧一致。
import type { TurboModule } from 'react-native';
import { TurboModuleRegistry } from 'react-native';

export interface Spec extends TurboModule {
  // eslint-disable-next-line @typescript-eslint/no-wrapper-object-types -- `Object` is the React Native codegen spelling
  call(method: string, args: Object | null): void;
  addListener(eventName: string): void;
  removeListeners(count: number): void;
}

export default TurboModuleRegistry.get<Spec>('CYLPlaceholderHUD');
