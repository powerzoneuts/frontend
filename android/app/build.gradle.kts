plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "co.edu.uts.uts_powerzone"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Identificador provisional de aplicacion (Fase 00).
        // Debe revisarse y confirmarse institucionalmente antes de publicacion.
        applicationId = "co.edu.uts.powerzone.app"
        // Compatibilidad minima objetivo: Android 8.0 (API 26).
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "environment"

    buildFeatures {
        resValues = true
    }

    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            resValue("string", "app_name", "UTS POWER ZONE (DEV)")
            manifestPlaceholders["authRedirectScheme"] = "co.edu.uts.powerzone.app.dev"
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "UTS POWER ZONE")
            manifestPlaceholders["authRedirectScheme"] = "co.edu.uts.powerzone.app"
        }
    }

    buildTypes {
        release {
            // Firma temporal de depuracion para compilacion local.
            // La firma de produccion se configurara en fases posteriores.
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
