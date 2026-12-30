#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
command -v flutter >/dev/null || { echo "Install Flutter stable and add it to PATH."; exit 1; }
if [[ ! -d android ]]; then
  temp="$(mktemp -d)"
  trap 'rm -rf "$temp"' EXIT
  flutter create --no-pub --platforms=android --org com.agritwin --project-name agritwin_ai_demo "$temp/agritwin_ai_demo"
  cp -R "$temp/agritwin_ai_demo/android" .
  cp "$temp/agritwin_ai_demo/.metadata" .
  python3 - <<'PY2'
from pathlib import Path
p=Path('android/app/src/main/AndroidManifest.xml')
p.write_text(p.read_text().replace('android:label="agritwin_ai_demo"','android:label="AgriTwin AI"'))
PY2
fi
cp -R android_branding/* android/app/src/main/res/
flutter pub get
echo "Setup completed. Next: flutter analyze; flutter test; flutter run"
