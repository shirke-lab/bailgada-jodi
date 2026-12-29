import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // Flutter Gradle प्लगइन Android व Kotlin प्लगइननंतरच लागू करावे.
    id("dev.flutter.flutter-gradle-plugin")
}

// android/key.properties असल्यास त्यातून release keystore वाचला जातो.
// नसल्यास (स्थानिक डेव्ह) debug स्वाक्षरीवर पडतो — त्यामुळे build कधीही फसत नाही.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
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

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // स्थिर release keystore असल्यास त्याने स्वाक्षरी — जुन्या ॲपवर थेट अपडेट होते.
            // नसल्यास debug वर पडतो (फक्त स्थानिक चाचणीसाठी; असे APK वितरित करू नका).
            signingConfig = if (hasReleaseKey) {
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

// Firebase: google-services.json असल्यासच Google Services प्लगइन लागू होतो,
// त्यामुळे कॉन्फिग नसतानाही ॲप बिल्ड होते.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}
