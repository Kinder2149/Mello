import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Signature de la version « release » : android/key.properties (jamais versionné).
// Créé par outils/creer_cle.ps1. Sans lui, la version « release » ne se fait pas.
val clesFichier = rootProject.file("key.properties")
val cles = Properties().apply {
    if (clesFichier.exists()) clesFichier.inputStream().use { load(it) }
}

android {
    namespace = "fr.motsdularge.jeu"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Identifiant sans nom de personne.
        applicationId = "fr.motsdularge.jeu"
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

    // Deux versions, une seule différence : « famille » embarque les photos
    // (voir pubspec.yaml), « publique » non.
    flavorDimensions += "version"
    productFlavors {
        create("famille") { dimension = "version" }
        create("publique") { dimension = "version" }
    }

    signingConfigs {
        create("release") {
            if (clesFichier.exists()) {
                keyAlias = cles.getProperty("keyAlias")
                keyPassword = cles.getProperty("keyPassword")
                storeFile = file(cles.getProperty("storeFile"))
                storePassword = cles.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

// Pas de signature de secours : la version « release » s'arrête avec un message clair.
gradle.taskGraph.whenReady {
    val demandeRelease = allTasks.any { it.name.contains("Release") }
    if (demandeRelease && !clesFichier.exists()) {
        throw GradleException(
            "Pas de clé de signature : la version « release » ne se fait pas. " +
                "Lancer outils\\creer_cle.ps1 une fois (voir outils/README.md), puis relancer."
        )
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
