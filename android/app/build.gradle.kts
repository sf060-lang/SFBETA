plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.sfbeta.sfbeta"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.sfbeta.sfbeta"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        // Varsayılan ~/.android/debug.keystore kullanılmaz: Android araçları
        // onu bulamazsa kendiliğinden yeni anahtar üretir ve güncelleme
        // kurulu uygulamanın üzerine kurulamaz.
        System.getenv("SFBETA_KEYSTORE")?.let { path ->
            create("yayin") {
                storeFile = file(path)
                storePassword = "android"
                keyAlias = "androiddebugkey"
                keyPassword = "android"
            }
        }
    }

    buildTypes {
        release {
            // GitHub'da yayın anahtarı, geliştirirken hata ayıklama anahtarı.
            signingConfig = signingConfigs.getByName(
                if (System.getenv("SFBETA_KEYSTORE") != null) "yayin" else "debug"
            )
            proguardFiles("proguard-rules.pro")
        }
    }

    packaging {
        jniLibs {
            // Yerel kitaplıklar APK içinde sıkıştırılsın; indirme küçülür.
            useLegacyPackaging = true
            // Intel işlemcili cihaz çok az; VLC orada yer kaplamasın.
            excludes += setOf("lib/x86_64/libvlc.so", "lib/x86_64/libvlcjni.so")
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
    implementation("androidx.core:core:1.13.1")
    // Yedek oynatıcı
    implementation("org.videolan.android:libvlc-all:3.6.3")
}
