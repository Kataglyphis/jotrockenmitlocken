allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// The image's SDK parts, for the plugins too; it must stay above evaluationDependsOn (docs/architecture.md, "Platform folders and Android").
apply(from = "../third_party/ANTfrastructure/shared/native/android/image-sdk.gradle")

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
