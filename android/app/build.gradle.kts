import java.io.File
import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
var resolvedStoreFile: File? = null
var releaseStorePassword: String? = null
var releaseKeyAlias: String? = null
var releaseKeyPassword: String? = null
val hasReleaseSigning = keystorePropertiesFile.isFile

if (hasReleaseSigning) {
    keystorePropertiesFile.bufferedReader(Charsets.UTF_8).use { keystoreProperties.load(it) }
    val requiredKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
    val missingKeys = requiredKeys.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
    if (missingKeys.isNotEmpty()) {
        throw GradleException(
            "Missing required keys in android/key.properties: ${missingKeys.joinToString(", ")}"
        )
    }
    val storeFilePath = keystoreProperties.getProperty("storeFile").trim()
    val candidateStoreFile = if (File(storeFilePath).isAbsolute) {
        File(storeFilePath)
    } else {
        rootProject.file(storeFilePath)
    }
    if (!candidateStoreFile.isFile) {
        throw GradleException(
            "Release keystore file not found: ${candidateStoreFile.absolutePath}"
        )
    }
    resolvedStoreFile = candidateStoreFile
    releaseStorePassword = keystoreProperties.getProperty("storePassword")
    releaseKeyAlias = keystoreProperties.getProperty("keyAlias").trim()
    releaseKeyPassword = keystoreProperties.getProperty("keyPassword")
}

android {
    namespace = "dev.thedrone7.goodanime"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "dev.thedrone7.goodanime"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        
        ndk {
            abiFilters.add("arm64-v8a")
            abiFilters.add("x86_64")
        }
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = resolvedStoreFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            signingConfig = if (hasReleaseSigning) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    externalNativeBuild {
        cmake {
            path = file("CMakeLists.txt")
        }
    }

    androidResources {
        ignoreAssetsPattern = "!.svn:!.git:!.ds_store:!*.scc:<dir>_*:!CVS:!thumbs.db:!picasa.ini:!*~"
    }
}

flutter {
    source = "../.."
}

if (!hasReleaseSigning && System.getenv("CI")?.equals("true", ignoreCase = true) == true) {
    val releasePackagingTask = Regex("^(assemble|bundle|package|sign).*Release(Bundle|UniversalApk|Apk)?$")
    gradle.taskGraph.whenReady {
        val hasReleaseTask = allTasks.any { task ->
            task.project == project && releasePackagingTask.matches(task.name)
        }
        if (hasReleaseTask) {
            throw GradleException(
                "Release signing configuration (android/key.properties) is required for CI release builds."
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

dependencies {
    implementation("androidx.work:work-runtime-ktx:2.12.0")
}
