"""Kontrola pustych szablonów produkcji. Nie ocenia realnego wydania."""
import csv
import hashlib
import json
import re
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def check(ok, label):
    if not ok:
        raise ValueError(label)


def table(name, count, key):
    with (ROOT / name).open(encoding="utf-8", newline="") as src:
        rows = list(csv.DictReader(src))
    check(len(rows) == count, name)
    check(all(None not in x and None not in x.values() and x[key] for x in rows), name)
    index = {x[key]: x for x in rows}
    check(len(index) == count, name + " duplicate")
    return index


def main():
    chapters = sorted(ROOT.glob("[0-9][0-9]-*.md"))
    check([int(p.name[:2]) for p in chapters] == list(range(26, 41)), "26–40")
    for path in ROOT.glob("*.md"):
        text = path.read_text(encoding="utf-8")
        for link in re.findall(r"\]\((?!https?://)([^)]+)\)", text):
            check((ROOT / link.split("#")[0]).exists(), (path, link))
        for block in text.split("\n\n"):
            if block.startswith("|"):
                widths = {r.count("|") for r in block.splitlines() if r.startswith("|")}
                check(len(widths) == 1, (path, block[:40]))
    assets = table("zasoby.csv", 451, "asset_key")
    for key, row in assets.items():
        check(key == row["source"] + "/" + row["id"], key)
    for name, count in (("grafika", 382), ("audio", 42)):
        source = table("../produkcja/" + name + ".csv", count, "id")
        check(set(source) == {v["id"] for v in assets.values() if v["source"] == name}, name)
        for key, row in source.items():
            check(assets[name + "/" + key]["label"] == row.get("label_pl", row.get("title_pl")), key)
            check(assets[name + "/" + key]["quantity"] == row.get("variants", "1"), key)
    for row in assets.values():
        check(row["status"] in ("planned", "study"), row["id"])
        if row["path"]:
            digest = hashlib.sha256((ROOT / row["path"]).read_bytes()).hexdigest()
            check(digest == row["sha256"], row["id"])
    for filename, shape in (("ikona", (512, 512, 8, 6)),
                            ("promocja", (1024, 500, 8, 2)),
                            ("start", (1280, 720, 8, 2))):
        data = (ROOT / (filename + ".png")).read_bytes()
        check(data.startswith(b"\x89PNG\r\n\x1a\n"), filename)
        check(struct.unpack(">IIBB", data[16:26]) == shape, filename)
        if filename == "ikona":
            check(len(data) <= 1024 * 1024, filename)
    for lang in ("pl", "en"):
        raw = (ROOT / ("karta-" + lang + ".txt")).read_text(encoding="utf-8").strip()
        header, description = raw.split("\n\n", 1)
        title, short = header.splitlines()
        lengths = [len(v) for v in (title, short, description)]
        check(all(0 < n <= cap for n, cap in zip(lengths, (30, 80, 4000))), lang)
        print(lang, lengths)
    for filename, size, key in (("urzadzenia", 28, "id"),
                                ("sesje", 6, "task"), ("odbior", 29, "issue")):
        rows = table(filename + ".csv", size, key)
        field = "outcome" if filename == "sesje" else "result"
        check(all(row[field] == "NOT_RUN" for row in rows.values()), filename)
    manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
    check(manifest["status"] == "TEMPLATE" and manifest["approval"]["decision"] is None,
          "manifest")
    print("OK • 15 rozdziałów, 451 wpisów, 3 PNG, PL/EN i szablony bez wyników")


if __name__ == "__main__":
    main()
