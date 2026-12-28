# What an app built with R8 needs; CYLPlaceholderResourceMonitor finds the animation engine by name.
-keep class com.cyl.animateditem.CYLAnimationEngines {
    public static *** INSTANCE;
    public *** setResourceMissingListener(...);
}
