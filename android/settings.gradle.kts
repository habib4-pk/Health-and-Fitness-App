pluginManagement {
    val flutterSdkPath =
        run {
            // First try to get from environment variable
            val envFlutterRoot = System.getenv("FLUTTER_ROOT")
            if (envFlutterRoot != null) {
                return@run envFlutterRoot
            }
            
            // Then try to get from local.properties
            val localPropertiesFile = file("local.properties")
            if (localPropertiesFile.exists()) {
                val properties = java.util.Properties()
                localPropertiesFile.inputStream().use { properties.load(it) }
                val flutterSdkPath = properties.getProperty("flutter.sdk")
                if (flutterSdkPath != null) {
                    return@run flutterSdkPath
                }
            }
            
            // If neither works, throw an error with helpful message
            throw GradleException(
                "Flutter SDK not found. Define location with flutter.sdk in the local.properties file " +
                "or with a FLUTTER_ROOT environment variable. " +
                "Run 'flutter pub get' to generate local.properties automatically."
            )
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.9.1" apply false
    // START: FlutterFire Configuration
    id("com.google.gms.google-services") version("4.3.15") apply false
    // END: FlutterFire Configuration
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

include(":app")
