// [EN] UNVERIFIED (static, 2026-12-18): the ArkTS leaf component `CYLPlaceholderStack` of React Native for OpenHarmony. Its props are those of
//      `CYLPlaceholderStackNativeComponent.ts`: the components arrive as JSON text, a tapped action goes back through `onAction`.
// [CN] 未验证（静态编写，2026-12-18）：React Native for OpenHarmony 的 ArkTS 叶子组件 `CYLPlaceholderStack`。属性见
//      `CYLPlaceholderStackNativeComponent.ts`：组件列表以 JSON 文本传入，点击的动作经 `onAction` 送回。
import { RNComponentContext, RNViewBase } from '@rnoh/react-native-openharmony';
import type { Descriptor, ComponentBuilderContext, Tag } from '@rnoh/react-native-openharmony';
import { EventEmitter as CYLPlaceholderStackEventEmitter } from '@rnoh/react-native-openharmony/generated/ts/components/CYLPlaceholderStack';
import { CYLPlaceholderStackEntry, CYLPlaceholderStackView, CYLPlaceholderStackViewModel } from 'cyl-table-view-place-holder';

export interface CYLPlaceholderStackProps {
  componentsJson?: string;
  scenario?: string;
  backgroundAction?: string;
  restartToken?: number;
}

export interface CYLPlaceholderStackEvents {
  onAction: (action: string) => void;
}

/** Builds the model of the stack from its props; every action name goes back to JavaScript through `onAction`. */
export function cylPlaceholderStackModel(props: CYLPlaceholderStackProps, send: (action: string) => void): CYLPlaceholderStackViewModel | null {
  const configuration: Record<string, Object> = {};
  const names: string[] = [];
  if (props.componentsJson !== undefined && props.componentsJson.length > 0) {
    let components: Array<Record<string, Object>>;
    try {
      components = JSON.parse(props.componentsJson) as Array<Record<string, Object>>;
    } catch (error) {
      // [EN] A malformed list draws nothing instead of throwing into the RN render loop. [CN] 格式错误的列表不绘制，也不向 RN 渲染循环抛异常。
      console.error('cyl-placeholder-rn: componentsJson is not valid JSON');
      return null;
    }
    configuration['components'] = components;
    components.forEach((component: Record<string, Object>) => {
      const action = component['action'];
      if (typeof action === 'string' && action.length > 0) {
        names.push(action);
      }
    });
  }
  if (props.scenario !== undefined && props.scenario.length > 0) {
    configuration['scenario'] = props.scenario;
  }
  if (props.backgroundAction !== undefined && props.backgroundAction.length > 0) {
    configuration['backgroundAction'] = props.backgroundAction;
    names.push(props.backgroundAction);
  }
  const handlers = new Map<string, (placeholder: CYLPlaceholderStackViewModel, action: string) => void>();
  names.forEach((name: string) => {
    handlers.set(name, (placeholder: CYLPlaceholderStackViewModel, action: string) => send(name));
  });
  return CYLPlaceholderStackViewModel.initWithConfiguration(configuration, handlers, (message: string) => {
    console.error(`cyl-placeholder-rn: ${message}`);
  });
}

@Component
export struct CYLPlaceholderStackComponent {
  ctx!: RNComponentContext;
  tag: number = 0;
  @State model: CYLPlaceholderStackViewModel | null = null;
  @State descriptor: Descriptor<'CYLPlaceholderStack'> = {} as Descriptor<'CYLPlaceholderStack'>;
  private unregister?: () => void;
  private lastRestartToken: number | undefined = undefined;
  // [EN] The props that decide the rows. Any other descriptor change (layout, style) must keep the model and its running animations.
  // [CN] 决定各行内容的属性。其他描述符变化（布局、样式）必须保留模型及其正在播放的动画。
  private lastContentKey: string | undefined = undefined;

  aboutToAppear(): void {
    this.descriptor = this.ctx.descriptorRegistry.getDescriptor<Descriptor<'CYLPlaceholderStack'>>(this.tag);
    this.rebuild();
    this.unregister = this.ctx.descriptorRegistry.subscribeToDescriptorChanges(this.tag, (descriptor: Descriptor<'CYLPlaceholderStack'>) => {
      this.descriptor = descriptor;
      this.rebuild();
    });
  }

  aboutToDisappear(): void {
    this.unregister?.();
  }

  private rebuild(): void {
    const props = this.descriptor.rawProps as CYLPlaceholderStackProps;
    const contentKey = `${props.componentsJson ?? ''}|${props.scenario ?? ''}|${props.backgroundAction ?? ''}`;
    // [EN] Same content: keep the model; a changed restartToken replays the rows' animations. [CN] 内容未变：保留模型；restartToken 变化时重播动画。
    if (this.model !== null && contentKey === this.lastContentKey) {
      if (this.lastRestartToken !== undefined && props.restartToken !== this.lastRestartToken) {
        this.model.entries.forEach((entry: CYLPlaceholderStackEntry) => entry.view.cyl_animationReplayHandler?.());
      }
      this.lastRestartToken = props.restartToken;
      return;
    }
    this.lastContentKey = contentKey;
    this.lastRestartToken = props.restartToken;
    this.model = cylPlaceholderStackModel(props, (action: string) => {
      // [EN] The codegen names the event of the spec's `onAction` "action" (topAction); the generated EventEmitter sends it (UNVERIFIED). [CN] codegen 把规格里的 `onAction` 命名为 "action"（topAction），用生成的 EventEmitter 发送（未验证）。
      new CYLPlaceholderStackEventEmitter(this.ctx.rnInstance, this.tag).emit('action', { action });
    });
  }

  build() {
    RNViewBase({ ctx: this.ctx, tag: this.tag }) {
      if (this.model !== null) {
        CYLPlaceholderStackView({ model: this.model })
      }
    }
  }
}

@Builder
export function CYLPlaceholderStackBuilder(ctx: ComponentBuilderContext) {
  CYLPlaceholderStackComponent({ ctx: ctx.rnComponentContext, tag: ctx.tag })
}
