allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val tempPath = System.getenv("TEMP") ?: "C:/temp"
val newBuildDir = objects.directoryProperty().fileValue(java.io.File(tempPath, "career_browser_build")).get()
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
