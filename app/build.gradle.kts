plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
}

val dotenvFile = rootProject.file(".env")
val dotenvValues = mutableMapOf<String, String>()
if (dotenvFile.exists()) {
    dotenvFile.readLines().forEachIndexed { index, rawLine ->
        val line = rawLine.trim()
        if (line.isEmpty() || line.startsWith("#")) return@forEachIndexed

        val separator = line.indexOf('=')
        if (separator <= 0) {
            throw GradleException(".env line ${index + 1} must use KEY=VALUE format")
        }

        val key = line.substring(0, separator).trim()
        if (!key.matches(Regex("[A-Za-z_][A-Za-z0-9_]*"))) {
            throw GradleException(".env line ${index + 1} has an invalid key")
        }
        val rawValue = line.substring(separator + 1).trim()
        val value = if (
            rawValue.length >= 2 &&
            ((rawValue.startsWith('"') && rawValue.endsWith('"')) ||
                (rawValue.startsWith('\'') && rawValue.endsWith('\'')))
        ) {
            rawValue.substring(1, rawValue.length - 1)
        } else {
            rawValue
        }
        if (dotenvValues.put(key, value) != null) {
            throw GradleException(".env contains duplicate key: $key")
        }
    }
}

fun configValue(key: String, required: Boolean = true): String {
    val value = System.getenv(key)?.takeIf { it.isNotBlank() }
        ?: dotenvValues[key]?.takeIf { it.isNotBlank() }
    if (value == null && required) {
        throw GradleException("Missing $key; set an environment variable or copy .env.example to .env")
    }
    return value.orEmpty()
}

fun buildConfigString(value: String): String =
    "\"${value.replace("\\", "\\\\").replace("\"", "\\\"")}\""

val fitPassApiBaseUrl = configValue("FITPASS_API_BASE_URL").let {
    if (it.endsWith("/")) it else "$it/"
}
val googleClientId = configValue("GOOGLE_CLIENT_ID", required = false)
val qrCodeApiBaseUrl = configValue("QR_CODE_API_BASE_URL").let {
    it.trimEnd('/') + "/"
}

base {
    archivesName.set("FitPass")
}

android {
    namespace = "com.example.fitpassapp"
    compileSdk {
        version = release(37)
    }

    defaultConfig {
        applicationId = "com.example.fitpassapp"
        minSdk = 24
        targetSdk = 37
        versionCode = 1
        versionName = "1.0"

        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        buildConfigField("String", "FITPASS_API_BASE_URL", buildConfigString(fitPassApiBaseUrl))
        buildConfigField("String", "GOOGLE_CLIENT_ID", buildConfigString(googleClientId))
        buildConfigField("String", "QR_CODE_API_BASE_URL", buildConfigString(qrCodeApiBaseUrl))
    }

    buildTypes {
        release {
            optimization {
                enable = true
                packageScope = setOf("androidx.**", "kotlin.**", "kotlinx.**")
            }
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    buildFeatures {
        compose = true
        buildConfig = true
    }
}

dependencies {
    implementation("io.coil-kt:coil-compose:2.5.0")
    implementation("androidx.credentials:credentials:1.2.2")
    implementation("androidx.credentials:credentials-play-services-auth:1.2.2")
    implementation("com.google.android.libraries.identity.googleid:googleid:1.1.0")
    implementation("com.squareup.retrofit2:retrofit:2.9.0")
    implementation("com.squareup.retrofit2:converter-gson:2.9.0")
    implementation("com.google.zxing:core:3.5.3")
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.compose.material3)
    implementation(libs.androidx.compose.ui)
    implementation(libs.androidx.compose.ui.graphics)
    implementation(libs.androidx.compose.ui.tooling.preview)
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.lifecycle.runtime.ktx)
    testImplementation(libs.junit)
    androidTestImplementation(platform(libs.androidx.compose.bom))
    androidTestImplementation(libs.androidx.compose.ui.test.junit4)
    androidTestImplementation(libs.androidx.espresso.core)
    androidTestImplementation(libs.androidx.junit)
    debugImplementation(libs.androidx.compose.ui.test.manifest)
    debugImplementation(libs.androidx.compose.ui.tooling)
}