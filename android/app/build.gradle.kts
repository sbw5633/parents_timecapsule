plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.teamcapsule.momdadcapsule"
    compileSdk = flutter.compileSdkVersion
    // Firebase, image 관련 플러그인들이 요구하는 NDK 버전에 맞춰 고정합니다.
    // (플러그인 권장값: 27.0.12077973)
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.teamcapsule.momdadcapsule"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // cloud_firestore 등 Firebase 플러그인이 최소 SDK 23을 요구하므로 23으로 상향합니다.
        // (이 설정 이후로는 Android 23 미만 기기에서는 앱을 설치할 수 없습니다.)
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    signingConfigs {
    getByName("debug") {
        // 기본 debug.keystore를 사용하더라도 Firebase에 등록된 SHA-1과 일치해야 합니다.
        // 보통 기본 경로는 아래와 같습니다.
        storeFile = file(System.getProperty("user.home") + "/.android/debug.keystore")
    }
}
}

flutter {
    source = "../.."
}
