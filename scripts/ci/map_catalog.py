"""Synchronizuje geometrię edytora z katalogiem projektowym LL-041."""
import json
from pathlib import Path
import sys

source = Path("docs/solo/Lockpick-Lords-prefaby.json")
output = Path("game/data/maps/catalog.json")
data = json.loads(source.read_text(encoding="utf-8"))
assert (data["version"], data["size"], data["tile_px"]) == ("design-1", 12, 16)
cards = {p["id"]: {key: p[key] for key in ("props", "min", "ports", "masksA", "masksB")}
         for p in data["prefabs"]}
assert len(cards) == len(data["prefabs"]) == 48
text = json.dumps(cards, sort_keys=True, indent=1) + "\n"
if sys.argv[1:] == ["--write"]:
    output.write_text(text, encoding="utf-8")
elif output.read_text(encoding="utf-8") != text:
    sys.exit("Katalog niezgodny z projektem. Uruchom python3 scripts/ci/map_catalog.py --write")
