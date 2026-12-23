import * as nodeModule from 'node:module';
import { resolve } from './react-native-hooks.mjs';

// Maps the `react-native` import of the library sources to a small stub (the real package needs Metro and a device).
// `registerHooks` (Node 22.15 and newer) runs in-thread; older Node falls back to the deprecated-on-new-Node `register`.
if (nodeModule.registerHooks) {
  nodeModule.registerHooks({ resolve });
} else {
  nodeModule.register('./react-native-hooks.mjs', import.meta.url);
}
