import copy
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import golden


class TraceIntegrity(unittest.TestCase):
    def setUp(self):
        self.frame = [30, 2, [[0, "player", 0, {"completed": "move"}]], False]

    def test_encoding_precedes_later_change(self):
        frames = [[30, 1, [], False], self.frame, [30, 3, [], True]]
        actual = copy.deepcopy(frames)
        actual[-1][-1] = False
        raw = json.dumps(actual, separators=(",", ":")).replace(':"move"', ': "move"')
        diff = golden.difference(frames, actual, raw=raw)
        self.assertEqual((diff["tick"], diff["phase"], diff["field"]), (30, 2, "encoding"))

    def test_extra_frame_is_not_an_encoding_change_in_previous_frame(self):
        actual = [self.frame, [30, 3, [], True]]
        raw = json.dumps(actual, separators=(",", ":"))
        diff = golden.difference([self.frame], actual, raw=raw)
        self.assertEqual((diff["phase"], diff["field"]), (3, "frame"))

    def test_invalid_frame_or_event_on_either_side(self):
        for bad in (self.frame + [0], [30, 2], None, [30, True, [], False],
                    [30, 2, {}, False], [30, 2, [], 0], [30, 2, [[1]], True],
                    [30, 2, [[0, "x", False, {}]], True], [30, 2, [[0, "x", 0, {}, 1]], True]):
            for side in ("expected", "actual"):
                pair = [bad, self.frame] if side == "expected" else [self.frame, bad]
                with self.subTest(bad=bad, side=side):
                    diff = golden.difference([pair[0]], [pair[1]])
                    self.assertEqual(diff["invalid"], side)
                    self.assertEqual(diff["tick"], 30)

    @patch.dict("os.environ", {}, clear=True)
    def test_validate_all_names_before_writing(self):
        with tempfile.TemporaryDirectory() as work:
            folder = Path(work) / "new"
            for name in ("../outside", "a/b", "time", "plans", "X", "a\\b", str(folder / "abs")):
                with self.subTest(name=name):
                    rows = {"ok": {"trace": []}, name: {"trace": []}}
                    with self.assertRaises(ValueError):
                        golden.save_candidates(folder, dict(runs=rows, time={}))
                    self.assertEqual(list(Path(work).iterdir()), [])


class RandomCoverage(unittest.TestCase):
    def test_same_plan_uses_two_real_pick_rolls_and_one_fallback(self):
        base = Path(__file__).resolve().parents[2] / "game/tests/golden"
        plans = json.loads((base / "plans.json").read_text())
        pair = [p for p in plans if p["id"] in {"castle-pick-success", "castle-pick-fallback"}]
        self.assertEqual(len(pair), 2)
        self.assertEqual(*[{k: v for k, v in p.items() if k not in ("id", "seed")} for p in pair])
        self.assertNotEqual(pair[0]["seed"], pair[1]["seed"])
        outcomes = set()
        for plan in pair:
            row = json.loads(golden.case_path(base, plan["id"]).read_text())
            pick, = [e[3] for f in row["trace"] for e in f[2]
                     if e[3].get("action") == "A08" and e[3].get("target") == "pick"
                     and "roll" in e[3]]
            self.assertTrue(0 <= pick["roll"] < 10000)
            failed = pick["roll"] >= pick["chance"]
            outcomes.add(failed)
            self.assertEqual([d["reason"] for d in row["state"]["decisions"]],
                             ["CARD_FAILED"] if failed else [])
            force = [e for f in row["trace"] for e in f[2] if e[3].get("target") == "force"
                     and e[3].get("action") == "A08"]
            self.assertEqual(len(force), int(failed))
            self.assertEqual(row["state"]["code"], "SUCCESS")
        self.assertEqual(outcomes, {False, True})
