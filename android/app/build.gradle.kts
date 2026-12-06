import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (local) or the same file written by CI
// from GitHub Secrets. Without it, release builds fall back to debug keys.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

// Beta builds (CJ_BETA=true, set by CI for the beta branch and -beta versions)
// install as a separate app with its own data next to the stable one.
val isBeta = System.getenv("CJ_BETA") == "true"

// Test builds from PRs (CJ_TEST=true, set by CI) install as one more separate
// app, "Test …", signed with the non-secret key in android/test-signing so each
// new test build installs over the previous one.
val isTest = System.getenv("CJ_TEST") == "true"
val testKeystoreFile = rootProject.file("test-signing/test.keystore")

val appLabel = when {
    isTest -> "Test CapitansJournal"
    isBeta -> "β CapitansJournal"
    else -> "CapitansJournal"
}

android {
    namespace = "com.example.flutter_test_logger"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Permanent app identity: never change after a release, or updates stop installing.
        applicationId = "io.github.evgeniytsupikov.captainsjournal"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        if (isTest) {
            applicationIdSuffix = ".test"
        } else if (isBeta) {
            applicationIdSuffix = ".beta"
        }
        manifestPlaceholders["appLabel"] = appLabel
    }

    signingConfigs {
        create("test") {
            keyAlias = "test"
            keyPassword = "captainsjournal-test"
            storeFile = testKeystoreFile
            storePassword = "captainsjournal-test"
        }
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        // Local runs from the IDE (flutter run) install a separate "Dev" app with
        // its own data, so they never clash with the signed release or beta.
        debug {
            applicationIdSuffix = ".dev"
            manifestPlaceholders["appLabel"] = "Dev $appLabel"
        }
        release {
            signingConfig = if (isTest) {
                signingConfigs.getByName("test")
            } else if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Тема AppCompat для окна отпечатка/лица (local_auth) на Android 8 и старше.
    implementation("androidx.appcompat:appcompat:1.7.0")
}
