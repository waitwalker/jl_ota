import org.gradle.api.JavaVersion
import org.gradle.api.Project
import org.gradle.api.artifacts.ProjectDependency
import org.gradle.api.artifacts.repositories.FlatDirectoryArtifactRepository
import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension

buildscript {
    val kotlinVersion = "2.4.0"

    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/central") }
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.1.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

plugins {
    id("com.android.library")
}

group = "com.jieli.otasdk"
version = "1.0-SNAPSHOT"

val kotlinVersion = "2.4.0"

// 本地 AAR 会作为 runtime 依赖传递到依赖本插件的上层插件模块及宿主 application 模块。
// 仅挂到本模块、application 模块及直接/间接依赖本模块的子工程，避免无关插件也使用 flatDir。
val jlOtaLibsDir = file("libs")
val pluginProject = project

fun Project.ensureJlOtaFlatDir() {
    val alreadyAdded = repositories
        .filterIsInstance<FlatDirectoryArtifactRepository>()
        .any { jlOtaLibsDir in it.dirs }
    if (!alreadyAdded) {
        repositories.flatDir {
            dirs(jlOtaLibsDir)
        }
    }
}

rootProject.allprojects {
    val target = this
    if (target == pluginProject) {
        target.ensureJlOtaFlatDir()
    } else {
        pluginManager.withPlugin("com.android.application") {
            target.ensureJlOtaFlatDir()
        }
    }
}

gradle.projectsEvaluated {
    val consumers = mutableSetOf(pluginProject.name)
    var changed = true
    while (changed) {
        changed = false
        rootProject.allprojects.forEach { candidate ->
            if (candidate.name !in consumers) {
                val dependsOnConsumer = candidate.configurations.any { config ->
                    config.dependencies.any { dep ->
                        dep is ProjectDependency && dep.name in consumers
                    }
                }
                if (dependsOnConsumer) {
                    consumers.add(candidate.name)
                    candidate.ensureJlOtaFlatDir()
                    changed = true
                }
            }
        }
    }
}

repositories {
    google()
    mavenCentral()
    maven { url = uri("https://maven.aliyun.com/repository/google") }
    maven { url = uri("https://maven.aliyun.com/repository/central") }
    maven { url = uri("https://maven.aliyun.com/repository/public") }
    maven { url = uri("https://jitpack.io") }
}

android {
    namespace = "com.jieli.otasdk"
    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
        getByName("test") {
            java.srcDirs("src/test/kotlin")
        }
    }

    defaultConfig {
        minSdk = 24
        ndk {
            abiFilters += listOf("armeabi-v7a", "arm64-v8a", "x86", "x86_64")
        }
    }

    buildTypes {
        getByName("release") {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
        getByName("debug") {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }

    buildFeatures {
        buildConfig = true
    }

    testOptions {
        unitTests.all {
            it.useJUnitPlatform()
            it.outputs.upToDateWhen { false }

            it.testLogging {
                events("passed", "skipped", "failed", "standardOut", "standardError")
                showStandardStreams = true
            }
        }
    }
}

fun configureKotlin() {
    extensions.configure(KotlinAndroidProjectExtension::class.java) {
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_17)
        }
    }
}

if (extensions.findByName("kotlin") != null) {
    configureKotlin()
} else {
    plugins.withId("org.jetbrains.kotlin.android") {
        configureKotlin()
    }
}

dependencies {
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5:$kotlinVersion")
    testImplementation("org.mockito:mockito-core:5.0.0")
    testRuntimeOnly("org.junit.jupiter:junit-jupiter-engine:5.10.1")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher:1.10.1")

    implementation(":jl-component-lib_V1.4.0_10400-release@aar")
    implementation(":jl_bt_ota_V1.11.0_11015-release@aar")

    implementation("androidx.appcompat:appcompat:1.7.1")
    implementation("androidx.lifecycle:lifecycle-viewmodel-ktx:2.4.0")
    implementation("androidx.fragment:fragment:1.3.6")
    implementation("androidx.annotation:annotation:1.3.0")
}
