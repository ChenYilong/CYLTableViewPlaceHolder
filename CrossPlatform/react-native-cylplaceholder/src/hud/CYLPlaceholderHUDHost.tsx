import { useLayoutEffect, useRef, useSyncExternalStore, type ReactElement, type ReactNode } from 'react';
import { ActivityIndicator, ScrollView, StyleSheet, Text, View, type StyleProp, type ViewStyle } from 'react-native';
import { CYLPlaceholderStackFallback } from '../placeholder/CYLPlaceholderStackFallback.tsx';
import { cylPlaceholderJSHUDStore, type CYLPlaceholderHUDStore } from './hudStore.ts';

/** The props of `CYLPlaceholderHUDHost`. */
export interface CYLPlaceholderHUDHostProps {
  /** The content the HUD covers. */
  children?: ReactNode;
  /** The store to draw; the shared JavaScript HUD store by default (the one `CYLPlaceholderHUD` writes without the native half). */
  store?: CYLPlaceholderHUDStore;
  style?: StyleProp<ViewStyle>;
}

const ICONS = { info: 'ℹ️', success: '✅', error: '❌' } as const;

/**
 * Draws the JavaScript HUD over `children`, for an app built without the native half (HarmonyOS today). With the native half the
 * HUD is drawn natively and this view only shows `children`. Put it once near the root of the screen that shows a HUD.
 */
export function CYLPlaceholderHUDHost({ children, store = cylPlaceholderJSHUDStore, style }: CYLPlaceholderHUDHostProps): ReactElement {
  const state = useSyncExternalStore(store.subscribe, store.getState, store.getState);
  const panelScroll = useRef<ScrollView>(null);
  // The ScrollView stays mounted while the list changes, so its offset would carry over: a new list starts at its top.
  useLayoutEffect(() => {
    panelScroll.current?.scrollTo({ y: 0, animated: false });
  }, [state.components]);
  return (
    <View style={[styles.fill, style]}>
      {children}
      {state.visible ? (
        <View style={styles.overlay} pointerEvents="box-none" accessibilityLiveRegion="polite">
          {state.kind === 'components' ? (
            <View style={styles.panel}>
              {/* A list taller than the panel's maxHeight scrolls inside this ScrollView; a short one keeps the height of its rows. */}
              <ScrollView ref={panelScroll} keyboardShouldPersistTaps="handled">
                <CYLPlaceholderStackFallback components={state.components} onAction={store.fireAction} />
              </ScrollView>
            </View>
          ) : (
            <View style={styles.box} accessible accessibilityLabel={state.status}>
              {state.kind === 'spinner' ? <ActivityIndicator size="large" color="#FFFFFF" /> : null}
              {state.kind === 'progress' ? (
                <View style={styles.track}>
                  <View style={[styles.bar, { width: `${Math.round(state.progress * 100)}%` }]} />
                </View>
              ) : null}
              {state.kind === 'info' || state.kind === 'success' || state.kind === 'error' ? <Text style={styles.icon}>{ICONS[state.kind]}</Text> : null}
              {state.status !== undefined ? <Text style={styles.status}>{state.status}</Text> : null}
            </View>
          )}
        </View>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  overlay: { ...StyleSheet.absoluteFillObject, alignItems: 'center', justifyContent: 'center' },
  box: { minWidth: 96, maxWidth: 260, padding: 20, borderRadius: 14, alignItems: 'center', backgroundColor: 'rgba(0,0,0,0.78)' },
  panel: { width: '86%', maxHeight: '80%', borderRadius: 14, backgroundColor: '#FFFFFF' },
  track: { width: 160, height: 4, borderRadius: 2, backgroundColor: 'rgba(255,255,255,0.3)', overflow: 'hidden' },
  bar: { height: 4, backgroundColor: '#FFFFFF' },
  icon: { fontSize: 36 },
  status: { marginTop: 10, fontSize: 14, textAlign: 'center', color: '#FFFFFF' },
});
