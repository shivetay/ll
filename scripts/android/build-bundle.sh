#!/usr/bin/env bash
# Wyłącznie próbka CI. Klucz żyje przez jeden przebieg dla trzech kolejnych wersji.
set -euo pipefail
umask 077
reservation=$(python3 -B scripts/android/internal.py reserve)
read -r previous current internal <<< "$reservation"
echo "LL032 reserved $reservation"
echo "current=$current" >> "$GITHUB_OUTPUT"
tmp=$(mktemp -d "$RUNNER_TEMP/ll031.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
export LL_PASSWORD
LL_PASSWORD=$(openssl rand -hex 24)
printf '%s' "$LL_PASSWORD" > "$tmp/password"
key="$tmp/check.p12"
keytool -genkeypair -noprompt -storetype PKCS12 -keystore "$key" -storepass:env LL_PASSWORD \
  -alias check -keyalg RSA -keysize 3072 -validity 365 -dname "CN=Lockpick Lords CI Test Only"
keytool -exportcert -alias check -keystore "$key" -storepass:env LL_PASSWORD -file "$tmp/cert.der"
sha256sum "$tmp/cert.der"

mkdir -p "$HOME/.config/godot" build
cat > "$HOME/.config/godot/editor_settings-4.6.tres" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
SETTINGS

check_godot() {
  godot --headless --path game "$@" 2>&1 | tee "$tmp/editor.log"
  if grep -E 'SCRIPT ERROR|ERROR:' "$tmp/editor.log"; then exit 1; fi
}
bundletool() {
  java -jar "$RUNNER_TEMP/bundletool.jar" "$@"
}
check_godot --editor --quit
check_godot --quit-after 2
# Tylko kontrolne AAB potwierdzają wczytanie profilu na emulatorze.
sed -i '/^\[preset\.1\]$/,/^\[preset\.1\.options\]$/s/^custom_features=""$/custom_features="ll031_probe"/' game/export_presets.cfg
grep -Fx 'custom_features="ll031_probe"' game/export_presets.cfg
install_args=(--install-android-build-template)
for stage in previous current internal; do
  code=${!stage}
  if [[ "$stage" == internal ]]; then
    sed -i 's/^custom_features="ll031_probe"$/custom_features=""/' game/export_presets.cfg
  fi
  sed -i "/^\[preset.1.options\]/,\$s/^version\/code=.*/version\/code=$code/" game/export_presets.cfg
  aab="$tmp/$stage.aab"
  check_godot "${install_args[@]}" --export-release "Android Release" "$aab"
  install_args=()
  jarsigner -keystore "$key" -storepass:env LL_PASSWORD "$aab" check
  jarsigner -verify -strict -keystore "$key" -storepass:env LL_PASSWORD "$aab" check
  bundletool validate --bundle="$aab"
  bundletool dump manifest --bundle="$aab" --module=base > "$tmp/manifest.xml"
  python3 scripts/android/bundle.py "$aab" "$tmp/manifest.xml" "$code"
  if [[ "$stage" == internal ]]; then
    mkdir build/internal
    cp "$aab" build/internal/Lockpick-Lords-internal.aab
    python3 -B scripts/android/internal.py create build/internal "$(sha256sum "$tmp/cert.der" | cut -d' ' -f1)"
  fi
  bundletool build-apks --bundle="$aab" --output="$tmp/$stage.apks" --mode=universal \
    --ks="$key" --ks-key-alias=check --ks-pass="file:$tmp/password" --key-pass="file:$tmp/password"
  unzip -p "$tmp/$stage.apks" universal.apk > "$RUNNER_TEMP/$stage.apk"
  "$ANDROID_HOME/build-tools/35.0.1/apksigner" verify --print-certs "$RUNNER_TEMP/$stage.apk" |
    grep -F "Signer #1 certificate SHA-256 digest: $(sha256sum "$tmp/cert.der" | cut -d' ' -f1)"
done

cd build
cp "$tmp/current.aab" Lockpick-Lords-test.aab
sha256sum Lockpick-Lords-test.aab | tee Lockpick-Lords-test.aab.sha256
