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

// [EN] All main sources are Kotlin. In a user's app the React Native template sets android.builtInKotlin=false, so the library has no
//      `kotlin` extension and the Kotlin plugin of the app's own build (React Native puts kotlin-gradle-plugin on its classpath) is
//      applied here; React Native's Gradle plugin then sets jvmToolchain(17) for every project with this plugin. Without it autolinking
//      finds no CYLPlaceholderPackage and the app does not build. In this folder's own build (settings.gradle.kts) AGP's built-in Kotlin
//      provides the extension, so the block is skipped. A failed apply is not caught, so Gradle shows its real reason.
// [CN] 主源码全是 Kotlin。在用户应用里，React Native 模板设置 android.builtInKotlin=false，库没有 `kotlin` 扩展，所以应用宿主构建的
//      Kotlin 插件（React Native 的 classpath 里有 kotlin-gradle-plugin）；React Native 的 Gradle 插件随后为每个有该插件的项目设置
//      jvmToolchain(17)。没有它，自动链接找不到 CYLPlaceholderPackage，应用无法构建。本目录自己的构建（settings.gradle.kts）里
//      AGP 内置 Kotlin 提供该扩展，所以跳过。apply 失败不被捕获，Gradle 会显示真正的原因。
if (extensions.findByName("kotlin") == null) {
    apply(plugin = "org.jetbrains.kotlin.android")
}

repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.android.tools.build:gradle:9.1.1")
    }
}

apply(plugin = "com.android.library")

// [EN] All main sources are Kotlin. In a user's app the React Native template sets android.builtInKotlin=false, so the Kotlin plugin of
//      the app's own build (React Native puts kotlin-gradle-plugin on its classpath) is applied here when the library has no
//      `kotlin` extension (AGP's built-in Kotlin, used by this folder's own settings.gradle.kts, where the plugin is not on the classpath and the apply is skipped). Without it autolinking finds no
//      CYLPlaceholderPackage and the app does not build. JVM target 17, as compileOptions below; the plugin's types are not on this
//      script's classpath, so the target is set by name.
// [CN] 主源码全是 Kotlin。在用户应用里，React Native 模板设置 android.builtInKotlin=false，所以库没有 `kotlin` 扩展时应用宿主构建的
//      Kotlin 插件（React Native 的 classpath 里有 kotlin-gradle-plugin）；本目录自己的 settings.gradle.kts 用 AGP 内置 Kotlin。没有它，
//      自动链接找不到 CYLPlaceholderPackage，应用无法构建。JVM 目标 17，与下面的 compileOptions 一致；该插件的类型不在本脚本的 classpath 上，所以按名称设置。
if (extensions.findByName("kotlin") == null && runCatching { apply(plugin = "org.jetbrains.kotlin.android") }.isSuccess) {
    tasks.configureEach {
        if (javaClass.name.startsWith("org.jetbrains.kotlin.gradle.tasks.KotlinCompile")) {
            val options = javaClass.getMethod("getCompilerOptions").invoke(this)
            @Suppress("UNCHECKED_CAST")
            val jvmTarget = options.javaClass.getMethod("getJvmTarget").invoke(options) as org.gradle.api.provider.Property<Any>
            val target = Class.forName("org.jetbrains.kotlin.gradle.dsl.JvmTarget", true, options.javaClass.classLoader)
                .getMethod("fromTarget", String::class.java).invoke(null, "17")
            jvmTarget.set(target)
        }
    }
}

repositories {
    mavenLocal()
    google()
    mavenCentral()
    // [EN] CYLDeallocBlockExecutor (a dependency of CYLTabBarController's animated item) is only on JitPack. [CN] 只在 JitPack 上。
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
    add("api", "io.github.chenyilong:cyl-table-view-place-holder-refresh:${findProperty("cylPlaceholderVersion") ?: "1.101.2"}")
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
