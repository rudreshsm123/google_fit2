plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")  // Google Services plugin
    id("com.google.android.libraries.mapsplatform.secrets-gradle-plugin")  // For API keys
    id("com.google.firebase.crashlytics")  // Firebase Crashlytics
}

android {
    namespace = "com.healthapp.health_fit_tracker"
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
        applicationId = "com.healthapp.health_fit_tracker"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 23  // Minimum SDK version for Google Fit
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        // Add applicationName to resolve the placeholder in AndroidManifest.xml
        manifestPlaceholders["applicationName"] = "android.app.Application"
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
    // Google Play Services version - use consistent versioning
    val playServicesVersion = "20.7.0"
    
    implementation("com.google.android.gms:play-services-base:18.2.0")
    implementation("com.google.android.gms:play-services-basement:18.2.0")
    
    // Import the Firebase BoM (Bill of Materials)
    implementation(platform("com.google.firebase:firebase-bom:32.4.1"))
    
    // Firebase dependencies
    implementation("com.google.firebase:firebase-analytics-ktx")
    implementation("com.google.firebase:firebase-auth-ktx")
    implementation("com.google.firebase:firebase-firestore-ktx")
    implementation("com.google.firebase:firebase-storage-ktx")
    implementation("com.google.firebase:firebase-crashlytics-ktx")
    
    // Google Sign-In
    implementation("com.google.android.gms:play-services-auth:$playServicesVersion")
    implementation("com.google.android.gms:play-services-auth-api-phone:$playServicesVersion")
    implementation("com.google.android.gms:play-services-auth-base:$playServicesVersion")
    
    // Google Fit
    implementation("com.google.android.gms:play-services-fitness:21.1.0")
    implementation("com.google.android.gms:play-services-identity:18.0.1")
}
