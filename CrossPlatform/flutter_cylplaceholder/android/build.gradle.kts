group = "com.cyl.placeholder.flutter_cylplaceholder"
version = "0.0.1"

buildscript {
    val kotlinVersion = "2.4.0"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.1.1")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

// [EN] rootProject.allprojects, not allprojects: the app project resolves the runtime classpath, and a plugin's own
// allprojects reaches only the plugin.
// [CN] 用 rootProject.allprojects 而不是 allprojects：运行时依赖由 app 工程解析，插件自己的 allprojects 只覆盖插件本身。
rootProject.allprojects {
    repositories {
        google()
        mavenCentral()
        // [EN] CYLDeallocBlockExecutor (a dependency of CYLTabBarController's animated item) is only on JitPack.
        // [CN] CYLDeallocBlockExecutor（CYLTabBarController 动画条目的依赖）只在 JitPack 上。
        maven("https://jitpack.io") {
            content { includeGroupByRegex("com\\.github\\.ChenYilong(\\..+)?") }
        }
    }
}

plugins {
    id("com.android.library")
}

android {
    namespace = "com.cyl.placeholder.flutter_cylplaceholder"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
    }

    defaultConfig {
        minSdk = 24
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // [EN] The native placeholder views, stack and HUD this plugin hosts (android/placeholder of this repository,
    //      published as io.github.chenyilong:cyl-table-view-place-holder). Inside this repository an example builds it
    //      from source: the example's android/settings.gradle.kts includes the repository's android build, which
    // substitutes this coordinate.
    // [CN] 本插件承载的原生占位图、堆叠与 HUD（本仓库的 android/placeholder，发布为 io.github.chenyilong:cyl-table-view-place-holder）。
    //      在本仓库内，示例从源码构建它：示例的 android/settings.gradle.kts 引入本仓库的 android 构建，由它替换这个坐标。
    implementation("io.github.chenyilong:cyl-table-view-place-holder:${findProperty("cylPlaceholderVersion") ?: "1.101.2"}")
    // [EN] The refresh kernel with its driven mode (CYLRefreshDrivenLayout) and the native headers (android/merged,
    // which brings the placeholder too).
    // [CN] 带驱动模式（CYLRefreshDrivenLayout）与原生刷新头的刷新内核（android/merged，同时带有占位图）。
    implementation("io.github.chenyilong:cyl-table-view-place-holder-refresh:${findProperty("cylPlaceholderVersion") ?: "1.101.2"}")
}
