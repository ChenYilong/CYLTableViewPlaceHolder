// [EN] UNVERIFIED (static, 2026-12-18): never compiled, never run. Hosts the ArkTS CYLPlaceholderView and CYLPlaceholderStackView
//      for the Dart widgets, and drives the ArkTS CYLPlaceholderHUD from the method channel `flutter_cylplaceholder/hud`.
//      The channel names and methods are the ones of the Android half (FlutterCylplaceholderPlugin.kt), so the Dart side is shared.
//      Handled: view "update" (restartAnimation; animationLoops and animationSpeed are accepted and not applied yet), "onTap",
//      stack "onAction", HUD show / showWithStatus / showProgress / setStatus / showInfoWithStatus / showSuccessWithStatus /
//      showErrorWithStatus / showComponents / popActivity / dismiss / dismissWithDelay and "onAction". Not handled: the refresh
//      (it stays the Dart implementation on HarmonyOS).
// [CN] 未验证（静态编写，2026-12-18）：从未编译，从未运行。为 Dart 组件承载 ArkTS 的 CYLPlaceholderView 与 CYLPlaceholderStackView，
//      并通过方法通道 `flutter_cylplaceholder/hud` 驱动 ArkTS 的 CYLPlaceholderHUD。通道名与方法同 Android 一半
//      （FlutterCylplaceholderPlugin.kt），因此 Dart 侧共用。已处理：视图的 "update"（restartAnimation；animationLoops 与
//      animationSpeed 接受但尚未应用）、"onTap"、占位栈的 "onAction"、HUD 的各个方法与 "onAction"。未处理：刷新（在鸿蒙上仍用 Dart 实现）。
import {
  Any,
  AbilityAware,
  AbilityPluginBinding,
  BinaryMessenger,
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
  PlatformView,
  PlatformViewFactory,
  StandardMessageCodec
} from '@ohos/flutter_ohos';
import { Params } from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformView';
import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import {
  CYLPlaceholderComponent,
  CYLPlaceholderHUD,
  CYLPlaceholderStackEntry,
  CYLPlaceholderStackView,
  CYLPlaceholderStackViewModel,
  CYLPlaceholderView,
  CYLPlaceholderViewModel
} from 'cyl-table-view-place-holder';

const VIEW_TYPE = 'flutter_cylplaceholder/CYLPlaceholderView';
const STACK_VIEW_TYPE = 'flutter_cylplaceholder/CYLPlaceholderStackView';
const HUD_CHANNEL = 'flutter_cylplaceholder/hud';

export default class FlutterCylplaceholderOhosPlugin implements FlutterPlugin, AbilityAware, MethodCallHandler {
  private hudChannel: MethodChannel | null = null;
  private hud: CYLPlaceholderHUD | null = null;
  // [EN] One pending creation shared by every call that arrives before the window is known: two calls must not make two HUDs, and the calls
  //      keep their order (promise callbacks run in the order they were added). [CN] 窗口未就绪时到达的调用共用同一次创建：不能建出两个 HUD，且保持调用顺序。
  private hudPromise: Promise<CYLPlaceholderHUD> | null = null;
  private abilityContext: common.UIAbilityContext | null = null;

  getUniqueClassName(): string {
    return 'FlutterCylplaceholderOhosPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    binding.getPlatformViewRegistry()?.registerViewFactory(VIEW_TYPE, new CYLPlaceholderViewFactory(binding.getBinaryMessenger()));
    binding.getPlatformViewRegistry()?.registerViewFactory(STACK_VIEW_TYPE, new CYLPlaceholderStackViewFactory(binding.getBinaryMessenger()));
    this.hudChannel = new MethodChannel(binding.getBinaryMessenger(), HUD_CHANNEL);
    this.hudChannel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.hudChannel?.setMethodCallHandler(null);
    this.hudChannel = null;
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.abilityContext = binding.getAbility().context;
  }

  onDetachedFromAbility(): void {
    this.hud?.dismiss();
    this.hud = null;
    this.hudPromise = null;
    this.abilityContext = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    const context = this.abilityContext;
    if (context === null) {
      result.error('no_ability', 'The HUD needs a foreground ability.', null);
      return;
    }
    // [EN] The HUD covers the ability's last window: its UIContext is the HUD's containerView. [CN] HUD 覆盖能力的最后一个窗口：其 UIContext 即 HUD 的 containerView。
    if (this.hudPromise === null) {
      this.hudPromise = window.getLastWindow(context).then((win: window.Window) => {
        const created = new CYLPlaceholderHUD(win.getUIContext());
        this.hud = created;
        return created;
      });
    }
    this.hudPromise.then((hud: CYLPlaceholderHUD) => {
      this.handle(hud, call, result);
    }).catch((error: Error) => {
      // [EN] A failed creation is not cached: the next call tries again. [CN] 创建失败不缓存：下次调用重试。
      this.hudPromise = null;
      result.error('no_window', error.message, null);
    });
  }

