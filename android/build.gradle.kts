import java.io.File // Tambahkan import ini biar aman

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// PERBAIKAN DI SINI: Menggunakan File(...)
rootProject.buildDir = File("../build")

subprojects {
    // PERBAIKAN DI SINI: Menggunakan File(...)
    project.buildDir = File(rootProject.buildDir, project.name)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.buildDir)
}

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Classpath Google Services
        classpath("com.google.gms:google-services:4.4.0")
        
        // Jika nanti error Kotlin version, uncomment baris bawah ini:
        // classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.8.0") 
    }
}