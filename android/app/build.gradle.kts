import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val hasGoogleServicesConfig = file("google-services.json").exists()
if (hasGoogleServicesConfig) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.lifecycle(
        "google-services.json not found in mobile/android/app. " +
            "Skipping Google Services plugin for this build."
    )
}

val releaseSigningProperties = Properties()
val releaseSigningFile = rootProject.file("key.properties")
if (releaseSigningFile.exists()) {
    releaseSigningFile.inputStream().use { releaseSigningProperties.load(it) }
}

fun readSigningProperty(name: String): String? =
    releaseSigningProperties.getProperty(name)?.trim()?.takeIf { it.isNotEmpty() }

val releaseStoreFilePath = readSigningProperty("storeFile")
val releaseStorePassword = readSigningProperty("storePassword")
val releaseKeyAlias = readSigningProperty("keyAlias")
val releaseKeyPassword = readSigningProperty("keyPassword")

val hasReleaseSigningConfig =
    releaseStoreFilePath != null &&
        releaseStorePassword != null &&
        releaseKeyAlias != null &&
        releaseKeyPassword != null

val releaseApplicationId =
    providers.gradleProperty("APP_ID").orElse("com.example.mobile").get()

val enableMinifyInRelease =
    providers.gradleProperty("ENABLE_MINIFY_IN_RELEASE")
        .map(String::toBoolean)
        .orElse(false)
        .get()

val requireReleaseSigning =
    providers.gradleProperty("REQUIRE_RELEASE_SIGNING")
        .map(String::toBoolean)
        .orElse(false)
        .get()

val enableAbiSplits =
    providers.gradleProperty("ENABLE_ABI_SPLITS")
        .map(String::toBoolean)
        .orElse(false)
        .get()

val releaseAbiFilters =
    providers.gradleProperty("ABI_FILTERS")
        .orElse("arm64-v8a,armeabi-v7a,x86_64")
        .get()
        .split(",")
        .map { it.trim() }
        .filter { it.isNotEmpty() }

android {
    namespace = "com.example.mobile"
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = releaseApplicationId
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigningConfig) {
            create("release") {
                storeFile = rootProject.file(releaseStoreFilePath!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            if (requireReleaseSigning && !hasReleaseSigningConfig) {
                throw GradleException(
                    "REQUIRE_RELEASE_SIGNING=true but android/key.properties is missing " +
                        "or incomplete. Provide storeFile/storePassword/keyAlias/keyPassword."
                )
            }

            signingConfig = if (hasReleaseSigningConfig) {
                signingConfigs.getByName("release")
            } else {
                logger.lifecycle(
                    "Release signing configuration not found in mobile/android/key.properties. " +
                        "Falling back to debug signing for local development only."
                )
                signingConfigs.getByName("debug")
            }

            isMinifyEnabled = enableMinifyInRelease
            isShrinkResources = enableMinifyInRelease
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    splits {
        abi {
            isEnable = enableAbiSplits
            reset()
            releaseAbiFilters.forEach { include(it) }
            isUniversalApk = false
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
