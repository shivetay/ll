"""Porównanie śladów LL-030. Tryb candidates zapisuje tylko do nowego katalogu."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile


def field_diff(a, b, path):
    if type(a) is type(b) and isinstance(a, (list, dict)):
        keys = sorted(a.keys() | b.keys()) if isinstance(a, dict) else range(max(len(a), len(b)))
        for key in keys:
            child = path + (f"[{key}]" if isinstance(a, list) else "." + key)
            try:
                left = a[key]
            except (KeyError, IndexError):
                return dict(field=child, expected_missing=True, expected=None, actual=b[key])
            try:
                right = b[key]
            except (KeyError, IndexError):
                return dict(field=child, actual_missing=True, expected=left, actual=None)
            result = field_diff(left, right, child)
            if result:
                return result
    elif type(a) is not type(b) or a != b:
        return dict(field=path, expected=a, actual=b)


def difference(a, b, section="trace"):
    if section != "trace":
        return field_diff(a, b, section)
    for i in range(max(len(a), len(b))):
        left = a[i] if i < len(a) else None
        right = b[i] if i < len(b) else None
        frame = left or right
        at = dict(tick=frame[0], phase=frame[1], actor="clock")
        if not left or not right:
            return dict(**at, field="frame", expected=left, actual=right)
        for key, name in enumerate(("tick", "phase", "events", "terminal")):
            if key != 2:
                diff = field_diff(left[key], right[key], name)
                if diff:
                    return {**at, **diff}
                continue
            for n in range(max(len(left[2]), len(right[2]))):
                x = left[2][n] if n < len(left[2]) else None
                y = right[2][n] if n < len(right[2]) else None
                diff = field_diff(x, y, f"events[{n}]")
                if diff:
                    return {**at, "actor": (x or y)[1], **diff}


def run(project, tmp, mode, fps, language):
    target = tmp / (mode + ".json")
    cmd = [os.getenv("GODOT", "godot"), "--headless", "--path", str(project),
           "--fixed-fps", str(fps), "--language", language, "--quit-after", "120",
           "--script", "res://tests/regression.gd", "--", str(target), mode]
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if proc.returncode or "ERROR:" in proc.stdout or not target.exists():
        raise RuntimeError(proc.stdout)
    result = json.loads(target.read_text())
    if os.getenv("LL_EXPECT_ARCH", result["arch"]) != result["arch"]:
        raise ValueError(result["arch"])
    for name, row in result["runs"].items():
        raw = row["trace"]
        row["trace"] = json.loads(raw) if raw else []
        row["sha256"] = hashlib.sha256(raw.encode()).hexdigest()
    return result


def compare(expected, actual):
    for name, left in expected["runs"].items():
        right = actual["runs"][name]
        diff = difference(left["trace"], right["trace"])
        if not diff:
            diff = field_diff({k: v for k, v in left.items() if k != "trace"},
                              {k: v for k, v in right.items() if k != "trace"}, name)
        if diff:
            return dict(case=name, seed=right["seed"], tick=right["state"].get("tick"),
                        phase="result", actor="simulation") | diff
    return field_diff(expected["time"], actual["time"], "time")


def save_candidates(folder, result):
    if os.getenv("CI"):
        raise ValueError("CI nie aktualizuje wzorców")
    folder.mkdir()
    for name, row in result["runs"].items():
        frames = row.pop("trace")
        header = json.dumps(row, sort_keys=True, ensure_ascii=False, indent=2)
        lines = [json.dumps(f, ensure_ascii=False, separators=(",", ":")) for f in frames]
        (folder / (name + ".json")).write_text(header[:-2] + ',\n  "trace": [\n' +
                                               ",\n".join(lines) + "\n  ]\n}\n")
    (folder / "time.json").write_text(json.dumps(result["time"], indent=2) + "\n")


def check(args, report):
    base = args.project / "tests/golden"
    cases = json.loads((base / "plans.json").read_text())
    ids = {c["id"] for c in cases}
    if len(ids) != len(cases) or any(sum(c["map"] == m for c in cases) < 5
                                     for m in ("m0", "castle", "yard")):
        raise ValueError("Niepełny zestaw planów lub powtórzone ID")
    expected = None
    if not args.candidates:
        expected = dict(runs={c["id"]: json.loads((base / (c["id"] + ".json")).read_text())
                              for c in cases}, time=json.loads((base / "time.json").read_text()))
    with tempfile.TemporaryDirectory() as work:
        for mode, fps, language in (("normal", 30, "pl"), ("reverse", 120, "en")):
            report.update(mode=mode, fps=fps, language=language)
            actual = run(args.project, Path(work), mode, fps, language)
            report["arch"] = actual.pop("arch")
            if actual["runs"].keys() != ids:
                raise ValueError("Brakuje wyników")
            if expected is None:
                expected = actual
            diff = compare(expected, actual)
            if diff:
                report["difference"] = diff
                if "case" in diff:
                    report["plan"] = next(c for c in cases if c["id"] == diff["case"])
                    for label, source in (("expected", expected), ("actual", actual)):
                        row = source["runs"][diff["case"]]
                        report[label] = {k: row[k] for k in ("input", "sim", "content", "schema", "sha256")}
                return False
            for name, row in actual["runs"].items():
                if not row["trace"] or row["sha256"] != row["state"]["digest"]:
                    raise ValueError("Błędny SHA-256 " + name)
            print(f"LL030 {report['arch']} {mode} {fps} FPS {language} OK {len(ids)}")
    if args.candidates:
        save_candidates(args.candidates, expected)
    return True


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--project", type=Path, default=Path("game"))
    parser.add_argument("--candidates", type=Path)
    args = parser.parse_args()
    report = dict(commit=os.getenv("GITHUB_SHA"), build=os.getenv("GITHUB_RUN_ID"))
    try:
        if not check(args, report):
            raise SystemExit(1)
    except Exception as exc:
        report["error"] = str(exc)
        raise
    finally:
        if "difference" in report or "error" in report:
            print("LL030", json.dumps(report, ensure_ascii=False))
            if os.getenv("LL_GOLDEN_DIR"):
                folder = Path(os.environ["LL_GOLDEN_DIR"])
                folder.mkdir(parents=True, exist_ok=True)
                (folder / "difference.json").write_text(json.dumps(report, indent=2))
