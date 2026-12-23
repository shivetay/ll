from pathlib import Path
import struct
import subprocess
import sys
import unittest

from screen import entry


class PlannerScreen(unittest.TestCase):
    def test_wait_for_entry_before_tapping(self):
        frame = bytearray(1280 * 720 * 4)
        self.assertIsNone(entry(frame, 1280, 720))
        for y in range(10, 98):
            offset = (1280 * y + 390) * 4
            frame[offset:offset + 200 * 4] = bytes.fromhex("294b42ff") * 200
        x, y = entry(frame, 1280, 720)
        self.assertTrue(390 <= x < 590 and 10 <= y < 98)

    def test_adb_frame_headers_and_truncated_image(self):
        command = [sys.executable, "-B", str(Path(__file__).with_name("screen.py"))]
        pixels = bytes(1280 * 720 * 4)
        for header in (struct.pack("<III", 1280, 720, 1), struct.pack("<IIII", 1280, 720, 2, 0)):
            self.assertEqual(subprocess.check_output(command, input=header + pixels), b"plan 1088 619\n")
            truncated = subprocess.run(command, input=header + pixels[:-100], capture_output=True)
            self.assertNotEqual(truncated.returncode, 0)

    def test_only_pixel_launcher_wait_button_is_eligible(self):
        from screen import launcher_wait
        xml = """<hierarchy><node package="android" text="Pixel Launcher isn't responding"/>
          <node package="android" text="Close app" bounds="[294,310][1226,400]"/>
          <node package="android" text="Wait" bounds="[294,400][1226,490]"/></hierarchy>"""
        self.assertEqual(launcher_wait(xml), (760, 445))
        self.assertIsNone(launcher_wait(xml.replace("Pixel Launcher", "Lockpick Lords")))
        self.assertIsNone(launcher_wait(xml.replace('package="android"', 'package="game"')))
        self.assertIsNone(launcher_wait(xml.replace('text="Wait"', 'text="Other"')))
