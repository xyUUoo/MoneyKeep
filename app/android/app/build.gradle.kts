import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 签名配置：从 key.properties 读取（debug/release 共用同一签名，
// 保证模拟器 debug 包与手机 release 包可互相覆盖升级）
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.moneykeep.moneykeep"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // ML Kit bundled OCR 模型必须未压缩（mmap 加载），压缩会导致初始化 NPE
    // onnx 模型同样保持未压缩，直接 mmap 读取
    androidResources {
        noCompress += listOf("binarypb", "fb", "bin", "bincfg", "tflite", "mlkit-google-ocr-models", "onnx")
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.moneykeep.moneykeep"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        // 版本号四位显示：1.0.x.<build>，最后一位随构建递增，方便区分测试包
        versionName = "1.0.22.${flutter.versionCode}"
        // PP-OCR 原生引擎：只打这 3 个 ABI（对应 jniLibs 里的 libonnxruntime.so）
        ndk {
            abiFilters += listOf("arm64-v8a", "armeabi-v7a", "x86_64")
        }
        externalNativeBuild {
            cmake {
                cppFlags += "-std=c++17"
            }
        }
    }

    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
        }
    }

    signingConfigs {
        create("moneykeep") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        debug {
            signingConfig = signingConfigs.getByName("moneykeep")
        }
        release {
            signingConfig = signingConfigs.getByName("moneykeep")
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

// OCR 引擎：Tesseract 离线中文识别（v1.0.21 替换 ML Kit——ML Kit bundled 在该设备初始化 NPE，国产 ROM 兼容问题）
// + PP-OCR (RapidOCR) v1.0.23 起优先：MAA 同款 det+rec ONNX 模型。
//   注意：onnxruntime 的 Java JNI 层（OrtSession.run）在 Android 15 (HyperOS 2) 上必崩
//   （convertToTensorInfo GetMethodID java_class==null，1.15~1.20 全部实机验证崩溃）
//   → 原生 C API 方案：libonnxruntime.so 放 jniLibs，cpp/ocr_engine.cpp 直连 C API，绕开 Java JNI。
dependencies {
    // JitPack 上 com.github.adaptech-cz:Tesseract4Android 是聚合 POM（空 jar），
    // 真正的 aar 在 com.github.adaptech-cz.Tesseract4Android:tesseract4android（自带 leptonica+tess native，无 openmp 变体冲突）
    implementation("com.github.adaptech-cz.Tesseract4Android:tesseract4android:4.9.0")
}
