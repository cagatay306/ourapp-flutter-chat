plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.ourapp.chat.ourapp"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.ourapp.chat.ourapp"
        minSdk = flutter.minSdkVersion // Düzeltme burada! Firebase için 21 olmalı.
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
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase "ana boru listesi" (BOM) - Bu, tüm Firebase kütüphanelerinin uyumlu versiyonlarını yönetir.
    implementation(platform("com.google.firebase:firebase-bom:33.1.0"))

    // Firebase ile ilgili projemize eklediğimiz "tesisat boruları"nın Android karşılıkları.
    // Kimlik Doğrulama için
    implementation("com.google.firebase:firebase-auth")
    // Veritabanı (Firestore) için
    implementation("com.google.firebase:firebase-firestore")
    // Firebase'in temel analiz araçları (genellikle eklenmesi tavsiye edilir)
    implementation("com.google.firebase:firebase-analytics")
}
