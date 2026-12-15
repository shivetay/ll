"""Kontrola danych produkcyjnych oraz uproszczonych reguł odniesienia 07–20."""
import csv
import json
import re
from collections import Counter
from pathlib import Path
from string import Formatter

ROOT = Path(__file__).resolve().parent
LIMITS = (5, 5, 10, 15, 22, 30)
GATES = (0, 100, 300, 700, 1500, 3000)


def check(ok, label):
    if not ok:
        raise ValueError(label)


def table(name, key):
    with (ROOT / (name + ".csv")).open(encoding="utf-8", newline="") as src:
        result = {}
        for row in csv.DictReader(src):
            check(None not in row and None not in row.values(), name)
            identity = row[key]
            check(identity and identity not in result, (name, identity))
            result[identity] = row
        return result


def solo(name):
    path = ROOT.parent / "solo" / ("Lockpick-Lords-" + name + ".json")
    return json.loads(path.read_text(encoding="utf-8"))


def catalogs():
    art = table("grafika", "id")
    sound = table("audio", "id")
    strings = table("teksty", "key")
    messages = table("komunikaty", "code")
    check([len(v) for v in (art, sound, strings, messages)] == [382, 42, 238, 30],
          "Zmiana zakresu katalogów wymaga przeglądu")
    for key, row in strings.items():
        fields = []
        for lang in ("pl", "en"):
            check(row[lang].strip(), (key, lang))
            fields.append(Counter(n for _, n, _, _ in Formatter().parse(row[lang])
                                  if n is not None))
        check(fields[0] == fields[1], key)
    for lang in ("pl", "en"):
        path = ROOT.parents[1] / "game/data/localization" / (lang + ".po")
        for key in ("BOOT_READY", "BOOT_RECOVERED", "BOOT_ERROR"):
            pair = 'msgid "{}"\nmsgstr "{}"'.format(key, strings[key][lang])
            check(pair in path.read_text(encoding="utf-8"), (key, lang))
    for code, row in messages.items():
        check(row["button"] in strings and row["key"] == "MSG_" + code, code)
        check(row["surface"] == strings[row["key"]]["context"], code)
        check(row["retry"] in "edit copy read reload same resolve confirm".split(), code)
        check(row["route"] in "P H R M MAG Z".split() or
              "VIEW_" + row["route"] in strings, code)
    for group, ids in (
        ("actor", [r["id"] for r in solo("NPC")["actors"]]),
        ("prefab", [r["id"] for r in solo("prefaby")["prefabs"]]),
        ("prop", list(solo("obiekty")["catalog"])),
    ):
        check(Counter(ids) == Counter(r["source_id"] for r in art.values()
                                      if r["group"] == group), group)
    for prefix, total, key in (("V", 55, "VIEW_"), ("U", 24, "ICON_U")):
        for i in range(1, total + 1):
            ident = f"{i:02}"
            check(strings[key + ident]["pl"] == art[prefix + ident]["label_pl"], ident)
    check(sum(r["group"] == "portrait" and r["variants"] == "6"
              for r in art.values()) == 60, "Portrety")
    cards = {r["id"]: r["name"] for r in solo("karty-akcji")}
    for ident, label in cards.items():
        check(art[ident]["label_pl"] == label == strings["CARD_" + ident]["pl"], ident)
    check(Counter(k for r in sound.values() for k in r["action_ids"].split())
          == Counter(cards.keys()), "Przypisania kart")
    for i in range(1, 33):
        key = f"S{i:02}"
        check(sound[key]["title_pl"] == strings["CAP_" + key]["pl"], key)
    for i in range(1, 11):
        row = sound[f"M{i:02}"]
        check(int(row["ref_ms"]) == round(960000 / int(row["bpm"])), row["id"])
    print("OK • grafika 382, audio 42, PL/EN 238, komunikaty 30, karty 40")


def rounded(n, d):
    return (2 * n + d) // (2 * d)


def rank(rep, previous):
    while previous and rep * 100 < GATES[previous] * 85:
        previous -= 1
    while previous < 5 and rep >= GATES[previous + 1]:
        previous += 1
    return previous


def threshold(level):
    if level == 1:
        return 100
    return (30 + 12 * level) * (3 if level <= 5 else 4 if level <= 15 else 5)


def reward(level, k, cap, help_enabled):
    catchup = help_enabled and k == cap < level
    easy = k <= level - 4
    gold = rounded((40 + 25 * k) * (60 if easy else 100), 100)
    xp = rounded((30 + 12 * k) * (50 if easy and not catchup else 100), 100)
    rep = rounded((6 + 2 * k) * (125 if catchup else 50 if easy else 100), 100)
    return gold, xp, rep


def run(every, help_enabled):
    level, xp, rep, tier, gold = 2, 0, 0, 0, 0
    checkpoints = []
    for attempt in range(1, 2001):
        cap = LIMITS[tier]
        k = min(level, cap)
        if every and attempt % every == 0:
            xp += (30 + 12 * k) // 8
            rep = max(0, rep - rounded(6 + 2 * k, 4 if attempt <= 3 else 2))
        else:
            amount, gained, bonus = reward(level, k, cap, help_enabled)
            gold += amount
            xp += gained
            rep += bonus
        tier = rank(rep, tier)
        while level < 30 and xp >= threshold(level):
            xp -= threshold(level)
            level += 1
            if level % 5 == 0:
                checkpoints.append(attempt)
        if level == 30:
            return checkpoints, gold
    raise ValueError("Brak awansu do L30")


def qualified(k, score, margin, successes):
    goal = 10 + 6 * k
    return (9 * goal <= 10 * score <= 11 * goal
            and margin >= max(1, 5 - k // 8)
            and sum(s >= 23 for s in successes) >= max(1, 4 - k // 10))


def balance():
    check(sum(map(threshold, range(1, 30))) == 28204, "XP")
    check(rank(255, 2) == 2 and rank(254, 2) == 1, "Ochrona rangi")
    check(reward(10, 5, 5, False) == (99, 45, 8), "LL-003 • oferta na limicie")
    check(reward(10, 5, 5, True) == (99, 90, 20), "Wariant porównawczy")
    for help_enabled, expected in (
        (True, [[9,30,50,74,100,125], [11,37,62,92,123,153], [13,44,74,110,146,182]]),
        (False, [[9,30,50,75,100,125], [11,37,63,93,124,156], [13,46,79,124,170,244]]),
    ):
        for every, target in zip((0, 5, 3), expected):
            checkpoints, gold = run(every, help_enabled)
            check(checkpoints == target, (help_enabled, every, checkpoints))
            print("Pomoc", help_enabled, "strata co", every, checkpoints, "złoto brutto", gold)
    for score, margin, wins, accepted in (
        (63, 4, [23,23,23], True), (77, 4, [23,23,23], True),
        (78, 4, [32,32,32], False), (70, 3, [32,32,32], False),
        (70, 4, [23,23,22], False), (70, 4, [23,23,12,11], False),
    ):
        check(qualified(10, score, margin, wins) == accepted, (score, margin, wins))
    print("OK • 6 wariantów progresji i 6 granic generatora")


if __name__ == "__main__":
    catalogs()
    balance()
