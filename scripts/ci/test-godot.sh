#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
python3 scripts/ci/map_catalog.py
work=$(mktemp -d)
cleanup() {
  if [[ -n "${catalog_pid:-}" ]]; then
    kill "$catalog_pid" 2>/dev/null || true
    wait "$catalog_pid" 2>/dev/null || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT

# GUT 9.6.1 (MIT). Dodatek i skrypty testowe są widoczne tylko w kopii.
revision=c80954f47bed74a0a2c471d472c0389f98e0a8f6
archive="${GUT_ZIP:-$work/gut.zip}"
if [[ -z "${GUT_ZIP:-}" ]]; then
  curl -fsSL --retry 3 "https://codeload.github.com/bitwes/Gut/zip/$revision" -o "$archive"
fi
echo "343ba244e66e110273f4f6ca5343c16858eae19c0e35e9b45d404cf3385eba81  $archive" | shasum -a 256 -c -
unzip -q "$archive" "Gut-$revision/addons/gut/*" -d "$work"
project="$work/Gut-$revision"
rsync -a --exclude='/.godot/' --exclude='/addons/gut/' --exclude='/tests/gut/.gdignore' \
  --exclude='/export_credentials.cfg' --exclude='/android/build/' game/ "$project/"

# Boot nie może zmienić lokalnego profilu gracza.
export HOME="$work/home"
export XDG_DATA_HOME="$HOME/.local/share" XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
mkdir -p "$HOME"

check_godot() {
  "${GODOT:-godot}" --headless --path "$project" "$@" 2>&1 | tee "$work/godot.log"
  if grep -qE 'SCRIPT ERROR|ERROR:' "$work/godot.log"; then
    exit 1
  fi
}
check_godot --editor --quit
# Generator tylko czyta zaimportowane zasoby. Nie współdzieli logu ani profilu GUT.
"${GODOT:-godot}" --headless --path "$project" --log-file "$work/catalog-engine.log" \
  --script res://solver/player_catalog.gd > "$work/player-catalog.log" 2>&1 &
catalog_pid=$!
python3 -B -m unittest discover -s scripts/ci -p 'test_golden*.py'
python3 scripts/ci/golden.py --project "$project"
check_godot --quit-after 2
check_godot --script res://solver/trial_boards.gd
check_godot --script res://tests/foundation.gd --quit-after 120
grep -Fx 'Foundation failures: 0' "$work/godot.log"
check_godot -s res://addons/gut/gut_cmdln.gd -gdir=res://tests/gut \
  -ginclude_subdirs -gexit -gjunit_xml_file="$work/gut.xml"
python3 - "$work/gut.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

report = ET.parse(sys.argv[1])
expected = {str(p.relative_to("game")) for p in Path("game/tests/gut").rglob("test_*.gd")}
passed = {s.get("name") for s in report.findall("testsuite") if s.find("testcase") is not None}
if not expected or expected - passed:
    sys.exit(f"Brak wyników GUT: {sorted(expected - passed)}")
for case in report.iter("testcase"):
    if case.get("status") != "pass":
        sys.exit(f"Nieudany lub pominięty test: {case.get('name')}")
print(f"GUT: {len(passed)} zestawów, {len(report.findall('.//testcase'))} testów")
PY

result=0
wait "$catalog_pid" || result=$?
catalog_pid=
cat "$work/player-catalog.log"
if [[ $result != 0 ]] || grep -qE 'SCRIPT ERROR|ERROR:' "$work/player-catalog.log"; then
  exit 1
fi
