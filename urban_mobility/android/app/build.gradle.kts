import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val tomtomPropertiesFile = rootProject.file("../secrets/tomtom.properties")
val tomtomProperties = Properties().apply {
    if (tomtomPropertiesFile.exists()) {
        tomtomPropertiesFile.inputStream().use { load(it) }
    }
}

fun readTomTomProperty(
    properties: Properties,
    key: String,
    defaultValue: String
): String {
    val directValue = properties.getProperty(key)
    if (directValue != null) {
        return directValue.trim()
    }
    val bomKey = properties.stringPropertyNames()
        .firstOrNull { it.trimStart('\uFEFF').trim() == key }
    return if (bomKey != null) {
        properties.getProperty(bomKey, defaultValue).trim()
    } else {
        defaultValue
    }
}

fun readRawProperty(
    file: File,
    key: String
): String? {
    if (!file.exists()) {
        return null
    }
    val content = file.readText(Charsets.UTF_8).replace("\uFEFF", "")
    val regex = Regex("^\\s*${Regex.escape(key)}\\s*=\\s*(.+)\\s*$")
    return content.lineSequence()
        .map { it.trimEnd() }
        .firstOrNull { line ->
            val trimmed = line.trim()
            trimmed.isNotEmpty() && !trimmed.startsWith("#") && regex.containsMatchIn(line)
        }
        ?.let { line -> regex.find(line)?.groupValues?.get(1)?.trim() }
}

var tomtomApiKey = readTomTomProperty(
    tomtomProperties,
    "TOMTOM_API_KEY",
    "PASTE_YOUR_TOMTOM_API_KEY_HERE"
)
if (tomtomApiKey == "PASTE_YOUR_TOMTOM_API_KEY_HERE") {
    readRawProperty(tomtomPropertiesFile, "TOMTOM_API_KEY")?.let {
        tomtomApiKey = it
    }
}

var tomtomSearchBaseUrl = readTomTomProperty(
    tomtomProperties,
    "TOMTOM_SEARCH_BASE_URL",
    "https://api.tomtom.com"
)
if (tomtomSearchBaseUrl == "https://api.tomtom.com") {
    readRawProperty(tomtomPropertiesFile, "TOMTOM_SEARCH_BASE_URL")?.let {
        tomtomSearchBaseUrl = it
    }
}

var tomtomRoutingBaseUrl = readTomTomProperty(
    tomtomProperties,
    "TOMTOM_ROUTING_BASE_URL",
    "https://api.tomtom.com"
)
if (tomtomRoutingBaseUrl == "https://api.tomtom.com") {
    readRawProperty(tomtomPropertiesFile, "TOMTOM_ROUTING_BASE_URL")?.let {
        tomtomRoutingBaseUrl = it
    }
}

if (tomtomApiKey.isBlank() || tomtomApiKey == "PASTE_YOUR_TOMTOM_API_KEY_HERE") {
    println(
        "TomTom config not found at: ${tomtomPropertiesFile.absolutePath} " +
            "(exists=${tomtomPropertiesFile.exists()}, keys=${tomtomProperties.stringPropertyNames()})"
    )
    throw GradleException(
        "TOMTOM_API_KEY nao encontrada. Preencha em secrets/tomtom.properties."
    )
}

android {
    namespace = "com.example.urban_mobility"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        buildConfig = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.urban_mobility"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        ndk {
            abiFilters += listOf("arm64-v8a", "x86_64")
        }

        buildConfigField("String", "TOMTOM_API_KEY", "\"$tomtomApiKey\"")
        buildConfigField(
            "String",
            "TOMTOM_SEARCH_BASE_URL",
            "\"$tomtomSearchBaseUrl\""
        )
        buildConfigField(
            "String",
            "TOMTOM_ROUTING_BASE_URL",
            "\"$tomtomRoutingBaseUrl\""
        )
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    lint {
        checkReleaseBuilds = false
        abortOnError = false
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.tomtom.sdk.maps:map-display:1.26.4")
}
