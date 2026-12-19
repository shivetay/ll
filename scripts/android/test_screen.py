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
