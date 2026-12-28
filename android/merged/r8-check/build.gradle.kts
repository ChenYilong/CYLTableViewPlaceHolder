// An app with R8 on that depends on :merged alone, so none of its compileOnly libraries is on the class path. It is
// never run or published: assembleRelease is the check that the library's consumer rules are complete.
plugins {
    alias(libs.plugins.android.application)
}

android {
    namespace = "com.cyl.refresh.r8check"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.cyl.refresh.r8check"
        minSdk = 23
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"))
        }
    }

    lint {
        checkReleaseBuilds = false
    }
}

dependencies {
    implementation(project(":merged"))
    // CYLRefreshLayout's supertypes come from androidx.core, which :merged declares as `implementation` only.
    implementation(libs.androidx.appcompat)
}
