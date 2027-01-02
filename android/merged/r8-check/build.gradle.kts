// An app with R8 on that depends on :merged, so none of its compileOnly libraries is on the class path, and on Lottie,
// an animation library an app may add. It is not published: assembleRelease is the check that the consumer rules name
// every missing class. What the libraries find by name shows only when the release APK runs (MainActivity).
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
    // Optional for the libraries (the animation engine finds it by name); it brings okio 1.x.
    implementation(libs.lottie) {
        // Lottie would put AppCompat, and with it androidx.core, on this app's compile class path and hide a library
        // that does not pass androidx.core on; :merged still brings AppCompat at run time.
        exclude(group = "androidx.appcompat")
    }
}
