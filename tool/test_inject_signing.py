import os, subprocess, sys, tempfile, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "inject_signing.py")

KTS = '''plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.rayangarden.rayan_garden"
    compileSdk = flutter.compileSdkVersion
    defaultConfig {
        applicationId = "com.rayangarden.rayan_garden"
        minSdk = flutter.minSdkVersion
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
'''

GROOVY = '''plugins {
    id "com.android.application"
    id "dev.flutter.flutter-gradle-plugin"
}

android {
    namespace "com.rayangarden.rayan_garden"
    defaultConfig {
        applicationId "com.rayangarden.rayan_garden"
    }

    buildTypes {
        release {
            signingConfig signingConfigs.debug
        }
    }
}
'''


def run(name, text):
    d = tempfile.mkdtemp()
    p = os.path.join(d, name)
    open(p, "w", encoding="utf-8").write(text)
    r = subprocess.run([sys.executable, "-I", SCRIPT, p], capture_output=True, text=True)
    return r, open(p, encoding="utf-8").read()


class T(unittest.TestCase):
    def test_kts_patched(self):
        r, out = run("build.gradle.kts", KTS)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(out.startswith("import java.io.FileInputStream"))
        self.assertIn('signingConfig = signingConfigs.getByName("release")', out)
        self.assertNotIn('getByName("debug")', out)
        self.assertIn('create("release")', out)
        self.assertLess(out.index("val keystoreProperties"), out.index("android {"))
        self.assertLess(out.index("signingConfigs {"), out.index("buildTypes {"))
        self.assertNotIn("password", out.lower().replace("keypassword", "").replace("storepassword", ""))

    def test_kts_idempotent(self):
        d = tempfile.mkdtemp(); p = os.path.join(d, "build.gradle.kts")
        open(p, "w").write(KTS)
        for _ in range(2):
            self.assertEqual(subprocess.run([sys.executable, "-I", SCRIPT, p]).returncode, 0)
        out = open(p).read()
        self.assertEqual(out.count('create("release")'), 1)
        self.assertEqual(out.count("val keystoreProperties ="), 1)

    def test_groovy_patched(self):
        r, out = run("build.gradle", GROOVY)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("signingConfig signingConfigs.release", out)
        self.assertNotIn("signingConfigs.debug", out)
        self.assertLess(out.index("def keystoreProperties"), out.index("android {"))

    def test_unexpected_template_fails_loudly(self):
        for name, text in (("build.gradle.kts", KTS.replace('signingConfig = signingConfigs.getByName("debug")', "")),
                           ("build.gradle", GROOVY.replace("buildTypes", "buildTypez"))):
            r, _ = run(name, text)
            self.assertNotEqual(r.returncode, 0)
            self.assertIn("inject_signing:", r.stderr)


if __name__ == "__main__":
    unittest.main()
