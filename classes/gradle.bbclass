GRADLE_CACHE_DIR ?= "${DL_DIR}/gradle-cache"
DEPENDS:append = " openjdk-21-jdk-native"

GRADLE_INIT_SCRIPT_NAME = "yocto-deps.init.gradle.kts"

SL_MERGE_DEST = "${datadir}/javaSL"

FILESEXTRAPATHS:prepend := "${GRADLE_LAYER_DIR}/files:"

SRC_URI:append = " file://${GRADLE_INIT_SCRIPT_NAME}"

gradle_do_sync() {
    export JAVA_HOME="${STAGING_LIBDIR_NATIVE}/jvm/openjdk-21-jdk-native"
    export GRADLE_USER_HOME="${GRADLE_CACHE_DIR}"

    if [ -f "${S}/gradlew" ]; then
        chmod +x ${S}/gradlew

        cd ${S}

        mv ${S}/src ${S}/srcTempDest

        mkdir -p ${S}/src/main/kotlin

        echo "class Dummy" > ${S}/src/main/kotlin/Dummy.kt

        ${S}/gradlew --no-daemon -I ${UNPACKDIR}/${GRADLE_INIT_SCRIPT_NAME} copyDependencies jar

        rm -rf ${S}/src

        mv ${S}/srcTempDest ${S}/src
    fi
}

gradle_do_compile() {
    export JAVA_HOME="${STAGING_LIBDIR_NATIVE}/jvm/openjdk-21-jdk-native"
    export GRADLE_USER_HOME="${GRADLE_CACHE_DIR}"

    if [ -f "${S}/gradlew" ]; then
        chmod +x ${S}/gradlew

        cd ${S}

        ${S}/gradlew --no-daemon --offline -I ${UNPACKDIR}/${GRADLE_INIT_SCRIPT_NAME} jar
    fi
}

do_install:append() {
    install -d ${D}${SL_MERGE_DEST}/${PN}

    cp -r ${S}/build/sLibs/* ${D}${SL_MERGE_DEST}/${PN}/
}

pkg_postinst:${PN}() {
    if [ -n "$D" ]; then
        DEST_DIR="$D${SL_MERGE_DEST}"
        SRC_DIR="$D${SL_MERGE_DEST}/${PN}"
    else
        DEST_DIR="${SL_MERGE_DEST}"
        SRC_DIR="${SL_MERGE_DEST}/${PN}"
    fi

    if [ -d "$SRC_DIR" ]; then
        cp -rn "$SRC_DIR"/* "$DEST_DIR"/

        rm -rf "$SRC_DIR"
    fi
}

FILES:${PN} += "${SL_MERGE_DEST}"

addtask do_sync after do_patch do_prepare_recipe_sysroot before do_configure

do_sync[network] = "1"
do_compile[network] = "1"

EXPORT_FUNCTIONS do_sync do_compile