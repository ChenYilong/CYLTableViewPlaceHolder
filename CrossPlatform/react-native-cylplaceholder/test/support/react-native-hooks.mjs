const STUB = new URL('./react-native-stub.mjs', import.meta.url).href;

/** Resolve hook (synchronous, so `registerHooks` and `register` both accept it): `react-native` becomes the stub; everything else resolves as usual. */
export function resolve(specifier, context, nextResolve) {
  if (specifier === 'react-native') return { url: STUB, shortCircuit: true };
  return nextResolve(specifier, context);
}
