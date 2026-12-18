import { NativeEventEmitter, NativeModules } from 'react-native';
import { CYLPlaceholderHUDBase, type CYLPlaceholderHUDBackend } from './hudBase.ts';
import { cylPlaceholderJSHUDStore } from './hudStore.ts';

/** Whether the app was built with the native HUD module (the Android half and the iOS half of this package: `CYLPlaceholderHUDModule` on both). */
export function isCYLPlaceholderHUDAvailable(): boolean {
  return NativeModules.CYLPlaceholderHUD != null;
}

const nativeBackend: CYLPlaceholderHUDBackend = {
  call(method, args) {
    NativeModules.CYLPlaceholderHUD?.call(method, args ?? null);
  },
  onAction(listener) {
    if (!isCYLPlaceholderHUDAvailable()) return () => {};
    const subscription = new NativeEventEmitter(NativeModules.CYLPlaceholderHUD).addListener('CYLPlaceholderHUDAction', listener);
    return () => subscription.remove();
  },
};

/**
 * The HUD of this repository's Android core (`CYLPlaceholderHUD`), drawn over the current activity's content view, with the
 * Flutter package's method names. Without the native half (`isCYLPlaceholderHUDAvailable()` tells) the calls drive the JavaScript HUD (`hudStore.ts`), which
 * `CYLPlaceholderHUDHost` draws; without a host nothing is drawn.
 */
export class CYLPlaceholderHUD extends CYLPlaceholderHUDBase {
  constructor() {
    // Without the native half the calls go to the JavaScript HUD, which `CYLPlaceholderHUDHost` draws.
    super(isCYLPlaceholderHUDAvailable() ? nativeBackend : cylPlaceholderJSHUDStore);
  }
}
