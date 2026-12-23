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

# Do edytora trafiają identyfikatory i reguły. Rozkład demonstratora HTML
# nie opisuje przejść po kaflach konkretnej instancji.
objects = json.loads(Path("docs/solo/Lockpick-Lords-obiekty.json").read_text(encoding="utf-8"))
people = json.loads(Path("docs/solo/Lockpick-Lords-NPC.json").read_text(encoding="utf-8"))
rooms = {}
assert set(objects["rooms"]) == set(cards)
for key, room in objects["rooms"].items():
    assert room["props"] == cards[key]["props"]
    rooms[key] = {field: room[field] for field in ("furniture", "A", "B", "extra", "detail")}
    for item in room["furniture"] + room["A"] + room["B"] + room["extra"] + [room["detail"]]:
        assert item is None or item in objects["catalog"], (key, item)
actors = {"N"+row["id"]: {key: row[key] for key in ("shift", "home", "away")}
          for row in people["actors"]}
assert len(actors) == 36
world = {"rooms": rooms, "actors": actors, "shifts": {k: v[0] for k, v in people["shifts"].items()}}
output = output.with_name("world.json")
text = json.dumps(world, sort_keys=True, indent=1) + "\n"
if sys.argv[1:] == ["--write"]:
    output.write_text(text, encoding="utf-8")
elif output.read_text(encoding="utf-8") != text:
    sys.exit("Niezgodne obiekty lub NPC. Uruchom python3 scripts/ci/map_catalog.py --write")
