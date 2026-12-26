plugins {
    id("com.android.application")
    // Flutter Gradle प्लगइन Android व Kotlin प्लगइननंतरच लागू करावे.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.bailgada.jodi"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.bailgada.jodi"
        // ॲपची किमान आवृत्ती (Android 6.0+).
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // डेव्ह-स्वाक्षरी; Play Store साठी key.properties + स्वतःचा keystore वापरा.
            signingConfig = signingConfigs.getByName("debug")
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

// Firebase: google-services.json असल्यासच Google Services प्लगइन लागू होतो,
// त्यामुळे कॉन्फिग नसतानाही ॲप बिल्ड होते.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}
