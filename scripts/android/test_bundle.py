import configparser
import unittest
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile
from xml.etree import ElementTree as ET

from bundle import MAP_DATA, MAP_SCRIPTS, validate, verify_resource

PACKAGE = "pl.shivetay.lockpicklords"
MANIFEST = f"""<manifest xmlns:android="http://schemas.android.com/apk/res/android"
 package="{PACKAGE}" android:versionCode="8" android:versionName="0.1-test">
 <uses-sdk android:minSdkVersion="24" android:targetSdkVersion="35"/>
 <application/>
</manifest>"""
FILES = ["base/lib/arm64-v8a/libgodot_android.so"]
FILES.extend("assetPackInstallTime/assets/" + path for path in MAP_DATA)
FILES.extend(f"assetPackInstallTime/assets/sim/maps/{name}.gdc" for name in MAP_SCRIPTS)


class BundleTest(unittest.TestCase):
    def test_release_and_debug_are_isolated(self):
        presets = configparser.ConfigParser(interpolation=None)
        presets.read("game/export_presets.cfg")
        for i, suffix in enumerate([".debug", ""]):
            section = presets[f"preset.{i}.options"]
            self.assertEqual(section["package/unique_name"], f'"{PACKAGE}{suffix}"')
            self.assertEqual(section["gradle_build/export_format"], str(i))
            self.assertEqual(section.getboolean("gradle_build/use_gradle_build"), bool(i))
            self.assertEqual(section.getboolean("package/signed"), not i)
            self.assertEqual([k for k in section if k.startswith("architectures/") and section.getboolean(k)],
                             ["architectures/arm64-v8a"])
        debug, release = presets["preset.0"], presets["preset.1"]
        self.assertEqual(debug["include_filter"], '"debug_board/offers.json,' + release["include_filter"][1:])
        self.assertEqual(release["exclude_filter"], '"debug_board/*,' + debug["exclude_filter"][1:])
        self.assertNotIn("debug_board", release["include_filter"])
        self.assertNotIn("debug_board", debug["exclude_filter"])

    def test_release_manifest(self):
        validate(ET.fromstring(MANIFEST), FILES, 8)
        for before, after in [(PACKAGE, PACKAGE + ".debug"), ('"8"', '"7"'), ('"35"', '"34"'),
                              ('"24"', '"23"'), ('<application', '<application android:debuggable="true"')]:
            with self.subTest(after=after), self.assertRaises(ValueError):
                validate(ET.fromstring(MANIFEST.replace(before, after)), FILES, 8)

    def test_install_time_data_must_match_source(self):
        for value in (None, b"wrong", b"castle"):
            with ZipFile(BytesIO(), "w") as archive:
                if value:
                    archive.writestr("assetPackInstallTime/assets/data/m0.json", value)
                if value == b"castle":
                    verify_resource(archive, "data/m0.json", b"castle")
                else:
                    with self.assertRaises(ValueError):
                        verify_resource(archive, "data/m0.json", b"castle")

    def test_map_preview_is_absent_from_base_and_install_time_pack(self):
        for module in ("base", "assetPackInstallTime"):
            for resource in ("debug_board/panel.gdc", "debug_board/offers.json", "debug_board/pl.po",
                             "sim/maps/preview.gdc", "data/maps/preview.json",
                             "addons/ll_levels/maps/plan.gdc", "data/localization/editor/pl.po"):
                path = f"{module}/assets/{resource}"
                with self.subTest(path=path), self.assertRaises(ValueError) as error:
                    validate(ET.fromstring(MANIFEST), FILES + [path], 8)
                self.assertEqual(str(error.exception), path)

    def test_map_scripts_match_runtime_sources(self):
        maps = Path(__file__).resolve().parents[2] / "game/sim/maps"
        self.assertEqual(MAP_SCRIPTS, {script.stem for script in maps.glob("*.gd")})

    def test_player_maps_require_complete_runtime_in_install_time_pack(self):
        for suffix in ("sim/maps/generator.gdc", "data/maps/catalog.json", "sim/maps/map_profiles.gdc",
                       "sim/maps/contract_item.gdc", "sim/maps/valuables.gdc"):
            with self.subTest(suffix=suffix), self.assertRaises(ValueError):
                validate(ET.fromstring(MANIFEST), [p for p in FILES if not p.endswith(suffix)], 8)
            with self.assertRaises(ValueError):
                validate(ET.fromstring(MANIFEST), FILES + ["base/assets/" + suffix], 8)

    def test_native_libraries_and_exclusions(self):
        for files in ([], FILES + ["base/lib/x86_64/libgodot_android.so"],
                      FILES + ["assetPackInstallTime/assets/tests/golden/plans.json"],
                      FILES + ["base/assets/solver/search.gdc"]):
            with self.assertRaises(ValueError):
                validate(ET.fromstring(MANIFEST), files, 8)


if __name__ == "__main__":
    unittest.main()
