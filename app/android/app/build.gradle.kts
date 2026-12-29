plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "app.zaino"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "30.0.16248370"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "app.zaino"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Yayın imzası (web.yml gizli değerlerden verir). Android, imzası değişen güncellemeyi eskisinin
    // üstüne kurmaz; bu yüzden yayınların hepsi aynı anahtarla imzalanmalı.
    val releaseKeystore = System.getenv("ZAINO_KEYSTORE_FILE")
    if (!releaseKeystore.isNullOrEmpty()) {
        signingConfigs.create("release") {
            storeFile = file(releaseKeystore)
            storePassword = System.getenv("ZAINO_KEYSTORE_PASSWORD")
            keyAlias = "zaino"
            keyPassword = System.getenv("ZAINO_KEYSTORE_PASSWORD")
        }
    }

    buildTypes {
        release {
            // Anahtar yoksa (yerel deneme) debug imzasıyla derlenir.
            signingConfig = signingConfigs.getByName(if (releaseKeystore.isNullOrEmpty()) "debug" else "release")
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
