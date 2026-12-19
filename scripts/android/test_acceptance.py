import hashlib
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

import internal
from test_bundle import FILES, MANIFEST, PACKAGE


class CandidateTest(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.run = dict(id=45, head_branch="main", event="workflow_dispatch", head_sha="a" * 40,
                        path=internal.WORKFLOW, run_number=8, run_attempt=1, conclusion="success")
        self.branch = dict(protected=True, commit=dict(sha=self.run["head_sha"]))
        env = patch.dict(os.environ, GITHUB_REPOSITORY="shivetay/ll", REQUESTED_ID="45",
                         GITHUB_SHA=self.run["head_sha"], RUNNER_TEMP=work.name,
                         GITHUB_STEP_SUMMARY=str(self.root / "summary"))
        env.start()
        self.addCleanup(env.stop)
        self.xml = MANIFEST.replace('"8"', '"24"')
        self.cert = "c" * 64
        self.prepare(FILES)

    def prepare(self, files):
        path = self.root / internal.AAB
        with ZipFile(path, "w") as archive:
            archive.writestr("assetPackInstallTime/assets/project.binary", b"ECFG")
            for name in files:
                archive.writestr(name, b"lib")
        self.digest = hashlib.sha256(path.read_bytes()).hexdigest()
        (self.root / (internal.AAB + ".sha256")).write_text(f"{self.digest}  {internal.AAB}\n")
        metadata = internal.manifest(self.run, self.digest, self.cert)
        (self.root / "manifest.json").write_text(json.dumps(metadata))

    @patch("subprocess.run")
    def test_relabelled_aab_with_consistent_sidecars(self, java):
        for xml in (self.xml.replace('"24" android:versionName', '"21" android:versionName'),
                    self.xml.replace(PACKAGE, PACKAGE + ".debug"), self.xml.replace("0.1-test", "0.2")):
            with self.subTest(xml=xml), patch("subprocess.check_output", return_value=xml):
                with self.assertRaises(ValueError):
                    internal.candidate(self.root, self.run, self.cert, self.digest)
        self.prepare(FILES + ["base/lib/x86_64/libgodot_android.so"])
        with patch("subprocess.check_output", return_value=self.xml), self.assertRaises(ValueError):
            internal.candidate(self.root, self.run, self.cert, self.digest)

    @patch("subprocess.run")
    def test_refresh_after_download_and_manifest_dump(self, java):
        for newer, branch in ((dict(self.run, id=46, conclusion=None), self.branch),
                              (self.run, dict(self.branch, protected=False)), (self.run, self.branch)):
            def responses(run, main):
                return [json.dumps({"workflow_runs": [run]}), json.dumps(main)]
            replies = responses(self.run, self.branch) + [self.xml] + responses(newer, branch)
            with self.subTest(run=newer, branch=branch), patch("subprocess.check_output", side_effect=replies):
                self.assertEqual(internal.latest(), self.run)
                if newer == self.run and branch == self.branch:
                    internal.candidate(self.root, None, self.cert, self.digest)
                else:
                    with self.assertRaises(ValueError):
                        internal.candidate(self.root, None, self.cert, self.digest)
                    self.assertFalse((self.root / "summary").exists())
