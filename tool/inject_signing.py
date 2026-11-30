#!/usr/bin/env python3
"""Wire a permanent release signing config into a Flutter-generated android/app/build.gradle(.kts).

Usage: inject_signing.py <path to build.gradle.kts | build.gradle>

The signing values are NOT in this file or in the build script: Gradle reads them from
android/key.properties (written by the CI workflow from GitHub Secrets, never committed).
The script is strict on purpose: if the file does not look like the expected Flutter template
it exits with an error instead of silently leaving the debug key in place.
"""
import re
import sys

KTS_HEADER = """import java.io.FileInputStream
import java.util.Properties

"""
KTS_PROPS = """val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

"""
KTS_SIGNING = """    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

"""
GROOVY_PROPS = """def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.withInputStream { keystoreProperties.load(it) }
}

"""
GROOVY_SIGNING = """    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
        }
    }

"""


def fail(msg):
    sys.stderr.write("inject_signing: " + msg + "\n")
    sys.exit(1)


def once(pattern, text, what):
    found = re.findall(pattern, text, flags=re.M)
    if len(found) != 1:
        fail("expected exactly one %s, found %d" % (what, len(found)))


def patch_kts(s):
    if "signingConfigs.getByName(\"release\")" in s and 'create("release")' in s:
        return s  # already patched
    once(r"^android\s*\{", s, "'android {' block")
    once(r"^\s*buildTypes\s*\{", s, "'buildTypes {' block")
    once(r"signingConfig\s*=\s*signingConfigs\.getByName\(\"debug\"\)", s, "debug signingConfig line")
    s = re.sub(r"(^android\s*\{)", lambda m: KTS_PROPS + m.group(1), s, count=1, flags=re.M)
    s = re.sub(r"(^\s*buildTypes\s*\{)", lambda m: KTS_SIGNING + m.group(1), s, count=1, flags=re.M)
    s = re.sub(r"signingConfig\s*=\s*signingConfigs\.getByName\(\"debug\"\)",
               'signingConfig = signingConfigs.getByName("release")', s, count=1)
    if not s.startswith("import java.io.FileInputStream"):
        s = KTS_HEADER + s
    return s


def patch_groovy(s):
    if "signingConfig signingConfigs.release" in s:
        return s
    once(r"^android\s*\{", s, "'android {' block")
    once(r"^\s*buildTypes\s*\{", s, "'buildTypes {' block")
    once(r"signingConfig\s+signingConfigs\.debug", s, "debug signingConfig line")
    s = re.sub(r"(^android\s*\{)", lambda m: GROOVY_PROPS + m.group(1), s, count=1, flags=re.M)
    s = re.sub(r"(^\s*buildTypes\s*\{)", lambda m: GROOVY_SIGNING + m.group(1), s, count=1, flags=re.M)
    s = re.sub(r"signingConfig\s+signingConfigs\.debug", "signingConfig signingConfigs.release", s, count=1)
    return s


def main(argv):
    if len(argv) != 2:
        fail("usage: inject_signing.py <build.gradle.kts|build.gradle>")
    path = argv[1]
    with open(path, encoding="utf-8") as f:
        src = f.read()
    out = patch_kts(src) if path.endswith(".kts") else patch_groovy(src)
    with open(path, "w", encoding="utf-8") as f:
        f.write(out)
    print("inject_signing: release signing wired into", path)


if __name__ == "__main__":
    main(sys.argv)
