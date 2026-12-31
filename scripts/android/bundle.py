"""Sprawdza wynik eksportu, w tym manifest odczytany przez bundletool."""
from pathlib import Path
import sys
from xml.etree import ElementTree as ET
from zipfile import ZipFile

ANDROID = "{http://schemas.android.com/apk/res/android}"
PACKAGE = "pl.shivetay.lockpicklords"


MAP_SCRIPTS = frozenset("""
    approaches audit catalog check_route contract_item door generator map_profiles market neighbors
    schedule single_visit sites threshold trial_visit trials validation valuables world
""".split())
MAP_DATA = ("data/maps/catalog.json", "data/maps/world.json")


def check_maps(files, prefix):
    required = {f"sim/maps/{name}.gdc" for name in MAP_SCRIPTS} | set(MAP_DATA)
    allowed = required | {f"sim/maps/{name}.gd.remap" for name in MAP_SCRIPTS}
    resources = {name[len(prefix):] for name in files if name.startswith(prefix)}
    for name in files:
        if "/sim/maps/" in name or "/data/maps/" in name:
            if not name.startswith(prefix) or name[len(prefix):] not in allowed:
                raise ValueError(name)
    if required - resources:
        raise ValueError(f"Brak zasobów map {sorted(required - resources)}")


def validate(root, files, code):
    if root.get("package") != PACKAGE or root.get(ANDROID + "versionCode") != str(code):
        raise ValueError("Niewłaściwy pakiet lub versionCode")
    if root.get(ANDROID + "versionName") != "0.1-test":
        raise ValueError("Nieoczekiwany versionName")
    sdk = root.find("uses-sdk")
    if sdk is None or sdk.get(ANDROID + "minSdkVersion") != "24" or sdk.get(ANDROID + "targetSdkVersion") != "35":
        raise ValueError("Oczekiwano minSdk 24 i targetSdk 35")
    app = root.find("application")
    if app is None or app.get(ANDROID + "debuggable", "false") != "false":
        raise ValueError("Wymagana aplikacja release")
    abis = {f.split("/")[2] for f in files if "/lib/" in f and f.endswith(".so")}
    if abis != {"arm64-v8a"} or "base/lib/arm64-v8a/libgodot_android.so" not in files:
        raise ValueError(f"Niewłaściwe biblioteki {abis}")
    for path in files:
        if any(part in path for part in ("/assets/tests/", "/assets/solver/", "/addons/ll_levels/",
                                         "/assets/debug_board/", "/data/localization/editor/")):
            raise ValueError(path)
    check_maps(files, "assetPackInstallTime/assets/")


def verify_resource(archive, resource, source):
    path = "assetPackInstallTime/assets/" + resource
    if archive.namelist().count(path) != 1 or archive.read(path) != source:
        raise ValueError(f"Brak lub zmiana pliku {path}")


if __name__ == "__main__":
    bundle, manifest, version = sys.argv[1:]
    with ZipFile(bundle) as archive:
        validate(ET.parse(manifest).getroot(), archive.namelist(), int(version))
        for resource in (*MAP_DATA, "data/castles/m0.json", "data/castles/m1.json", "data/castles/observations.json",
                         "assets/fonts/alegreya/OFL.txt", "assets/fonts/firasans/OFL.txt"):
            verify_resource(archive, resource, (Path("game") / resource).read_bytes())
    print(f"LL031 {PACKAGE} versionCode={version} ARM64 release OK")
