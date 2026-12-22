const STUB = new URL('./react-native-stub.mjs', import.meta.url).href;

/** Resolve hook: `react-native` becomes the stub; everything else resolves as usual. */
export async function resolve(specifier, context, nextResolve) {
  if (specifier === 'react-native') return { url: STUB, shortCircuit: true };
  return nextResolve(specifier, context);
}
