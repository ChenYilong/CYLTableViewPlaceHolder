plugins {
    alias(libs.plugins.android.library) apply false
    alias(libs.plugins.android.application) apply false
    alias(libs.plugins.kotlin.android) apply false
}

// CYLDeallocBlockExecutor (JitPack, a dependency of CYLTabBarController's animateditem and cyltabbar modules) at the
// released version 1.4.0 (tag 1.4.0, commit 7c636dde; the owner replaced every commit pin by it, 2026-12-02), not a
// commit. Gradle applies this to the whole graph a project here resolves, including the included build's modules.
subprojects {
    configurations.configureEach {
        resolutionStrategy.eachDependency {
            if (requested.group == "com.github.ChenYilong.CYLDeallocBlockExecutor") useVersion("1.4.0")
        }
    }
}
