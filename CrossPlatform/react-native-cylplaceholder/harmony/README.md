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

Known gaps (TODO): the availability checks of the JavaScript package (`UIManager.getViewManagerConfig`, `NativeModules`) may need the RNOH equivalents. None of it was run. The JSON wrapper is done and tested: on `Platform.OS === 'harmony'` the JavaScript stack sends `componentsJson` (`src/placeholder/harmonyProps.ts`, test `test/placeholder_harmony_props.test.ts`).

## Build recipe (compile only, checked 2026-12-18 on RNOH 0.86.1 by the CollectionViewClassifyMenu session; BUILD SUCCESSFUL, `entry-default-unsigned.hap`, not run)

1. `ohpm install --all`, then `hvigorw -p module=cylplaceholder_rn@default assembleHar` (the module registered in the app's `build-profile.json5` for this step only) builds `cylplaceholder_rn.har`.
2. The app depends on the built har in `entry/oh-package.json5` (`"cyl-table-view-place-holder-react-native-harmony": "file:.../cylplaceholder_rn.har"`) and the module is removed from the app's `build-profile.json5`. Consuming the module source by `file:` fails (`new CYLPlaceholderRNPackage(ctx)`: "Expected 0 arguments").
3. The har's own dependency on `cyl-table-view-place-holder` cannot resolve inside `oh_modules`: the app's root `oh-package.json5` needs an `overrides` entry `"cyl-table-view-place-holder": "file:<path to harmonyos-cylplaceholder/cylplaceholder>"`.
4. `PackageProvider.ets` adds `new CYLPlaceholderRNPackage(ctx)`; `app/CYLPlaceholderStackRNView.ets` is copied next to `generated/` and registered in `Index.ets` (`arkTsComponentNames` and the builder); `codegen-harmony` runs from `harmony.codegenConfig`.

Still open: the emulator run (the stack drawing, a tap reaching JS, the HUD). The JavaScript side sends `componentsJson` on `Platform.OS === 'harmony'` (`src/placeholder/harmonyProps.ts`, tested); the availability checks of the JavaScript package (`UIManager.getViewManagerConfig`, `NativeModules`) may need the RNOH equivalents.
