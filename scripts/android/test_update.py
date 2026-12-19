import hashlib
import json
from pathlib import Path
import shutil
import tempfile
import unittest

from check_update import PROFILE, advanced, planner, snapshot, version


def encode(value):
    return json.dumps(value, sort_keys=True, separators=(",", ":")).encode()


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def seal(path, value):
    path.write_bytes(encode(dict(value, sha256=digest(encode(value)))))


class UpdateTest(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name) / "after"
        self.identity = dict(profile_id="a" * 32, generation=1, rev=2)
        self.folder = self.root / "profiles" / self.identity["profile_id"]
        self.active = self.folder / "2"
        self.active.mkdir(parents=True)
        self.marker = self.root / "ready"
        self.write_profile(PROFILE)

    def write_profile(self, profile, draft=None):
        identity = self.identity
        self.marker.write_text(digest(encode([identity["profile_id"], 2, profile])))
        slot = dict(slot=0, status="live", generation=identity["generation"], profile_id=identity["profile_id"])
        seal(self.root / "index.json", dict(schema=2, slots=[slot]))
        files = {}
        for name in ("state", "visits", "ledger"):
            body = {"state": {"profile": profile, "draft": draft or {}},
                    "visits": {"phase": "draft"}, "ledger": {"seq": identity["rev"] - 1}}[name]
            raw = encode({**identity, name: body})
            (self.active / (name + ".json")).write_bytes(raw)
            files[name] = dict(size=len(raw), sha256=digest(raw))
        self.manifest = dict(identity, files=files, schema=2)
        seal(self.folder / "current.json", self.manifest)

    def test_incomplete_or_corrupt_active_revision(self):
        original = snapshot(self.root)
        for name in ("ledger", "visits", "state"):
            path = self.active / (name + ".json")
            raw = path.read_bytes()
            path.write_bytes(raw[:-1] + b" ")
            with self.assertRaises(ValueError):
                snapshot(self.root)
            path.unlink()
            with self.assertRaises(ValueError):
                snapshot(self.root)
            path.write_bytes(raw)
        self.assertEqual(snapshot(self.root), original)

    def test_manifest_size_and_required_parts(self):
        self.manifest["files"]["ledger"]["size"] += 1
        seal(self.folder / "current.json", self.manifest)
        with self.assertRaises(ValueError):
            snapshot(self.root)
        del self.manifest["files"]["ledger"]
        seal(self.folder / "current.json", self.manifest)
        with self.assertRaises(ValueError):
            snapshot(self.root)

    def test_missing_or_unrelated_boot_confirmation(self):
        self.marker.unlink()
        with self.assertRaises(ValueError):
            snapshot(self.root)
        self.marker.write_text("0" * 64)
        with self.assertRaises(ValueError):
            snapshot(self.root)

    def test_reset_progress_even_with_valid_checksums(self):
        self.write_profile(dict(PROFILE, gold=0, xp=0))
        with self.assertRaises(ValueError):
            snapshot(self.root)

    def test_expected_installed_versions_and_repeated_apk(self):
        for stage, expected in (("previous", 16), ("current", 17), ("internal", 18)):
            version(f"  versionCode={expected} minSdk=24", stage, 6)
            for wrong in ("", "versionCode=78", "versionCode=6", f"versionCode={expected - 1}", f"versionCode={expected + 1}"):
                with self.assertRaises(ValueError):
                    version(wrong, stage, 6)

    def test_planner_requires_new_draft_on_migrated_profile(self):
        before = self.root.parent / "before"
        shutil.copytree(self.root, before)
        with self.assertRaises(ValueError):
            planner(before, self.root)
        self.identity["rev"] = 3
        self.active = self.folder / "3"
        self.active.mkdir()
        for draft in ({}, {"entry": "west", "steps": [["take", "ledger"]]}):
            self.write_profile(PROFILE, draft)
            with self.assertRaises(ValueError):
                planner(before, self.root)
        draft = {"entry": "south", "steps": [["take", "ledger"]]}
        self.write_profile(PROFILE, draft)
        planner(before, self.root)
        self.identity["generation"] = 2
        self.write_profile(PROFILE, draft)
        with self.assertRaises(ValueError):
            planner(before, self.root)

    def test_wait_for_complete_new_manifest(self):
        before = self.folder / "current.json"
        current = self.root / "active.json"
        for raw in (b"", before.read_bytes()[:-1], before.read_bytes(), b'{"rev":3}'):
            current.write_bytes(raw)
            self.assertFalse(advanced(before, current))
        seal(current, dict(self.manifest, rev=3))
        self.assertTrue(advanced(before, current))
