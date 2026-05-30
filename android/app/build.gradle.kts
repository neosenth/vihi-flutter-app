import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Load key.properties for release signing
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Load local.properties (usually gitignored) for local secrets
val localPropertiesFile = rootProject.file("local.properties")
val localProperties = Properties()
if (localPropertiesFile.exists()) {
    localProperties.load(FileInputStream(localPropertiesFile))
}

// Optionally load app root .env for developer convenience (do NOT commit secrets)
fun loadDotEnvValue(key: String): String? {
    val dotEnvFile = rootProject.file("../.env")
    if (!dotEnvFile.exists()) return null
    return dotEnvFile.readLines()
        .asSequence()
        .map { it.trim() }
        .filter { it.isNotEmpty() && !it.startsWith("#") }
        .mapNotNull { line ->
            val idx = line.indexOf('=')
            if (idx <= 0) return@mapNotNull null
            val k = line.substring(0, idx).trim()
            val v = line.substring(idx + 1).trim().trim('"').trim('\'')
            if (k == key) v else null
        }
        .firstOrNull()
}

val mapsApiKey: String =
    System.getenv("GOOGLE_MAPS_ANDROID_API_KEY")
        ?: localProperties.getProperty("GOOGLE_MAPS_ANDROID_API_KEY")
        ?: loadDotEnvValue("GOOGLE_MAPS_ANDROID_API_KEY")
        ?: System.getenv("GOOGLE_MAPS_API_KEY")
        ?: localProperties.getProperty("GOOGLE_MAPS_API_KEY")
        ?: loadDotEnvValue("GOOGLE_MAPS_API_KEY")
        ?: ""

android {
    namespace = "com.neosenth.vihi"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    dependencies {
        coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
        // Play Feature Delivery: Android 14-compatible replacement for deprecated play:core.
        // Required by Flutter embedding (PlayStoreDeferredComponentManager, SplitCompat).
        implementation("androidx.core:core-ktx:1.17.0")
        implementation("com.google.android.play:feature-delivery:2.1.0")
        implementation("com.google.android.play:feature-delivery-ktx:2.1.0")
        implementation("com.google.android.play:app-update:2.1.0")
        implementation("com.google.android.play:app-update-ktx:2.1.0")
        implementation("com.google.android.gms:play-services-auth:21.5.1")
        val cameraXVersion = "1.4.2"
        implementation("androidx.camera:camera-core:$cameraXVersion")
        implementation("androidx.camera:camera-camera2:$cameraXVersion")
        implementation("androidx.camera:camera-lifecycle:$cameraXVersion")
        implementation("androidx.camera:camera-video:$cameraXVersion")
        implementation("androidx.camera:camera-view:$cameraXVersion")
        implementation("com.google.mlkit:face-detection:16.1.7")
        val media3Version = "1.9.0"
        implementation("androidx.media3:media3-common:$media3Version")
        implementation("androidx.media3:media3-transformer:$media3Version")
        implementation("androidx.media3:media3-effect:$media3Version")
        implementation("androidx.media3:media3-muxer:$media3Version")
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    defaultConfig {
        applicationId = "com.neosenth.vihi"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a", "x86_64")
        }

        // Google Maps Android SDK key (required by google_maps_flutter)
        manifestPlaceholders["MAPS_API_KEY"] = mapsApiKey
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
