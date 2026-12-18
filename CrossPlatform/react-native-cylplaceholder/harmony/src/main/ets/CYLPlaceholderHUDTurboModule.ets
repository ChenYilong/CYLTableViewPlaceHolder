// [EN] UNVERIFIED (static, 2026-12-18): drives the ArkTS CYLPlaceholderHUD from `NativeModules.CYLPlaceholderHUD.call(method, args)`, the
//      method names and arguments of the Flutter plugin and of CYLPlaceholderHUDBase (`showWithStatus {status}`, `showProgress {progress,
//      status}`, `showComponents {components}`, `dismissWithDelay {delay}`, ...). A tapped HUD button is sent back as the device event
//      "CYLPlaceholderHUDAction" with the action name.
// [CN] 未验证（静态编写，2026-12-18）：由 `NativeModules.CYLPlaceholderHUD.call(method, args)` 驱动 ArkTS 的 CYLPlaceholderHUD，方法名与参数同
//      Flutter 插件和 CYLPlaceholderHUDBase。点击 HUD 按钮后以设备事件 "CYLPlaceholderHUDAction" 把动作名送回。
import { TurboModule } from '@rnoh/react-native-openharmony/ts';
import type { TurboModuleContext } from '@rnoh/react-native-openharmony/ts';
import { window } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import {
  CYLPlaceholderComponent,
  CYLPlaceholderHUD,
  CYLPlaceholderStackViewModel
} from 'cyl-table-view-place-holder';

export class CYLPlaceholderHUDTurboModule extends TurboModule {
  static readonly NAME = 'CYLPlaceholderHUD';
  private hud: CYLPlaceholderHUD | null = null;

  constructor(ctx: TurboModuleContext) {
    super(ctx);
  }

  addListener(eventName: string): void {
  }

  removeListeners(count: number): void {
  }

  call(method: string, args: Record<string, Object> | null): void {
    this.withHud((hud: CYLPlaceholderHUD) => this.dispatch(hud, method, args));
  }

  private withHud(run: (hud: CYLPlaceholderHUD) => void): void {
    if (this.hud !== null) {
      run(this.hud);
      return;
    }
    // [EN] The HUD covers the last window of the app's ability; its UIContext is the containerView. [CN] HUD 覆盖应用能力的最后一个窗口，其 UIContext 即 containerView。
    window.getLastWindow(this.ctx.uiAbilityContext as common.Context).then((win: window.Window) => {
      this.hud = new CYLPlaceholderHUD(win.getUIContext());
      run(this.hud);
    }).catch((error: Error) => {
      console.error(`cyl-placeholder-rn: ${error.message}`);
    });
  }

  private dispatch(hud: CYLPlaceholderHUD, method: string, args: Record<string, Object> | null): void {
    const status: string | null = typeof args?.['status'] === 'string' ? args['status'] as string : null;
    switch (method) {
      case 'show':
        hud.show();
        break;
      case 'showWithStatus':
        hud.showWithStatus(status);
        break;
      case 'showProgress':
        hud.showProgressStatus(typeof args?.['progress'] === 'number' ? args['progress'] as number : -1, status);
        break;
      case 'setStatus':
        hud.setStatus(status);
        break;
      case 'showInfoWithStatus':
        hud.showInfoWithStatus(status);
        break;
      case 'showSuccessWithStatus':
        hud.showSuccessWithStatus(status);
        break;
      case 'showErrorWithStatus':
        hud.showErrorWithStatus(status);
        break;
      case 'showComponents':
        this.showComponents(hud, args);
        break;
      case 'popActivity':
        hud.popActivity();
        break;
      case 'dismiss':
        hud.dismiss();
        break;
      case 'dismissWithDelay':
        hud.dismissWithDelay(typeof args?.['delay'] === 'number' ? args['delay'] as number : 0);
        break;
      default:
        break;
    }
  }

  private showComponents(hud: CYLPlaceholderHUD, args: Record<string, Object> | null): void {
    const maps = (args?.['components'] as Array<Record<string, Object>> | undefined) ?? [];
    const components: CYLPlaceholderComponent[] = [];
    const handlers = new Map<string, (placeholder: CYLPlaceholderStackViewModel, action: string) => void>();
    maps.forEach((dictionary: Record<string, Object>) => {
      const component = CYLPlaceholderComponent.componentWithDictionary(dictionary, (message: string) => {
        console.error(`cyl-placeholder-rn: ${message}`);
      });
      if (component === null) {
        return;
      }
      components.push(component);
      const action = dictionary['action'];
      if (typeof action === 'string' && action.length > 0) {
        handlers.set(action, (placeholder: CYLPlaceholderStackViewModel, name: string) => {
          this.ctx.rnInstance.emitDeviceEvent('CYLPlaceholderHUDAction', name);
        });
      }
    });
    hud.showComponentsActions(components, handlers);
  }
}
