allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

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

// सर्व Android plugin subprojects (उदा. image_picker_android) ना compileSdk 36 वापरण्यास भाग पाडा.
// flutter_plugin_android_lifecycle ला SDK 35+ लागते, अन्यथा AAR metadata तपासणी अयशस्वी होते.
subprojects {
    afterEvaluate {
        extensions.findByName("android")?.let { android ->
            android.withGroovyBuilder {
                setProperty("compileSdk", 36)
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
