"""Rozpoznanie przycisku Entry na emulatorze API 35 w poziomie."""
import re
import struct
from xml.etree import ElementTree as ET
import sys


def entry(pixels, width, height):
    # Środek Entry na planszy 1280×720. Sprawdź tło GREEN wokół napisu.
    cx = width // 2 - 149 * height // 720
    cy = height * 9 // 100
    matches = []
    for dx in range(-65, 66, 5):
        for dy in range(-30, 31, 5):
            x = cx + dx * height // 720
            y = cy + dy * height // 720
            pos = (width * y + x) * 4
            r, g, b = pixels[pos:pos + 3]
            if abs(r - 41) <= 4 and abs(g - 75) <= 4 and abs(b - 66) <= 4:
                matches.append((x, y))
    if len(matches) >= 60:
        return tuple(sum(axis) // len(matches) for axis in zip(*matches))
    return None


def launcher_wait(xml):
    """Tylko okno systemowe Pixel Launchera na emulatorze CI."""
    nodes = ET.fromstring(xml).findall(".//node[@package='android']")
    titles = [node.get("text", "").replace("’", "'").strip("\u200e\u200f\u2068\u2069")
              for node in nodes]
    if "Pixel Launcher isn't responding" not in titles:
        return None
    for node in nodes:
        if node.get("text") == "Wait":
            box = re.fullmatch(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", node.get("bounds", ""))
            if box:
                x, y, right, bottom = map(int, box.groups())
                if x < right and y < bottom:
                    return (x + right) // 2, (y + bottom) // 2
    return None


if __name__ == "__main__" and sys.argv[1:] == ["--launcher"]:
    target = launcher_wait(sys.stdin.buffer.read())
    if target:
        print(*target)
    sys.exit(0)

if __name__ == "__main__":
    raw = sys.stdin.buffer.read()
    w, h, fmt = struct.unpack_from("<III", raw)
    if w <= h or fmt not in (1, 2) or len(raw) - w * h * 4 not in (12, 16):
        raise ValueError(f"Nieoczekiwany ekran Androida {w}x{h} format={fmt} rozmiar={len(raw)}")
    target = entry(raw[-w * h * 4:], w, h)
    if target:
        print("entry", *target)
    else:
        print("plan", w * 85 // 100, h * 86 // 100)
