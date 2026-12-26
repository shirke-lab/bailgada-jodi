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
// सर्व Android plugin subprojects (उदा. image_picker_android) ना compileSdk 36 वापरण्यास भाग पाडा.
// flutter_plugin_android_lifecycle ला SDK 35+ लागते, अन्यथा AAR metadata तपासणी अयशस्वी होते.
// टीप: evaluationDependsOn च्या आधी असावे, अन्यथा 'project is already evaluated' त्रुटी येते.
subprojects {
    afterEvaluate {
        extensions.findByName("android")?.let { android ->
            android.withGroovyBuilder {
                setProperty("compileSdk", 36)
            }
        }
    }
}

// AGP 9 च्या lint मध्ये बग आहे (lintVitalAnalyzeRelease: NoSuchMethodError JavaDocParser).
// CI release APK बिल्डसाठी lint कार्ये बंद करा; याचा ॲपच्या कार्यक्षमतेवर परिणाम होत नाही.
subprojects {
    tasks.matching { it.name.startsWith("lint") }.configureEach {
        enabled = false
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
