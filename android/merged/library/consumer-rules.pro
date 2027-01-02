# Material is compileOnly: DesignUtil (layout/util/Utils.kt) touches AppBarLayout only after Class.forName finds it,
# so an app without Material must still shrink with R8.
-dontwarn com.google.android.material.appbar.AppBarLayout
-dontwarn com.google.android.material.appbar.AppBarLayout$OnOffsetChangedListener
# An app that adds Lottie (optional; the animation engine finds it by reflection) gets okio 1.x,
# which references this annotation without shipping it.
-dontwarn javax.annotation.Nullable
# CYLRefreshDrawnFooter(context, styleClass) looks up the header's Context constructor by name, which an app that names
# only the header class never calls, so R8 would remove it.
-keepclassmembers class * extends com.cyl.refresh.CYLRefreshDrawnHeader {
    public <init>(android.content.Context);
}
