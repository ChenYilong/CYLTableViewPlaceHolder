import { createElement, forwardRef } from 'react';

/**
 * What the next freshly loaded module sees; the test sets it before each import. `installed` says whether the native view manager exists
 * (false: the library draws its JavaScript fallback); `commands` records the view manager commands that were dispatched.
 */
export const state = { os: 'ios', installed: true, commands: [] };

export const Platform = {
  get OS() {
    return state.os;
  },
};

/** With `state.installed` (the default) a native view manager is "installed" and the library takes the native branch. */
export const UIManager = {
  getViewManagerConfig: () => (state.installed ? {} : undefined),
  dispatchViewManagerCommand(tag, command, args) {
    state.commands.push({ tag, command, args });
  },
};

/** The native component becomes a host element named after the view, so the test reads the props it was given. */
export function requireNativeComponent(name) {
  return forwardRef((props, ref) => createElement(name, { ...props, ref }));
}

/** A native ref has a node handle; the tag is fixed so the test can read it back from `state.commands`. */
export const NODE_TAG = 7;
export const findNodeHandle = (ref) => (ref == null ? null : NODE_TAG);

const host = (name) => (props) => createElement(name, props);
export const View = host('View');
export const Text = host('Text');
export const Pressable = host('Pressable');
export const StyleSheet = { create: (styles) => styles, flatten: (style) => style };
