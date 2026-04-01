import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationId = "com.guilhermetofino.laperfumestore.dev"
            resValue(type = "string", name = "app_name", value = "LPStore Dev")
        }
        create("homolog") {
            dimension = "flavor-type"
            applicationId = "com.guilhermetofino.laperfumestore.homolog"
            resValue(type = "string", name = "app_name", value = "LPStore Hml")
        }
        create("prod") {
            dimension = "flavor-type"
            applicationId = "com.guilhermetofino.laperfumestore"
            resValue(type = "string", name = "app_name", value = "LPStore")
        }
    }
}