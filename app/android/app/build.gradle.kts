import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load release signing creds from `android/key.properties` if present.
// Keep the file outside version control; commit `key.properties.template` instead.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Per-ABI versionCode offsets — Play Store needs each APK to have a unique
// versionCode so it can route the right binary to each device.
val abiVersionCodes = mapOf(
    "armeabi-v7a" to 1,
    "arm64-v8a" to 2,
    "x86_64" to 3,
)

android {
    namespace = "com.careerbrowser.career_browser"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (uses java.time on
        // older Android API levels through desugaring).
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.careerbrowser.career_browser"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // flutter_local_notifications uses multiple methods that push past
        // the default Dex method limit on older minSdks.
        multiDexEnabled = true
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                // Resolve storeFile relative to the android/ root (where
                // key.properties lives) so the same properties file works
                // whether the keystore sits next to it or elsewhere.
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    // Per-ABI APKs are produced via `flutter build apk --split-per-abi`.
    // Gradle splits here conflict with the Flutter plugin's `ndk.abiFilters`
    // on both debug and release builds.

    buildTypes {
        release {
            // Fall back to debug signing when key.properties is absent so
            // other developers / CI can still `flutter build apk` without
            // access to the keystore.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8 currently strips reflection used by Sentry / pdf, so we keep
            // it disabled until proper ProGuard rules are in place. Per-ABI
            // splits already give us most of the size win.
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

// Bump the versionCode for each ABI-specific APK so the Play Store accepts
// them as distinct uploads. The base versionCode comes from pubspec.yaml
// (defaultConfig.versionCode = flutter.versionCode).
androidComponents {
    onVariants { variant ->
        // The base versionCode used by the universal/defaultConfig output.
        // Use `flutter.versionCode` directly to avoid relying on per-output
        // get() ordering during the configuration phase.
        val baseCode = flutter.versionCode
        variant.outputs.forEach { output ->
            val abiName = output.filters.find {
                it.filterType.toString() == "ABI"
            }?.identifier
            val offset = abiVersionCodes[abiName] ?: 0
            output.versionCode.set(baseCode * 1000 + offset)
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Core library desugaring is required by flutter_local_notifications.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
