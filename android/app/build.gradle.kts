plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// La clave para firmar lo que se reparte va fuera del proyecto. Sin ella se firma con la de pruebas.
val clave = System.getenv("CIS_CLAVE")

android {
    namespace = "org.dominiototal.cis"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // La app pública lleva otro nombre interno para poder convivir con la personal.
        applicationId = System.getenv("CIS_ID") ?: "org.dominiototal.cis.gratis"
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

    packaging {
        jniLibs {
            // Stockfish es un programa, no una biblioteca: debe quedar extraído y sin modificar.
            useLegacyPackaging = true
            // Solo se publica para arm64: en otros procesadores Android debe rechazar la instalación.
            excludes += setOf("lib/armeabi-v7a/**", "lib/x86/**", "lib/x86_64/**", "**/libtensorflowlite_gpu_jni.so")
            keepDebugSymbols += "**/libstockfish.so"
        }
    }

    signingConfigs {
        if (clave != null) {
            create("reparto") {
                storeFile = file(clave)
                storePassword = System.getenv("CIS_CLAVE_PASE")
                keyAlias = "cis"
                keyPassword = System.getenv("CIS_CLAVE_PASE")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (clave != null) "reparto" else "debug")
        }
    }
}

dependencies {
    // Reconocimiento de voz sin Internet. JNA debe ser el AAR, que trae la biblioteca para Android.
    implementation("com.alphacephei:vosk-android:0.3.75@aar")
    implementation("net.java.dev.jna:jna:5.18.1@aar")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
