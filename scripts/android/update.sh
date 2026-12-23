#!/usr/bin/env bash
# Uruchamiaj wyłącznie na świeżym emulatorze CI.
set -euo pipefail
export ANDROID_SERIAL=emulator-5554
export ANDROID_USER_HOME="$HOME/.android"
export ANDROID_EMULATOR_HOME="$ANDROID_USER_HOME"
export ANDROID_AVD_HOME="$ANDROID_USER_HOME/avd"
mkdir -p "$ANDROID_AVD_HOME"
package=pl.shivetay.lockpicklords
image='system-images;android-35;google_apis;x86_64'
tools="$ANDROID_HOME/cmdline-tools/latest/bin"
"$tools/sdkmanager" "platform-tools" "emulator" "$image"
export PATH="$ANDROID_HOME/platform-tools:$PATH"
adb version
adb start-server
echo no | "$tools/avdmanager" create avd --name ll031 --package "$image" --device pixel_4
emulator="$ANDROID_HOME/emulator/emulator"
"$emulator" -list-avds | grep -Fx ll031
sudo setfacl -m "u:$(id -un):rw" /dev/kvm
# SwiftShader przekracza limit uniformów przy kompilacji CanvasShaderGLES3.
export LIBGL_ALWAYS_SOFTWARE=1
"$emulator" -avd ll031 -port 5554 -no-window -no-snapshot \
  -no-audio -no-boot-anim -gpu host -cores 2 > "$RUNNER_TEMP/emulator.log" 2>&1 &
emulator_pid=$!
trap 'kill "$emulator_pid" 2>/dev/null || true' EXIT
for i in {1..90}; do
  if ! kill -0 "$emulator_pid" 2>/dev/null; then tail -60 "$RUNNER_TEMP/emulator.log"; exit 1; fi
  if [[ $(adb get-state 2>/dev/null) == device ]]; then break; fi
  sleep 2
done
timeout 10 adb wait-for-device || { tail -60 "$RUNNER_TEMP/emulator.log"; exit 1; }
for i in {1..120}; do
  if [[ $(adb shell getprop sys.boot_completed) == 1 ]]; then break; fi
  sleep 2
done
test "$(adb shell getprop sys.boot_completed)" = 1
adb shell getprop ro.product.cpu.abilist | grep -F arm64-v8a
# Podczas restartu adbd emulator potrafi zamknąć połączenie przed odpowiedzią.
for i in {1..5}; do
  timeout 15 adb root || echo "LL032 adb root reconnect $i"
  sleep 2
  if timeout 15 adb wait-for-device && [[ $(adb shell id -u) == 0 ]]; then break; fi
done
test "$(adb shell id -u)" = 0
adb shell wm size 720x1520
adb shell wm density 280
adb shell input keyevent 82
adb shell settings put secure immersive_mode_confirmations confirmed

data="/data/data/$package"
marker="$data/files/ll031.ready"
check=scripts/android/check_update.py
work=$(mktemp -d "$RUNNER_TEMP/ll031-update.XXXXXXXX")

# Zwykła migracja v1 do v2 przy pierwszym uruchomieniu. Nigdy nie zastępuj zapisu.
adb install "$RUNNER_TEMP/previous.apk"
uid=$(adb shell stat -c %u "$data")
[[ "$uid" =~ ^[0-9]+$ && "$uid" -ge 10000 ]]
adb shell "test ! -e $data/files/save && mkdir -p $data/files/save"
python3 "$check" seed > "$work/slot_0.json"
adb push "$work/slot_0.json" "$data/files/save/slot_0.json"
adb shell "chown $uid:$uid $data/files $data/files/save $data/files/save/slot_0.json && restorecon -R $data/files"

launch() {
  local stage=$1
  adb shell dumpsys package "$package" | python3 "$check" version "$stage" "$GITHUB_RUN_NUMBER"
  # Potwierdzenie musi pochodzić z tego uruchomienia.
  adb shell "test ! -e $marker"
  adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p "$package"
  for i in {1..60}; do
    if adb shell "test -s $marker"; then break; fi
    sleep 1
  done
  sleep 10
  if ! adb shell pidof "$package" || ! adb shell "test -s $marker"; then
    adb logcat -d -s godot AndroidRuntime libc
    return 1
  fi
  adb shell am force-stop "$package"
  adb pull "$data/files/save/v2" "$work/$stage"
  adb pull "$marker" "$work/$stage/ready"
  python3 "$check" snapshot "$work/$stage" | tee "$work/$stage.json"
  adb shell "rm $marker"
  echo "LL031 $stage ProfileService OK, 127 gold / 54 XP"
}

launch previous
adb install -r "$RUNNER_TEMP/current.apk"
launch current
diff -u "$work/previous.json" "$work/current.json"
echo 'LL031 retained slot, manifest, state, visits and ledger after update'

# Kandydat LL-032 nie ma aktywnego trybu ll031_probe.
adb install -r "$RUNNER_TEMP/internal.apk"
adb shell dumpsys package "$package" | python3 "$check" version internal "$GITHUB_RUN_NUMBER"
adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p "$package"
sleep 10
adb shell pidof "$package"
adb shell "test ! -e $marker"
adb pull "$data/files/save/v2" "$work/internal"
python3 "$check" retained "$work/internal" "$work/current.json"

capture_failure() {
  timeout 15 adb wait-for-device || return 0
  adb exec-out screencap -p > "$RUNNER_TEMP/ll032-screen.png" || true
  adb logcat -d -s godot AndroidRuntime | tail -30 || true
}
trap capture_failure ERR
# Pixel 4 w poziomie. Otwórz planer i zmień wejście z zachodniego na południowe.
button=""
for i in {1..15}; do
  if ! target=$(adb exec-out screencap | python3 -B scripts/android/screen.py); then
    timeout 15 adb wait-for-device
    continue
  fi
  read -r button x y <<< "$target"
  # Okno ANR launchera na API 35 przechwytuje dotyk nad uruchomioną grą.
  if [[ "$button" == plan && ( "$i" == 3 || "$i" == 8 ) ]]; then
    ui=/data/local/tmp/ll032-$i.xml
    if timeout 12 adb shell uiautomator dump "$ui" &&
       wait_xy=$(adb exec-out cat "$ui" | python3 -B scripts/android/screen.py --launcher) &&
       [[ -n "$wait_xy" ]]; then
      read -r wx wy <<< "$wait_xy"
      echo "LL032 Pixel Launcher ANR: Wait"
      adb shell input tap "$wx" "$wy"
      sleep 2
      continue
    fi
  fi
  echo "LL032 tap $target"
  adb shell input tap "$x" "$y"
  if [[ "$button" == entry ]]; then break; fi
  sleep 4
done
test "$button" = entry

# Na wolnym emulatorze dwie sekundy gry mogą potrwać dłużej.
profile=$(basename "$work/internal/profiles/"*)
current="$data/files/save/v2/profiles/$profile/current.json"
wait_for_autosave() {
  local i
  for i in {1..45}; do
    sleep 1
    if ! adb exec-out cat "$current" > "$work/active.json"; then
      timeout 15 adb wait-for-device || return 1
      continue
    fi
    if python3 -B "$check" advanced "$work/internal/profiles/$profile/current.json" "$work/active.json"; then
      return 0
    fi
  done
  echo "LL032 planner autosave timed out" >&2
  return 1
}
wait_for_autosave
adb shell pidof "$package"
adb shell "test ! -e $marker"
adb shell am force-stop "$package"
adb pull "$data/files/save/v2" "$work/planner"
python3 "$check" planner "$work/internal" "$work/planner"
