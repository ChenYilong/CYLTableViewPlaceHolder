# Material is compileOnly: DesignUtil (layout/util/Utils.kt) touches AppBarLayout only after Class.forName finds it,
# so an app without Material must still shrink with R8.
-dontwarn com.google.android.material.appbar.AppBarLayout
-dontwarn com.google.android.material.appbar.AppBarLayout$OnOffsetChangedListener
# An app that adds Lottie (optional; CYLRefresh and the animation engine find it by reflection) gets okio 1.x,
# which references this annotation without shipping it.
-dontwarn javax.annotation.Nullable
