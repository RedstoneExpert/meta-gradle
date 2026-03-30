allprojects {
    plugins.withId("java") {

        val runtimeClasspath = configurations.named("runtimeClasspath")

        tasks.register<Copy>("copyDependencies") {
            from(runtimeClasspath.map { config ->
                config.filter { it.extension == "jar" }
            })
            into(layout.buildDirectory.dir("sLibs"))
        }

        tasks.withType<Jar>().configureEach {
            manifest {
                attributes["Class-Path"] = runtimeClasspath.get().files
                    .filter { it.extension == "jar" }
                    .joinToString(" ") { "/usr/share/javaSL/${it.name}" }
            }
        }
    }
}