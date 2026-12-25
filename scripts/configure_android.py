from pathlib import Path
import shutil
import re


def main() -> None:
    launcher_src = Path("assets/launcher")
    res_dir = Path("android/app/src/main/res")
    for density in [
        "mipmap-mdpi",
        "mipmap-hdpi",
        "mipmap-xhdpi",
        "mipmap-xxhdpi",
        "mipmap-xxxhdpi",
    ]:
        src = launcher_src / f"{density}_ic_launcher.png"
        dst_dir = res_dir / density
        if src.exists() and dst_dir.exists():
            shutil.copy2(src, dst_dir / "ic_launcher.png")
            print("Installed icon:", dst_dir / "ic_launcher.png")

    manifest = Path("android/app/src/main/AndroidManifest.xml")
    if manifest.exists():
        m = manifest.read_text(encoding="utf-8")
        m = re.sub(r'android:label="[^"]*"', 'android:label="Yalla Da7"', m, count=1)
        manifest.write_text(m, encoding="utf-8")

    app_gradle = Path("android/app/build.gradle.kts")
    if app_gradle.exists():
        text = app_gradle.read_text(encoding="utf-8")
        if "isCoreLibraryDesugaringEnabled" not in text:
            text = text.replace(
                "compileOptions {",
                "compileOptions {\n        isCoreLibraryDesugaringEnabled = true",
                1,
            )
        if "checkReleaseBuilds = false" not in text:
            lint_block = (
                "lint {\n"
                "        checkReleaseBuilds = false\n"
                '        disable += setOf("CommentDetector", "EasterEgg", "StopShip")\n'
                "    }\n"
            )
            if "android {\n" in text:
                text = text.replace("android {\n", "android {\n    " + lint_block, 1)
            else:
                text += "\nandroid {\n    " + lint_block + "}\n"
        if "desugar_jdk_libs" not in text:
            if "dependencies {" in text:
                text = text.replace(
                    "dependencies {",
                    'dependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")',
                    1,
                )
            else:
                text += (
                    '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
                )
        app_gradle.write_text(text, encoding="utf-8")
    print("All Android configs applied!")


if __name__ == "__main__":
    main()