  private handle(hud: CYLPlaceholderHUD, call: MethodCall, result: MethodResult): void {
    const args: Map<string, Object | null> | null = call.args instanceof Map ? call.args as Map<string, Object | null> : null;
    const status: string | null = (args?.get('status') as string | undefined) ?? null;
    switch (call.method) {
      case 'show':
        hud.show();
        break;
      case 'showWithStatus':
        hud.showWithStatus(status);
        break;
      case 'showProgress':
        hud.showProgressStatus((args?.get('progress') as number | undefined) ?? -1, status);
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
        hud.dismissWithDelay((args?.get('delay') as number | undefined) ?? 0);
        break;
      default:
        result.notImplemented();
        return;
    }
    result.success(null);
  }

  private showComponents(hud: CYLPlaceholderHUD, args: Map<string, Object | null> | null): void {
    const maps = (args?.get('components') as Array<Map<string, Object>> | undefined) ?? [];
    const components: CYLPlaceholderComponent[] = [];
    const handlers = new Map<string, (placeholder: CYLPlaceholderStackViewModel, action: string) => void>();
    maps.forEach((map: Map<string, Object>) => {
      const dictionary = mapToRecord(map);
      const component = CYLPlaceholderComponent.componentWithDictionary(dictionary, (message: string) => {
        console.error(`flutter_cylplaceholder: ${message}`);
      });
      if (component === null) {
        return;
      }
      components.push(component);
      const action = dictionary['action'];
      if (typeof action === 'string' && action.length > 0) {
        handlers.set(action, (placeholder: CYLPlaceholderStackViewModel, name: string) => {
          this.hudChannel?.invokeMethod('onAction', name);
        });
      }
    });
    hud.showComponentsActions(components, handlers);
  }
}

class CYLPlaceholderViewFactory extends PlatformViewFactory {
  private messenger: BinaryMessenger;

  constructor(messenger: BinaryMessenger) {
    super(StandardMessageCodec.INSTANCE);
    this.messenger = messenger;
  }

  public create(context: common.Context, viewId: number, args: Any): PlatformView {
    return new CYLPlaceholderPlatformView(this.messenger, viewId, args as Map<string, Object | null>);
  }
}

class CYLPlaceholderStackViewFactory extends PlatformViewFactory {
  private messenger: BinaryMessenger;

  constructor(messenger: BinaryMessenger) {
    super(StandardMessageCodec.INSTANCE);
    this.messenger = messenger;
  }

  public create(context: common.Context, viewId: number, args: Any): PlatformView {
    return new CYLPlaceholderStackPlatformView(this.messenger, viewId, args as Map<string, Object | null>);
  }
}

/** [EN] One ArkTS placeholder view in a Flutter widget: creation parameters = the item attributes + animationLoops, animationSpeed, tappable. [CN] Flutter 组件里的一个 ArkTS 占位视图。 */
@Observed
export class CYLPlaceholderPlatformView extends PlatformView implements MethodCallHandler {
  model: CYLPlaceholderViewModel | null;
  private channel: MethodChannel;

  constructor(messenger: BinaryMessenger, viewId: number, params: Map<string, Object | null>) {
    super();
    this.channel = new MethodChannel(messenger, `${VIEW_TYPE}/${viewId}`);
    this.channel.setMethodCallHandler(this);
    this.model = CYLPlaceholderViewModel.initWithItemAttributes(mapToRecord(params), null, (message: string) => {
      console.error(`flutter_cylplaceholder: ${message}`);
    });
    if (this.model !== null && params.get('tappable') === true) {
      this.model.tapHandler = () => {
        this.channel.invokeMethod('onTap', null);
      };
    }
  }

  getView(): WrappedBuilder<[Params]> {
    return new WrappedBuilder(cylPlaceholderBuilder);
  }

