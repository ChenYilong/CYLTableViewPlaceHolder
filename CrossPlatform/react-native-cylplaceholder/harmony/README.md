# HarmonyOS half of cyl-table-view-place-holder-react-native (UNVERIFIED, static, 2026-12-18)

Never compiled and never run with React Native for OpenHarmony (RNOH). Everything here follows the RNOH documents
(Fabric custom components, TurboModules, codegen) and the package's existing JavaScript API; see
`docs/HarmonyOS-Flutter-RN-Integration.md` for the assessment and the staged plan (step 5). The owner opened the React Native
new-architecture scope for HarmonyOS on 2026-12-18; iOS and Android keep the old architecture.

| File | What |
| --- | --- |
| `src/specs/NativeCYLPlaceholderHUD.ts` | Codegen spec of the HUD TurboModule (`call`, `addListener`, `removeListeners`) |
| `src/specs/CYLPlaceholderStackNativeComponent.ts` | Codegen spec of the stack as a Fabric leaf component (`componentsJson`, `scenario`, `backgroundAction`, `restartToken`, `onAction`) |
| `src/main/ets/CYLPlaceholderRNPackage.ets` | The RNOH package (extends `RNOHPackage`; constructor takes the package context): registers the HUD as a `UITurboModule` |
| `src/main/ets/CYLPlaceholderHUDTurboModule.ets` | Drives the ArkTS `CYLPlaceholderHUD`; a tapped button is the device event `CYLPlaceholderHUDAction` |
| `app/CYLPlaceholderStackRNView.ets` | The leaf component and its builder `CYLPlaceholderStackBuilder`; **copy it into the app's `entry/src/main/ets`** next to `generated/` (codegen writes the glue there, a library HAR cannot import it) |

An app adds `new CYLPlaceholderRNPackage(ctx)` to its RNOH package list and registers `CYLPlaceholderStackBuilder` for the component
name `CYLPlaceholderStack` (`createWrappedCustomRNComponentBuilderByComponentNameMap`). The refresh container is not bridged: RNOH ArkTS
components support leaf nodes only, so the JavaScript `CYLRefresh` is the pull on HarmonyOS.

Known gaps (TODO): the JavaScript stack sends its `components` as an array while the spec takes `componentsJson` text, so a thin
JavaScript wrapper has to stringify them on HarmonyOS; the availability checks of the JavaScript package
(`UIManager.getViewManagerConfig`, `NativeModules`) may need the RNOH equivalents. None of it was run.

Build: `hvigorw -p module=cylplaceholder_rn@default assembleHar` succeeded in the RNOH 0.86.1 example (checked by the CollectionViewClassifyMenu session). Consuming the source module by `file:` made the app fail with "Expected 0 arguments" on `new CYLPlaceholderRNPackage(ctx)` (TODO: ship a built `.har` as op-sqlite does and check the app against it).
