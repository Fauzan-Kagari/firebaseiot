plugins {
    id("com.android.application")
    id("kotlin-android")
    // Plugin Flutter
    id("dev.flutter.flutter-gradle-plugin")
    // Plugin Google Services (WAJIB ADA)
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.uts"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        // ID Aplikasi harus sama dengan yang didaftarkan di Firebase
        applicationId = "com.example.uts"
        
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}