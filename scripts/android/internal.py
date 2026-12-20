"""Jedna kolejka kodów AAB i walidacja próby dystrybucji bez zapisu do Play."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from xml.etree import ElementTree as ET
from zipfile import ZipFile

from bundle import PACKAGE, validate

WORKFLOW = ".github/workflows/android-bundle.yml"
AAB = "Lockpick-Lords-internal.aab"


def codes(number, attempt=1):
    # LL-031 użył kodów 1–10 w przebiegach 1–5. Nie ponawiaj zużytych rezerwacji.
    if attempt != 1 or not 6 <= number <= 700_000_000:
        raise ValueError("Uruchom nowy przebieg Android test AAB. Sprawdź ciągłość numeracji.")
    return number * 3 - 2, number * 3 - 1, number * 3


def approve(run, branch, requested_id, commit):
    required = dict(id=requested_id, path=WORKFLOW, head_branch="main", event="workflow_dispatch",
                    head_sha=commit, conclusion="success", run_attempt=1)
    if not branch["protected"] or branch["commit"]["sha"] != commit:
        raise ValueError("Wymagany aktualny chroniony main")
    if any(run.get(key) != value for key, value in required.items()):
        raise ValueError("Wymagany najnowszy zakończony sukcesem ręczny build main")
    codes(run["run_number"], run["run_attempt"])


def manifest(run, digest, certificate):
    code = codes(run["run_number"], run["run_attempt"])[2]
    preview = dict(track="internal", releases=[dict(versionCodes=[str(code)], status="completed")])
    return dict(package_id=PACKAGE, version_code=code, published=False, simulated_track=preview,
                version_name="0.1-test", track="internal", dry_run=True, git_commit=run["head_sha"],
                run_id=run["id"], run_number=run["run_number"], attempt=run["run_attempt"],
                aab_sha256=digest, test_cert_sha256=certificate, abi="arm64-v8a",
                toolchain=dict(godot="4.6.stable", jdk="17.0.18+8", sdk=35, build_tools="35.0.1",
                               bundletool="1.18.3"))


def verify_payload(run, metadata, data, wanted, certificate):
    digest = hashlib.sha256(data).hexdigest()
    if digest != wanted or not re.fullmatch("[0-9a-f]{64}", certificate):
        raise ValueError("Niezgodny skrót AAB lub nieprawidłowy certyfikat")
    expected = manifest(run, digest, certificate)
    if json.dumps(metadata, sort_keys=True) != json.dumps(expected, sort_keys=True):
        raise ValueError("Manifest nie odpowiada przebiegowi lub podpisanemu AAB")


def check_features(archive, probe):
    project = archive.read("assetPackInstallTime/assets/project.binary")
    if not project.startswith(b"ECFG") or (b"ll031_probe" in project) != probe:
        raise ValueError("Nieoczekiwany wariant diagnostyki LL-031")


def read_manifest(path):
    tool = ["java", "-jar", str(Path(os.environ["RUNNER_TEMP"]) / "bundletool.jar")]
    bundle = "--bundle=" + str(path)
    subprocess.run([*tool, "validate", bundle], check=True, stdout=subprocess.DEVNULL)
    return ET.fromstring(subprocess.check_output([*tool, "dump", "manifest", bundle, "--module=base"]))


def candidate(folder, run, certificate, wanted=None):
    path = folder / AAB
    raw = path.read_bytes()
    with ZipFile(path) as archive:
        check_features(archive, False)
        root = read_manifest(path)
        # Ręczna akceptacja wymaga świeżego stanu po pobraniu i kontroli AAB.
        if run is None:
            run = latest()
        code = codes(run["run_number"], run["run_attempt"])[2]
        validate(root, archive.namelist(), code)
    doc = folder / "manifest.json"
    if wanted is None:
        wanted = hashlib.sha256(raw).hexdigest()
        doc.write_text(json.dumps(manifest(run, wanted, certificate), indent=2) + "\n")
        (folder / (AAB + ".sha256")).write_text(f"{wanted}  {AAB}\n")
    if (folder / (AAB + ".sha256")).read_text() != f"{wanted}  {AAB}\n":
        raise ValueError("Niezgodna suma w pliku SHA-256")
    verify_payload(run, json.loads(doc.read_text()), raw, wanted, certificate)
    print(f"LL032 dry-run internal versionCode={code} SHA-256={wanted} published=false")
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as out:
        print(f"### Próba LL-032 · internal · bez wysyłki do Google Play\n"
              f"- Run ID `{run['id']}`, commit `{run['head_sha']}`, versionCode **{code}**\n"
              f"- SHA-256 AAB `{wanted}`\n- Certyfikat testowy `{certificate}`", file=out)


def latest():
    repo = "repos/" + os.environ["GITHUB_REPOSITORY"]
    query = "/actions/workflows/android-bundle.yml/runs?branch=main&event=workflow_dispatch&per_page=1"
    runs = json.loads(subprocess.check_output(["gh", "api", repo + query]))["workflow_runs"]
    if not runs:
        raise ValueError("Najpierw uruchom Android test AAB ręcznie na main")
    run = runs[0]
    branch = json.loads(subprocess.check_output(["gh", "api", repo + "/branches/main"]))
    approve(run, branch, int(os.environ["REQUESTED_ID"]), os.environ["GITHUB_SHA"])
    return run


if __name__ == "__main__":
    command, *args = sys.argv[1:]
    if command == "reserve":
        print(*codes(int(os.environ["GITHUB_RUN_NUMBER"]), int(os.environ["GITHUB_RUN_ATTEMPT"])))
    elif command in ("create", "preview"):
        source = dict(id=int(os.environ["GITHUB_RUN_ID"]), head_sha=os.environ["GITHUB_SHA"],
                      run_number=int(os.environ["GITHUB_RUN_NUMBER"]),
                      run_attempt=int(os.environ["GITHUB_RUN_ATTEMPT"]))
        wanted = os.environ["EXPECTED_SHA256"] if command == "preview" else None
        candidate(Path(args[0]), source, args[1], wanted)
    elif command == "select":
        print(latest()["run_number"])
    elif command == "verify":
        candidate(Path(args[0]), None, args[1], os.environ["EXPECTED_SHA256"])
    else:
        raise SystemExit("Nieznany krok LL-032")
