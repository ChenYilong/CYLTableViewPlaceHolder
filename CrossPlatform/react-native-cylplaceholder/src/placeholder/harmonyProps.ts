import type { CYLPlaceholderComponent } from './components.ts';

/**
 * The component props of the native stack. React Native for OpenHarmony (UNVERIFIED, `harmony/`) builds the view from a codegen
 * spec that takes no object array, so there the components go as JSON text (`componentsJson`); everywhere else as `components`.
 */
export function cylPlaceholderNativeComponentProps(
  components: CYLPlaceholderComponent[] | undefined,
  harmony: boolean,
): { components?: CYLPlaceholderComponent[]; componentsJson?: string } {
  if (components === undefined) return {};
  return harmony ? { componentsJson: JSON.stringify(components) } : { components };
}

/** Whether `Platform.OS` names React Native for OpenHarmony (UNVERIFIED, `harmony/`): its OS string is `harmony`. */
export function cylIsHarmonyOS(os: string): boolean {
  return os === 'harmony';
}
