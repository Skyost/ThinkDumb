plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// GitHub Actions creates this file in the runner's temporary directory.
// Local developers can also supply an absolute path to their upload keystore.
val releaseStoreFile = System.getenv("ANDROID_RELEASE_STORE_FILE")

android {
    namespace = "fr.skyost.thinkdumb"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "fr.skyost.thinkdumb"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (releaseStoreFile != null) {
            create("release") {
                storeFile = file(releaseStoreFile)
                storePassword = System.getenv("ANDROID_RELEASE_STORE_PASSWORD")
                keyAlias = System.getenv("ANDROID_RELEASE_ALIAS")
                keyPassword = System.getenv("ANDROID_RELEASE_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Keep local release-mode testing available without signing secrets.
            // The release workflow requires and verifies the upload certificate.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    // Serve scrollable RemoteViews on Android versions before native collection support.
    implementation("androidx.core:core-remoteviews:1.1.0")
    testImplementation("junit:junit:4.13.2")
}

flutter {
    source = "../.."
}
