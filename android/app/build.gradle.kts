plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.video_app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        // FIX: Combined 'targetCompati' and 'bility' into one line and corrected syntax
        targetCompatibility = JavaVersion.VERSION_17
    }
    // FIX: Replaced deprecated 'packagingOptions' block with 'packaging' and Kotlin DSL syntax
    packaging {
        resources {
            excludes += "META-INF/LICENSE"
            excludes += "META-INF/DEPENDENCIES"
            excludes += "META-INF/ASL2.0"
            excludes += "META-INF/NOTICE"
            excludes += "/META-INF/{AL2.0,LGPL2.1}" // Common standard exclusions
        }
        // If you encounter issues with native libraries (.so files), you might need:
        // jniLibs {
        //     excludes += "lib/x86/libc++_shared.so"
        // }
    }

    kotlinOptions {
        // This line was valid, just providing context that often jvmTarget is a string literal.
        // FIX: Ensure this is "17" if source/targetCompatibility is VERSION_17, or "1.8" if it's VERSION_1_8
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.video_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true // Crucial for FFmpegKit and large number of methods
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}