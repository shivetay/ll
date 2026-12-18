import unittest

from golden import difference
from golden_approval import approved


class Regression(unittest.TestCase):
    def setUp(self):
        self.frame = [7, 2, [[1, "g1", 0, {"cell": [2, 1]}]], False]

    def test_first_field_before_later_missing_frame(self):
        other = [7, 2, [[1, "g1", 0, {"cell": [2, 3]}]], False]
        diff = difference([self.frame, self.frame], [other])
        self.assertEqual((diff["tick"], diff["phase"], diff["actor"]), (7, 2, "g1"))
        self.assertEqual((diff["expected"], diff["actual"]), (1, 3))
        self.assertTrue(diff["field"].endswith(".cell[1]"))

    def test_truncation_and_type(self):
        self.assertEqual(difference([], [self.frame])["tick"], 7)
        self.assertTrue(difference([self.frame], []))
        self.assertTrue(difference({"a": 1}, {"a": True}, "state"))
        self.assertTrue(difference({"a": None}, {}, "state"))
        self.assertIsNone(difference([self.frame], [self.frame]))

    def test_only_owner_and_current_head_with_reason(self):
        sha = "a" * 40
        comment = dict(user=dict(login="Owner", type="User"), body="/accept-golden " + sha)
        check = lambda c, head=sha, body="Golden-Reason: balance": approved(c, "owner", head, body)
        self.assertTrue(check(comment))
        self.assertFalse(check(comment, "b" * 40))
        self.assertFalse(check(comment, body=""))
        self.assertFalse(check(dict(comment, user=dict(login="other", type="User"))))
        self.assertFalse(check(dict(comment, user=dict(login="owner", type="Bot"))))
        self.assertFalse(check(dict(comment, body="quote " + comment["body"])))


if __name__ == "__main__":
    unittest.main()
