"""Kontrola migracji i ponownego odczytu profilu na jednorazowym emulatorze LL-031."""
import hashlib
import json
from pathlib import Path
import re
import sys

PROFILE = dict(level=1, xp=54, gold=127, gems=0, skill_points=0, reputation=0, heat=0)
PARTS = ("state", "visits", "ledger")


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def checksum(value):
    return digest(json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode())


def read(path):
    if not path.is_file():
        raise ValueError(f"Brak pliku {path.name}")
    return path.read_bytes()


def sealed(raw):
    data = json.loads(raw)
    if data.pop("sha256", None) != checksum(data) or data.get("schema") != 2:
        raise ValueError("Niepoprawna suma lub wersja dokumentu v2")
    return data


def snapshot(root):
    index = read(root / "index.json")
    slot = sealed(index)["slots"][0]
    pid = slot["profile_id"]
    if slot["slot"] != 0 or slot["status"] != "live" or not re.fullmatch("[0-9a-f]{32}", pid):
        raise ValueError("Brak aktywnego profilu 0")
    folder = root / "profiles" / pid
    current = read(folder / "current.json")
    manifest = sealed(current)
    rev = manifest["rev"]
    if type(rev) is not int or rev < 1 or set(manifest["files"]) != set(PARTS):
        raise ValueError("Niepełna rewizja")
    identity = dict(profile_id=pid, generation=slot["generation"], rev=rev)
    if any(manifest.get(k) != v for k, v in identity.items()):
        raise ValueError("Manifest innego profilu")
    hashes = {"index": digest(index), "manifest": digest(current)}
    for name in PARTS:
        raw = read(folder / str(rev) / (name + ".json"))
        hashes[name] = digest(raw)
        if manifest["files"][name] != dict(size=len(raw), sha256=hashes[name]):
            raise ValueError(f"Zła suma lub długość pliku {name}")
        part = json.loads(raw)
        if not isinstance(part.get(name), dict) or any(part.get(k) != v for k, v in identity.items()):
            raise ValueError(f"Niezgodna część {name}")
        if name == "state" and part[name].get("profile") != PROFILE:
            raise ValueError("Nie zachowano postępu gracza")
    if read(root / "ready").decode() != checksum([pid, rev, PROFILE]):
        raise ValueError("ProfileService nie potwierdził odczytu właściwego profilu")
    return hashes


def version(package, stage, run):
    expected = run * 2 - {"previous": 1, "current": 0}[stage]
    codes = re.findall(r"^\s*versionCode=(\d+)\b", package, re.M)
    if codes != [str(expected)]:
        raise ValueError(f"{stage}: oczekiwano versionCode={expected}, odczytano {codes}")
    print(f"LL031 {stage} versionCode={expected}")


if __name__ == "__main__":
    command, *args = sys.argv[1:]
    if command == "seed":
        print(json.dumps(dict(schema=1, profile=PROFILE, sha256=checksum(PROFILE))))
    elif command == "version":
        version(sys.stdin.read(), args[0], int(args[1]))
    elif command == "snapshot":
        print(json.dumps(snapshot(Path(args[0])), sort_keys=True))
    else:
        raise SystemExit("Nieznana operacja")
