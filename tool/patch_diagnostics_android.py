#!/usr/bin/env python3
"""Apply diagnostics-only Android identity changes to a generated Flutter project."""
import re
import sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
manifest = root / "android/app/src/main/AndroidManifest.xml"
if not manifest.exists():
    raise SystemExit(f"AndroidManifest.xml not found: {manifest}")

xml = manifest.read_text(encoding="utf-8")
xml = re.sub(r'android:label="[^"]*"', 'android:label="Rayan Garden Diagnostics"', xml, count=1)
manifest.write_text(xml, encoding="utf-8")

for name in ("android/app/build.gradle", "android/app/build.gradle.kts"):
    gradle = root / name
    if not gradle.exists():
        continue
    text = gradle.read_text(encoding="utf-8")
    text = re.sub(
        r'(applicationId\s*["\'])com\.rayangarden\.rayan_garden(["\'])',
        r'\1com.rayangarden.rayan_garden_diagnostics\2',
        text,
        count=1,
    )
    gradle.write_text(text, encoding="utf-8")
    print(f"Diagnostics application ID patched: {gradle}")
    break
else:
    raise SystemExit("Android app Gradle file not found")

print(f"Diagnostics manifest patched: {manifest}")
