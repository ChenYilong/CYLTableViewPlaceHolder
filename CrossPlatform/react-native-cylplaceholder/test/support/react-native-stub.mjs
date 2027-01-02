import { createElement, forwardRef } from 'react';

/** The platform the next freshly loaded module sees; the test sets it before each import. */
export const state = { os: 'ios' };

export const Platform = {
  get OS() {
    return state.os;
  },
};

/** A native view manager is "installed", so the library takes the native branch. */
export const UIManager = {
  getViewManagerConfig: () => ({}),
  dispatchViewManagerCommand() {},
};

/** The native component becomes a host element named after the view, so the test reads the props it was given. */
export function requireNativeComponent(name) {
  return forwardRef((props, ref) => createElement(name, { ...props, ref }));
}

export const findNodeHandle = () => null;

const host = (name) => (props) => createElement(name, props);
export const View = host('View');
export const Text = host('Text');
export const Pressable = host('Pressable');
/** Forwards its ref, so a test can see the `scrollTo` call. */
export const ScrollView = forwardRef((props, ref) => createElement('ScrollView', { ...props, ref }));
export const ActivityIndicator = host('ActivityIndicator');
export const StyleSheet = {
  create: (styles) => styles,
  flatten: (style) => style,
  absoluteFillObject: { position: 'absolute', top: 0, left: 0, right: 0, bottom: 0 },
  hairlineWidth: 1,
};

/** The calls the arrow animation makes: `timing` records its target and jumps there. */
export const timings = [];
/** Every Animated.Value made, in order: a re-render that makes a new one shows up here. */
export const values = [];
export const Animated = {
  Value: class {
    constructor(value) {
      this.value = value;
      values.push(this);
    }
    interpolate({ inputRange, outputRange }) {
      return { inputRange, outputRange, of: this };
    }
  },
  timing: (value, config) => ({
    start() {
      timings.push(config);
      value.value = config.toValue;
    },
  }),
  Text: host('Text'),
};
