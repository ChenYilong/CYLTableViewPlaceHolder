import type { ReactElement } from 'react';
import { Pressable, StyleSheet, Text, View, type StyleProp, type ViewStyle } from 'react-native';
import type { CYLPlaceholderComponent } from './components.ts';
import { cylPlaceholderFallbackItems, type CYLPlaceholderFallbackItem } from './fallbackStack.ts';

/** The props of `CYLPlaceholderStackFallback`. */
export interface CYLPlaceholderStackFallbackProps {
  /** The components, top to bottom. */
  components?: CYLPlaceholderComponent[];
  /** The action name of a tap on the background. */
  backgroundAction?: string;
  /** Called with the `action` name of a tapped row. */
  onAction?: (action: string) => void;
  style?: StyleProp<ViewStyle>;
}

/**
 * The placeholder stack drawn with plain React Native views, for an app built without the native half (HarmonyOS today, or a
 * build that left the native module out). Icons are the glyphs of `CYLPlaceholderStyleGlyphs`; animations do not play here. The rows
 * follow `cylPlaceholderFallbackItems`.
 */
export function CYLPlaceholderStackFallback({ components, backgroundAction, onAction, style }: CYLPlaceholderStackFallbackProps): ReactElement {
  const rows = cylPlaceholderFallbackItems(components);
  const body = (
    <View style={[styles.stack, style]}>
      {rows.map((row, index) => (
        <Row key={index} row={row} onAction={onAction} />
      ))}
    </View>
  );
  if (backgroundAction === undefined || onAction === undefined) return body;
  return (
    <Pressable style={styles.fill} accessibilityRole="button" onPress={() => onAction(backgroundAction)}>
      {body}
    </Pressable>
  );
}

function Row({ row, onAction }: { row: CYLPlaceholderFallbackItem; onAction?: (action: string) => void }): ReactElement {
  let content: ReactElement;
  if (row.kind === 'icon') {
    content = (
      <View style={styles.center}>
        <Text style={styles.glyph}>{row.glyph}</Text>
        {row.text !== undefined ? <Text style={styles.title}>{row.text}</Text> : null}
      </View>
    );
  } else if (row.kind === 'hint') {
    content = <Text style={styles.hint}>{row.text}</Text>;
  } else if (row.kind === 'separator') {
    content = (
      <View style={styles.separator}>
        <View style={styles.line} />
        {row.text !== undefined ? <Text style={styles.separatorText}>{row.text}</Text> : null}
        <View style={styles.line} />
      </View>
    );
  } else {
    content = (
      <View style={[styles.button, row.buttonStyle === 'filled' ? styles.buttonFilled : styles.buttonOutlined, row.buttonStyle === 'capsule' ? styles.capsule : null]}>
        <Text style={row.buttonStyle === 'filled' ? styles.buttonFilledText : styles.buttonOutlinedText}>{row.text}</Text>
      </View>
    );
  }
  const wrapped = <View style={{ marginTop: row.spacingBefore, alignItems: 'center' }}>{content}</View>;
  if (!row.interactive || row.action === undefined || onAction === undefined) return wrapped;
  const action = row.action;
  return (
    <Pressable accessibilityRole="button" accessibilityLabel={row.text} testID={row.accessibilityIdentifier} onPress={() => onAction(action)}>
      {wrapped}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  stack: { flex: 1, alignItems: 'center', justifyContent: 'center', padding: 24 },
  center: { alignItems: 'center' },
  glyph: { fontSize: 72 },
  title: { marginTop: 12, fontSize: 17, fontWeight: '600', textAlign: 'center', color: '#333333' },
  hint: { fontSize: 14, textAlign: 'center', color: '#6B6B70' },
  separator: { flexDirection: 'row', alignItems: 'center', alignSelf: 'stretch' },
  line: { flex: 1, height: StyleSheet.hairlineWidth, backgroundColor: '#C6C6C8' },
  separatorText: { marginHorizontal: 8, fontSize: 12, color: '#6B6B70' },
  button: { minWidth: 120, paddingVertical: 10, paddingHorizontal: 24, borderRadius: 8, alignItems: 'center' },
  capsule: { borderRadius: 22 },
  buttonFilled: { backgroundColor: '#007AFF' },
  buttonOutlined: { borderWidth: 1, borderColor: '#007AFF' },
  buttonFilledText: { fontSize: 16, color: '#FFFFFF' },
  buttonOutlinedText: { fontSize: 16, color: '#007AFF' },
});
