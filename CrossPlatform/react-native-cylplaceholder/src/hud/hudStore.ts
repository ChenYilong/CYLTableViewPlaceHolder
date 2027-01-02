import type { CYLPlaceholderComponent } from '../placeholder/components.ts';
import type { CYLPlaceholderHUDBackend } from './hudBase.ts';

/** What the JavaScript HUD shows now. */
export type CYLPlaceholderHUDKind = 'spinner' | 'progress' | 'info' | 'success' | 'error' | 'components';

/** The state `CYLPlaceholderHUDHost` draws. */
export interface CYLPlaceholderHUDState {
  visible: boolean;
  kind: CYLPlaceholderHUDKind;
  status?: string;
  /** 0 to 1, for `kind: 'progress'`. */
  progress: number;
  components: CYLPlaceholderComponent[];
}

/** The timers the store uses; tests pass a fake clock. */
export interface CYLPlaceholderHUDTimers {
  set(callback: () => void, milliseconds: number): unknown;
  clear(handle: unknown): void;
}

/** A backend that also keeps the state: the HUD of an app built without the native half (HarmonyOS today). */
export interface CYLPlaceholderHUDStore extends CYLPlaceholderHUDBackend {
  getState(): CYLPlaceholderHUDState;
  /** Calls `listener` after every change; returns the function that stops it. */
  subscribe(listener: () => void): () => void;
  /** Runs the listeners of `onAction` with `action` (the host calls it when a HUD button is tapped). */
  fireAction(action: string): void;
}

/** The shortest time the info, success and error icons stay, in milliseconds; a longer status keeps its icon longer. */
export const CYLPlaceholderHUDIconDuration = 1500;

// An icon stays as long as its status takes to read, as the Android core's `displayDurationForString`: 0.06 s a
// character, at least `CYLPlaceholderHUDIconDuration`, at most 5 s. The core truncates to whole milliseconds.
const iconDuration = (status: string | undefined): number =>
  Math.trunc(Math.min(Math.max((status?.length ?? 0) * 0.06 + 0.5, CYLPlaceholderHUDIconDuration / 1000), 5) * 1000);

const HIDDEN: CYLPlaceholderHUDState = { visible: false, kind: 'spinner', progress: 0, components: [] };

/**
 * The state machine of the JavaScript HUD, with the method names and meanings of `CYLPlaceholderHUDBridge`: `show`,
 * `showComponents` and a spinner count one activity each, a progress counts once until `popActivity`, and the HUD hides when
 * the last one ends; `showProgress` with a negative value is a spinner;
 * the icon kinds hide by themselves after the time their status takes to read (at least `CYLPlaceholderHUDIconDuration`), and a
 * `dismissWithDelay` drops that hide, as the
 * core does; `dismiss` hides at once; `dismissWithDelay` hides after the delay unless something newer was shown: a spinner or
 * a progress shown again while the same kind is visible updates in place and keeps the pending hide, as the Android core
 * does; any other show cancels it. A second `dismissWithDelay` keeps the first deadline (the HUD hides at the first one, as
 * the core does); the later one only ends with the hide.
 */
