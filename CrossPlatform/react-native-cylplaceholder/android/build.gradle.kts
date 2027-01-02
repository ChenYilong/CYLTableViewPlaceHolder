buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.android.tools.build:gradle:9.1.1")
    }
}

apply(plugin = "com.android.library")

// [EN] All main sources are Kotlin and Java (one Java file: CYLRefreshOverflowHiddenLayout.java). In a user's app
//      the React Native template (0.87 and later) sets
//      android.builtInKotlin=false; older versions use AGP 8, which has no built-in Kotlin. Either way the library has
//      no `kotlin` extension and the Kotlin plugin of the app's own build
//      (React Native puts kotlin-gradle-plugin on its
//      classpath) is applied here; React Native's Gradle plugin then sets jvmToolchain(17) for every project with this
//      plugin. Without it autolinking finds no CYLPlaceholderPackage and the app does not build. In this folder's own
//      build (settings.gradle.kts) AGP's built-in Kotlin provides the extension, so the block is skipped. A failed
//      apply is not caught, so Gradle shows its real reason. An app can opt out of the Java version alignment with the
//      property react.internal.disableJavaVersionAlignment.
// [CN] 主源码是 Kotlin 和 Java（一个 Java 文件：CYLRefreshOverflowHiddenLayout.java）。在用户应用里，
//      React Native 模板（0.87 及以后）设置 android.builtInKotlin=false；更早的版本使用 AGP 8，
//      没有内置 Kotlin。无论哪种，库都没有 `kotlin` 扩展，所以应用宿主构建的
//      Kotlin 插件（React Native 的 classpath 里有 kotlin-gradle-plugin）；React Native 的 Gradle 插件随后为每个有该插件的项目设置
//      jvmToolchain(17)。没有它，自动链接找不到 CYLPlaceholderPackage，应用无法构建。本目录自己的构建（settings.gradle.kts）里
//      AGP 内置 Kotlin 提供该扩展，所以跳过。apply 失败不被捕获，Gradle 会显示真正的原因。应用可以用属性 react.internal.disableJavaVersionAlignment 关闭 Java
//      版本对齐。
if (extensions.findByName("kotlin") == null) {
    apply(plugin = "org.jetbrains.kotlin.android")
}

repositories {
    mavenLocal()
    google()
    mavenCentral()
    // [EN] CYLDeallocBlockExecutor (a dependency of CYLTabBarController's animated item) is only on JitPack.
    // [CN] 只在 JitPack 上。
    maven("https://jitpack.io") {
        content { includeGroupByRegex("com\\.github\\.ChenYilong(\\..+)?") }
    }
}

configure<com.android.build.api.dsl.LibraryExtension> {
    namespace = "com.cyl.placeholder.reactnative"
    compileSdk = 36
    defaultConfig { minSdk = 24 }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    testOptions { unitTests.isIncludeAndroidResources = true }
}


dependencies {
    // [EN] The refresh kernel and its headers (android/merged of this repository, published as
    //      io.github.chenyilong:cyl-table-view-place-holder-refresh; scripts/publish-android-native-to-maven-local.sh).
    // [CN] 刷新内核与各种头部（本仓库的 android/merged，发布为 io.github.chenyilong:cyl-table-view-place-holder-refresh）。
    add(
        "api",
        "io.github.chenyilong:cyl-table-view-place-holder-refresh:${findProperty("cylPlaceholderVersion") ?: "1.101.2"}"
    )
    // The host app provides React Native.
    add("compileOnly", "com.facebook.react:react-android:${findProperty("reactNativeVersion") ?: "0.76.9"}")
    add("testImplementation", "com.facebook.react:react-android:${findProperty("reactNativeVersion") ?: "0.76.9"}")
    add("testImplementation", "androidx.core:core:1.13.1")
    add("testImplementation", "androidx.appcompat:appcompat:1.6.1")
    add("testImplementation", "androidx.recyclerview:recyclerview:1.3.2")
    add("testImplementation", "junit:junit:4.13.2")
    add("testImplementation", "org.robolectric:robolectric:4.14.1")
    add("testImplementation", "androidx.test:core:1.6.1")
}
