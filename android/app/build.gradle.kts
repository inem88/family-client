import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { localProperties.load(it) }
}

val flutterVersionCode = localProperties.getProperty("flutter.versionCode") ?: "1"
val flutterVersionName = localProperties.getProperty("flutter.versionName") ?: "1.0"

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

val storeFilePath = keystoreProperties.getProperty("storeFile")
val releaseKeystoreFile = storeFilePath?.let { file(it) }
val hasReleaseKeystore =
    keystorePropertiesFile.exists() &&
        storeFilePath != null &&
        releaseKeystoreFile != null &&
        releaseKeystoreFile.isFile

/** В Docker включаем через ORG_GRADLE_PROJECT_requireReleaseSigning=true — без keystore release не собираем (иначе debug-подпись и нельзя обновить поверх). */
val requireReleaseSigning =
    project.findProperty("requireReleaseSigning")?.toString() == "true"

android {
    namespace = "com.privoce.vocechatclient"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Отдельный id — ставится рядом со старым VoceChat (com.privoce.vocechatclient), без замены.
        applicationId = "com.familychat.app"
        minSdk = 21
        targetSdk = 34
        versionCode = flutterVersionCode.toInt()
        versionName = flutterVersionName
        multiDexEnabled = true
    }

    signingConfigs {
        create("release") {
            if (hasReleaseKeystore) {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = releaseKeystoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig =
                when {
                    hasReleaseKeystore -> signingConfigs.getByName("release")
                    requireReleaseSigning ->
                        error(
                            "Release keystore required: android/key.properties + storeFile are missing or invalid. " +
                                "Without them Gradle signs release with the debug key — updates then fail (Android asks to uninstall first). " +
                                "Fix storeFile path (relative to android/app/) or add keystore."
                        )
                    else -> signingConfigs.getByName("debug")
                }
        }
    }

    lint {
        checkReleaseBuilds = false
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("androidx.multidex:multidex:2.0.1")
}