export function createCYLPlaceholderHUDStore(timers: CYLPlaceholderHUDTimers = { set: setTimeout, clear: (h) => clearTimeout(h as never) }): CYLPlaceholderHUDStore {
  let state: CYLPlaceholderHUDState = HIDDEN;
  let activities = 0;
  let pending: unknown[] = [];
  // The timer of the icon's own hide, so a delayed dismiss can drop it.
  let iconHide: unknown;
  const listeners = new Set<() => void>();
  const actionListeners = new Set<(action: string) => void>();

  const publish = (next: CYLPlaceholderHUDState) => {
    state = next;
    listeners.forEach((listener) => listener());
  };
  const cancelPending = () => {
    pending.forEach((handle) => timers.clear(handle));
    pending = [];
    iconHide = undefined;
  };
  const hide = () => {
    cancelPending();
    activities = 0;
    publish(HIDDEN);
  };
  // A later delayed hide does not cancel an earlier one: the first deadline hides the HUD, as the core keeps its first queued
  // dismiss. The icon's own hide is the exception: `dropIconHide` removes it.
  const hideAfter = (milliseconds: number) => {
    pending.push(timers.set(() => hide(), milliseconds));
  };
  // An icon hides by itself after `iconDuration(status)`, as the core's auto-hide does.
  const hideIconAfter = (text: string | undefined) => {
    iconHide = timers.set(() => hide(), iconDuration(text));
    pending.push(iconHide);
  };
  // As the core's `removeCallbacks(dismissRunnable)`: a delayed dismiss drops the icon's own hide; the dismiss itself stays.
  const dropIconHide = () => {
    if (iconHide === undefined) return;
    timers.clear(iconHide);
    pending = pending.filter((handle) => handle !== iconHide);
    iconHide = undefined;
  };
  const show = (next: Partial<CYLPlaceholderHUDState> & { kind: CYLPlaceholderHUDKind }) => {
    // As the core (`updatesInPlace`): a spinner or a progress shown while the same kind is visible updates in place and keeps
    // the pending hide; any other show cancels it.
    const inPlace = state.visible && state.kind === next.kind && (next.kind === 'spinner' || next.kind === 'progress');
    if (!inPlace) cancelPending();
    publish({ visible: true, progress: 0, components: [], status: undefined, ...next });
  };
  const status = (args?: Record<string, unknown>) => (typeof args?.status === 'string' ? args.status : undefined);

  return {
    call(method, args) {
      switch (method) {
        case 'show':
        case 'showWithStatus':
          activities += 1;
          show({ kind: 'spinner', status: status(args) });
          break;
        case 'showProgress': {
          const progress = typeof args?.progress === 'number' ? args.progress : -1;
          if (progress < 0) {
            activities += 1;
            show({ kind: 'spinner', status: status(args) });
          } else {
            // As the core: a progress counts once until popActivity, so a second progress adds no activity.
            if (activities === 0) activities = 1;
            show({ kind: 'progress', progress: Math.min(1, progress), status: status(args) });
          }
          break;
        }
        case 'setStatus':
          if (state.visible) publish({ ...state, status: status(args) });
          break;
        case 'showInfoWithStatus':
        case 'showSuccessWithStatus':
        case 'showErrorWithStatus': {
          activities = 0;
          const text = status(args);
          show({ kind: method === 'showInfoWithStatus' ? 'info' : method === 'showSuccessWithStatus' ? 'success' : 'error', status: text });
          hideIconAfter(text);
          break;
        }
        case 'showComponents':
          // As the core: one activity, like show, and the count is not reset.
          activities += 1;
          show({ kind: 'components', components: (args?.components as CYLPlaceholderComponent[] | undefined) ?? [] });
          break;
        case 'popActivity':
          activities = Math.max(0, activities - 1);
          if (activities === 0 && state.visible) hide();
          break;
        case 'dismiss':
          hide();
          break;
        case 'dismissWithDelay': {
          const delay = typeof args?.delay === 'number' ? args.delay : 0;
          if (delay <= 0) hide();
          else {
            dropIconHide();
            hideAfter(delay * 1000);
          }
          break;
        }
        default:
          break;
      }
    },
    onAction(listener) {
      actionListeners.add(listener);
      return () => void actionListeners.delete(listener);
    },
    getState: () => state,
    subscribe(listener) {
      listeners.add(listener);
      return () => void listeners.delete(listener);
    },
    fireAction(action) {
      actionListeners.forEach((listener) => listener(action));
    },
  };
}

/** The store of the JavaScript HUD that `CYLPlaceholderHUD` uses without the native half, and `CYLPlaceholderHUDHost` draws. */
export const cylPlaceholderJSHUDStore: CYLPlaceholderHUDStore = createCYLPlaceholderHUDStore();
