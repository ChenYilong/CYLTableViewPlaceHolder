import { register } from 'node:module';

// Maps the `react-native` import of the library sources to a small stub (the real package needs Metro and a device).
register('./react-native-hooks.mjs', import.meta.url);
