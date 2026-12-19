"""Kontrola migracji i ponownego odczytu profilu na jednorazowym emulatorze LL-031."""
import hashlib
import json
from pathlib import Path
import re
import sys

from internal import codes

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


def saved_files(root):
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
    parts = {}
    for name in PARTS:
        raw = read(folder / str(rev) / (name + ".json"))
        hashes[name] = digest(raw)
        if manifest["files"][name] != dict(size=len(raw), sha256=hashes[name]):
            raise ValueError(f"Zła suma lub długość pliku {name}")
        part = json.loads(raw)
        if not isinstance(part.get(name), dict) or any(part.get(k) != v for k, v in identity.items()):
            raise ValueError(f"Niezgodna część {name}")
        parts[name] = part[name]
        if name == "state" and part[name].get("profile") != PROFILE:
            raise ValueError("Nie zachowano postępu gracza")
    return hashes, checksum([pid, rev, PROFILE]), rev, parts


def advanced(before, current):
    previous = sealed(read(before))
    try:
        active = sealed(read(current))
    except ValueError:
        return False
    return active.get("rev", 0) > previous["rev"]


def planner(before, after):
    old, _, previous, initial = saved_files(before)
    new, _, rev, parts = saved_files(after)
    if new["index"] != old["index"] or rev <= previous or parts["ledger"].get("seq") != rev - 1:
        raise ValueError("Brak nowej rewizji tego samego profilu")
    draft = parts["state"].get("draft")
    if initial["state"].get("draft") != {} or parts["visits"].get("phase") != "draft" or not (
            isinstance(draft, dict) and draft.get("entry") == "south" and isinstance(draft.get("steps"), list) and draft["steps"]):
        raise ValueError("Planer nie zapisał zmiany wejścia na południowe")


def snapshot(root):
    hashes, proof, _, _ = saved_files(root)
    if read(root / "ready").decode() != proof:
        raise ValueError("ProfileService nie potwierdził odczytu właściwego profilu")
    return hashes


def version(package, stage, run):
    expected = codes(run)[{"previous": 0, "current": 1, "internal": 2}[stage]]
    installed = re.findall(r"^\s*versionCode=(\d+)\b", package, re.M)
    if installed != [str(expected)]:
        raise ValueError(f"{stage}: oczekiwano versionCode={expected}, odczytano {installed}")
    print(f"Android {stage} versionCode={expected}")


if __name__ == "__main__":
    command, *args = sys.argv[1:]
    if command == "seed":
        print(json.dumps(dict(schema=1, profile=PROFILE, sha256=checksum(PROFILE))))
    elif command == "version":
        version(sys.stdin.read(), args[0], int(args[1]))
    elif command == "retained":
        hashes, _, _, _ = saved_files(Path(args[0]))
        if hashes != json.loads(read(Path(args[1]))):
            raise ValueError("Zmiana profilu po instalacji LL-032")
        print("LL032 internal APK retained profile, no LL-031 marker")
    elif command == "advanced":
        sys.exit(0 if advanced(Path(args[0]), Path(args[1])) else 1)
    elif command == "planner":
        planner(Path(args[0]), Path(args[1]))
        print("LL032 planner saved south entry on migrated profile, 127 gold / 54 XP")
    elif command == "snapshot":
        print(json.dumps(snapshot(Path(args[0])), sort_keys=True))
    else:
        raise SystemExit("Nieznana operacja")
