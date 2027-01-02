import org.jetbrains.kotlin.gradle.dsl.JvmTarget

// android/merged/library: CYLRefresh for Android, the only refresh kernel. The kernel (CYLRefreshLayout) and the
// headers, footers and drawables are third-party code (Apache-2.0, LICENSE.refresh-third-party.txt), translated to
// Kotlin and folded in under com.cyl.refresh.*
// (docs/Android-Port.md). It also brings the placeholder views.
plugins {
    alias(libs.plugins.android.library)
    alias(libs.plugins.kotlin.android)
    `maven-publish`
    signing
}

android {
    namespace = "com.cyl.refresh.merged"
    compileSdk = 35

    defaultConfig {
        minSdk = 23
        // What an app built with R8 needs; :merged-r8-check fails without it.
        consumerProguardFiles("consumer-rules.pro")
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
        getByName("test") {
            java.srcDirs("src/test/kotlin")
        }
    }
}

dependencies {
    // CYLTableViewPlaceHolder's placeholder views.
    api(project(":placeholder"))
    // androidx.core supplies public supertypes of the refresh API (CYLRefreshLayout implements NestedScrollingParent),
    // so an app that uses only this library compiles against it.
    api(libs.androidx.core.ktx)
    // AndroidX for the refresh kernel and the iOS-named refresh API.
    implementation(libs.androidx.appcompat)
    // MaterialHeader reads Material's progress colors when the app has Material (as CYLRefreshLayout did).
    compileOnly(libs.material)
    // Only for cyl_totalDataCount: an app that uses it has RecyclerView itself.
    compileOnly(libs.androidx.recyclerview)
    testImplementation(libs.androidx.recyclerview)
    // [EN] Test-only: Material brings the CoordinatorLayout, ConstraintLayout and ViewPager that the restored issue
    //      tests (CYLRefreshKotlinIssuesTest) put around the refresh layout. Not part of the published library.
    // [CN] 仅测试使用：Material 带来恢复的 issue 测试（CYLRefreshKotlinIssuesTest）放在刷新布局外的
    //      CoordinatorLayout、ConstraintLayout 和 ViewPager。不属于发布的库。
    testImplementation(libs.material)
    testImplementation(libs.junit)
    testImplementation(libs.robolectric)
    testImplementation(libs.androidx.test.core)
}

// [EN] Kotlin compiler options at the top level: kotlinOptions {} inside android {} is deprecated and fails on Gradle
// 10.
kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

// [EN] Maven publication (docs/Android-Port.md, "Maven publication coordinates"), in this module's own build file so a
//      host that includes only this module (CYLSearchViewController's android/merged) gets the same coordinates.
//      Version 1.101.2 unless -PcylPlaceholderVersion is given. Check with ./gradlew publishToMavenLocal.
// [CN] Maven 发布（docs/Android-Port.md “Maven publication coordinates”），写在本模块自己的构建文件中，使只引入本模块的
//      宿主（CYLSearchViewController 的 android/merged）得到相同的坐标。版本默认 1.101.2，可用 -PcylPlaceholderVersion 指定。
//      用 ./gradlew publishToMavenLocal 检查。
group = "io.github.chenyilong"
version = providers.gradleProperty("cylPlaceholderVersion").orNull ?: "1.101.2"

android {
    publishing {
        singleVariant("release") {
            withSourcesJar()
        }
    }
}

// [EN] Maven Central needs a javadoc jar; like CYLTabBarController's modules it carries the module's document.
// [CN] Maven Central 需要 javadoc jar；与 CYLTabBarController 的模块一样，放本模块的文档。
val javadocJar by tasks.registering(Jar::class) {
    archiveClassifier.set("javadoc")
    from(project.file("../../../docs")) {
        include("Android-Port.md")
    }
}

afterEvaluate {
    publishing {
        publications {
            create<MavenPublication>("release") {
                artifactId = "cyl-table-view-place-holder-refresh"
                from(components["release"])
                artifact(javadocJar)
                pom {
                    name.set("CYLRefresh")
                    description.set("CYLRefresh for Android, the pull-to-refresh kernel of CYLTableViewPlaceHolder " +
                        "with its headers and footers, plus the placeholder views.")
                    url.set("https://github.com/ChenYilong/CYLTableViewPlaceHolder")
                    licenses {
                        license {
                            name.set("MIT License")
                            url.set("https://github.com/ChenYilong/CYLTableViewPlaceHolder/blob/master/LICENSE")
                        }
                    }
                    developers {
                        developer {
                            id.set("ChenYilong")
                            name.set("ChenYilong")
                            url.set("https://github.com/ChenYilong")
                        }
                    }
                    scm {
                        url.set("https://github.com/ChenYilong/CYLTableViewPlaceHolder")
                        connection.set("scm:git:https://github.com/ChenYilong/CYLTableViewPlaceHolder.git")
                        developerConnection.set("scm:git:ssh://git@github.com/ChenYilong/CYLTableViewPlaceHolder.git")
                    }
                }
            }
        }
    }
}

// [EN] Maven Central (scripts/publish-android.sh, as CYLTabBarController's): the bundle is built from the root
//      project's build/staging-deploy; the publication is signed with SIGNING_KEY / SIGNING_PASSWORD (an ASCII-armored
//      key) or gpg (-Psigning.gnupg.keyName), and unsigned without a key (local builds, publishToMavenLocal).
// [CN] Maven Central（scripts/publish-android.sh，同 CYLTabBarController）：上传包由根工程 build/staging-deploy 生成；用
//      SIGNING_KEY / SIGNING_PASSWORD（ASCII 私钥）或 gpg（-Psigning.gnupg.keyName）签名，没有私钥时不签名（本地构建）。
afterEvaluate {
    publishing {
        repositories {
            maven {
                name = "staging"
                url = uri(rootProject.layout.buildDirectory.dir("staging-deploy"))
            }
        }
    }
    signing {
        val key = System.getenv("SIGNING_KEY")
        when {
            !key.isNullOrBlank() -> useInMemoryPgpKeys(key, System.getenv("SIGNING_PASSWORD") ?: "")
            providers.gradleProperty("signing.gnupg.keyName").isPresent -> useGpgCmd()
            else -> return@signing
        }
        sign(publishing.publications)
    }
}
