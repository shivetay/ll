import copy
import subprocess
from pathlib import Path
from textwrap import dedent
from io import BytesIO
from zipfile import ZipFile
import unittest

from internal import approve, check_features, codes, manifest, verify_payload


class InternalRelease(unittest.TestCase):
    def setUp(self):
        self.sha = "a" * 40
        self.run = dict(id=45, head_branch="main", head_sha=self.sha, run_number=6, run_attempt=1,
                        conclusion="success", event="workflow_dispatch", path=".github/workflows/android-bundle.yml")
        self.branch = dict(protected=True, commit=dict(sha=self.sha))

    def test_dispatch_guard_rejects_untrusted_inputs_before_checkout(self):
        workflow = Path(".github/workflows/android-internal.yml").read_text()
        guard = dedent(workflow.split("        run: |\n", 1)[1].split("      - uses:", 1)[0])
        env = dict(GITHUB_REF="refs/heads/main", REF_PROTECTED="true", OWNER="alice",
                   GITHUB_ACTOR="alice", GITHUB_TRIGGERING_ACTOR="alice", GITHUB_RUN_ATTEMPT="1",
                   REQUESTED_ID="45", EXPECTED_SHA256="f" * 64)
        self.assertEqual(subprocess.run(["bash", "-c", guard], env=env).returncode, 0)
        for key, wrong in dict(GITHUB_REF="refs/heads/pr", REF_PROTECTED="false",
                               GITHUB_ACTOR="bob", GITHUB_TRIGGERING_ACTOR="bob",
                               GITHUB_RUN_ATTEMPT="2", REQUESTED_ID="-45", EXPECTED_SHA256="f").items():
            with self.subTest(key=key):
                result = subprocess.run(["bash", "-c", guard], env={**env, key: wrong})
                self.assertNotEqual(result.returncode, 0)

    def test_one_sequence_and_consumed_reservations(self):
        self.assertEqual(codes(6), (16, 17, 18))
        self.assertEqual(codes(8), (22, 23, 24))
        self.assertEqual(codes(700000000)[2], 2100000000)
        for run, attempt in [(0, 1), (-1, 1), (6, 2), (700000001, 1)]:
            with self.assertRaises(ValueError):
                codes(run, attempt)

    def test_no_diagnostic_feature_in_candidate(self):
        for value in (b"ECFG", b"ECFG ll031_probe", b"bad"):
            with ZipFile(BytesIO(), "w") as archive:
                archive.writestr("assetPackInstallTime/assets/project.binary", value)
                if value == b"ECFG":
                    check_features(archive, False)
                else:
                    with self.assertRaises(ValueError):
                        check_features(archive, False)

    def test_only_latest_successful_manual_main(self):
        approve(self.run, self.branch, 45, self.sha)
        for change in (dict(head_branch="dev"), dict(head_sha="b" * 40), dict(run_attempt=2),
                       dict(event="pull_request"), dict(conclusion="failure"), dict(id=44),
                       dict(path=".github/workflows/android-debug.yml")):
            with self.subTest(change=change), self.assertRaises(ValueError):
                approve({**self.run, **change}, self.branch, 45, self.sha)
        with self.assertRaises(ValueError):
            approve(self.run, dict(self.branch, protected=False), 45, self.sha)
        with self.assertRaises(ValueError):
            approve(self.run, self.branch, 45, "b" * 40)

    def test_modified_bytes_or_metadata_cannot_pass(self):
        data = b"abc"
        digest = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        original = manifest(self.run, digest, "c" * 64)
        verify_payload(self.run, original, data, digest, "c" * 64)
        self.assertEqual(original["simulated_track"], {
            "track": "internal", "releases": [{"versionCodes": ["18"], "status": "completed"}]})
        self.assertIs(original["published"], False)
        for key, value in (("track", "production"), ("version_code", 17), ("git_commit", "f" * 40),
                           ("run_id", 47), ("aab_sha256", "1" * 64), ("dry_run", False),
                           ("simulated_track", {"track": "production"}), ("published", 0)):
            altered = copy.deepcopy(original)
            altered[key] = value
            with self.subTest(key=key), self.assertRaises(ValueError):
                verify_payload(self.run, altered, data, digest, "c" * 64)
        for blob, wanted, cert in ((b"abcd", digest, "c" * 64), (data, "1" * 64, "c" * 64),
                                   (data, digest, "b" * 64)):
            with self.assertRaises(ValueError):
                verify_payload(self.run, original, blob, wanted, cert)