  dispose(): void {
    this.channel.setMethodCallHandler(null);
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    if (call.method !== 'update') {
      result.notImplemented();
      return;
    }
    const args = call.args as Map<string, Object | null>;
    const name = args.get('name') as string | undefined;
    if (name === 'restartAnimation') {
      this.model?.cyl_animationReplayHandler?.();
    }
    // [EN] animationLoops and animationSpeed: accepted, not applied yet (TODO, UNVERIFIED). [CN] 已接受但尚未应用（TODO，未验证）。
    result.success(null);
  }
}

/** [EN] One ArkTS placeholder stack in a Flutter widget: creation parameters = "components" and "backgroundAction". [CN] Flutter 组件里的一个 ArkTS 占位栈。 */
@Observed
export class CYLPlaceholderStackPlatformView extends PlatformView implements MethodCallHandler {
  model: CYLPlaceholderStackViewModel | null;
  private channel: MethodChannel;

  constructor(messenger: BinaryMessenger, viewId: number, params: Map<string, Object | null>) {
    super();
    this.channel = new MethodChannel(messenger, `${STACK_VIEW_TYPE}/${viewId}`);
    this.channel.setMethodCallHandler(this);
    const configuration = mapToRecord(params);
    // [EN] Every custom action name, and the background action, comes back to Dart through "onAction". [CN] 每个自定义动作名和背景动作都经 "onAction" 回到 Dart。
    const names: string[] = [];
    const components = configuration['components'];
    if (Array.isArray(components)) {
      (components as Array<Record<string, Object>>).forEach((component: Record<string, Object>) => {
        const action = component['action'];
        if (typeof action === 'string' && action.length > 0) {
          names.push(action);
        }
      });
    }
    const background = configuration['backgroundAction'];
    if (typeof background === 'string' && background.length > 0) {
      names.push(background);
    }
    const handlers = new Map<string, (placeholder: CYLPlaceholderStackViewModel, action: string) => void>();
    names.forEach((name: string) => {
      handlers.set(name, (placeholder: CYLPlaceholderStackViewModel, action: string) => {
        this.channel.invokeMethod('onAction', name);
      });
    });
    this.model = CYLPlaceholderStackViewModel.initWithConfiguration(configuration, handlers, (message: string) => {
      console.error(`flutter_cylplaceholder: ${message}`);
    });
  }

  getView(): WrappedBuilder<[Params]> {
    return new WrappedBuilder(cylPlaceholderStackBuilder);
  }

  dispose(): void {
    this.channel.setMethodCallHandler(null);
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    if (call.method !== 'update') {
      result.notImplemented();
      return;
    }
    // [EN] "restartAnimation" replays every row that has a replay hook (UNVERIFIED). [CN] "restartAnimation" 重播每个有重播入口的行（未验证）。
    const args = call.args as Map<string, Object | null>;
    if (args.get('name') === 'restartAnimation') {
      this.model?.entries.forEach((entry: CYLPlaceholderStackEntry) => entry.view.cyl_animationReplayHandler?.());
    }
    result.success(null);
  }
}

/** [EN] The standard codec delivers maps; the ArkTS parsers read plain records. [CN] 标准编解码给出 Map，ArkTS 的解析器读普通记录。 */
function mapToRecord(map: Map<string, Object | null>): Record<string, Object> {
  const record: Record<string, Object> = {};
  map.forEach((value: Object | null, key: string) => {
    if (value === null) {
      return;
    }
    if (value instanceof Map) {
      record[key] = mapToRecord(value as Map<string, Object | null>);
    } else if (Array.isArray(value)) {
      record[key] = (value as Object[]).map((item: Object) => item instanceof Map ? mapToRecord(item as Map<string, Object | null>) : item);
    } else {
      record[key] = value;
    }
  });
  return record;
}

@Builder
function cylPlaceholderBuilder(params: Params) {
  CYLPlaceholderFlutterHost({ platformView: params.platformView as CYLPlaceholderPlatformView });
}

@Builder
function cylPlaceholderStackBuilder(params: Params) {
  CYLPlaceholderStackFlutterHost({ platformView: params.platformView as CYLPlaceholderStackPlatformView });
}

@Component
struct CYLPlaceholderFlutterHost {
  @ObjectLink platformView: CYLPlaceholderPlatformView;

  build() {
    if (this.platformView.model !== null) {
      CYLPlaceholderView({ model: this.platformView.model })
    }
  }
}

@Component
struct CYLPlaceholderStackFlutterHost {
  @ObjectLink platformView: CYLPlaceholderStackPlatformView;

  build() {
    if (this.platformView.model !== null) {
      CYLPlaceholderStackView({ model: this.platformView.model })
    }
  }
}
