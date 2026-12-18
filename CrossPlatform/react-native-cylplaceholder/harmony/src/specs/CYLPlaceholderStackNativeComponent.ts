// [EN] UNVERIFIED (static, 2026-12-18): the codegen spec of the placeholder stack as a Fabric leaf component (RNOH ArkTS components support
//      leaf nodes only, and the stack has no child views). Props and event match `CYLPlaceholderStackProps` / `onAction` of the package.
// [CN] 未验证（静态编写，2026-12-18）：占位栈作为 Fabric 叶子组件的 codegen 规格（RNOH 的 ArkTS 组件只支持叶子节点，占位栈没有子视图）。
import type { ViewProps } from 'react-native';
import type { DirectEventHandler, Double, Int32 } from 'react-native/Libraries/Types/CodegenTypes';
import codegenNativeComponent from 'react-native/Libraries/Utilities/codegenNativeComponent';

interface ActionEvent {
  action: string;
}

interface NativeProps extends ViewProps {
  /** The component list as JSON (an array of the dictionaries of `CYLPlaceholderComponent`); codegen has no recursive object type. */
  componentsJson?: string;
  scenario?: string;
  backgroundAction?: string;
  restartToken?: Int32;
  onAction?: DirectEventHandler<ActionEvent>;
}

export default codegenNativeComponent<NativeProps>('CYLPlaceholderStack');
