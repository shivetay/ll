#!/usr/bin/env bash
# Uruchamiaj wyłącznie na świeżym emulatorze CI.
set -euo pipefail
export ANDROID_SERIAL=emulator-5554
package=pl.shivetay.lockpicklords
image='system-images;android-35;google_apis;x86_64'
tools="$ANDROID_HOME/cmdline-tools/latest/bin"
"$tools/sdkmanager" "platform-tools" "emulator" "$image"
export PATH="$ANDROID_HOME/platform-tools:$PATH"
adb version
adb start-server
echo no | "$tools/avdmanager" create avd --name ll031 --package "$image" --device pixel_4
sudo setfacl -m "u:$(id -un):rw" /dev/kvm
"$ANDROID_HOME/emulator/emulator" -avd ll031 -port 5554 -no-window -no-snapshot \
  -no-audio -no-boot-anim -gpu swiftshader_indirect -cores 2 > "$RUNNER_TEMP/emulator.log" 2>&1 &
emulator_pid=$!
trap 'kill "$emulator_pid" 2>/dev/null || true' EXIT
timeout 180 adb wait-for-device || { tail -60 "$RUNNER_TEMP/emulator.log"; exit 1; }
for i in {1..120}; do
  if [[ $(adb shell getprop sys.boot_completed) == 1 ]]; then break; fi
  sleep 2
done
test "$(adb shell getprop sys.boot_completed)" = 1
adb shell getprop ro.product.cpu.abilist | grep -F arm64-v8a
adb root
timeout 60 adb wait-for-device
test "$(adb shell id -u)" = 0
adb shell input keyevent 82

launch() {
  adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p "$package"
  for i in {1..60}; do
    if adb shell "test -f /data/data/$package/files/save/v2/index.json"; then break; fi
    sleep 1
  done
  sleep 10
  if ! adb shell pidof "$package" || ! adb shell "test -f /data/data/$package/files/save/v2/index.json"; then
    adb logcat -d -s godot AndroidRuntime libc
    return 1
  fi
  adb shell am force-stop "$package"
}
snapshot() {
  adb shell "cd /data/data/$package/files/save/v2 && sha256sum index.json profiles/*/current.json profiles/*/*/state.json" > "$1"
  grep -F '/state.json' "$1"
}
adb install "$RUNNER_TEMP/previous.apk"
launch
snapshot "$RUNNER_TEMP/before"
adb install -r "$RUNNER_TEMP/current.apk"
adb shell dumpsys package "$package" > "$RUNNER_TEMP/package.txt"
grep -F "versionCode=$((GITHUB_RUN_NUMBER * 2)) " "$RUNNER_TEMP/package.txt"
launch
snapshot "$RUNNER_TEMP/after"
diff -u "$RUNNER_TEMP/before" "$RUNNER_TEMP/after"
echo 'LL031 retained slot, manifest and profile after update'
