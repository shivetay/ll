#!/usr/bin/env bash
cd "${RUNNER_TEMP:?}" || exit 1
set -euo pipefail
base=https://github.com/godotengine/godot/releases/download/4.6-stable
editor=Godot_v4.6-stable_linux.x86_64
templates=Godot_v4.6-stable_export_templates.tpz
curl -fsSL --retry 3 "$base/$editor.zip" -o editor.zip
curl -fsSL --retry 3 "$base/$templates" -o templates.tpz
sha512sum -c <<'CHECKSUMS'
0c1bc5e8dca8f892a9a5fd0628b742f399fbd520e5f0051ecac021c0aa4ea5a8f0d237c8ed6b767b2afda7f7a4b32001118f1b04a82e335a5e35b947a1217940  editor.zip
88bb7c3a98e9a1e43c98796c99ac8a4ac8a82a15d8c9b049fe478e8e6a43522067559400f799949c1a43ecb1702a8eb02aa7bed506babccf177f0cb509088d19  templates.tpz
CHECKSUMS
unzip -q editor.zip "$editor"
install -m 755 "$editor" "$RUNNER_TEMP/godot"
"$RUNNER_TEMP/godot" --version | grep -Fx '4.6.stable.official.89cea1439'
unzip -p templates.tpz templates/version.txt | grep -Fx '4.6.stable'
echo "$RUNNER_TEMP" >> "$GITHUB_PATH"
dest="$HOME/.local/share/godot/export_templates/4.6.stable"
mkdir -p "$dest"
files=(templates/android_debug.apk templates/android_release.apk)
if [[ ${1:-} == bundle ]]; then
  files+=(templates/android_source.zip)
  curl -fsSL --retry 3 https://github.com/google/bundletool/releases/download/1.18.3/bundletool-all-1.18.3.jar -o bundletool.jar
  echo 'a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29  bundletool.jar' | sha256sum -c -
fi
unzip -qj templates.tpz "${files[@]}" -d "$dest"
