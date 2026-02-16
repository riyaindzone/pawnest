plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.pawnestpartnerapp"
    // Use the explicit flutter property for compileSdk
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        namespace = "com.example.pawnestpartnerapp"

        // Setting manually to 23 for Firebase stability
        // as flutter.minSdkVersion can sometimes return 16/19
        minSdk = flutter.minSdkVersion

        // Fix for the 'Unresolved reference: targetSdk' error:
        // We use the integer value directly or the correct flutter variable name
        targetSdk = 34

        // Handling null safety for version codes
        versionCode = flutter.versionCode ?: 1
        versionName = flutter.versionName ?: "1.0"

        // Enable MultiDex to handle the large number of Firebase methods
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // Signing with the debug keys for now
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Standard MultiDex dependency for Android
    implementation("androidx.multidex:multidex:2.0.1")
}
