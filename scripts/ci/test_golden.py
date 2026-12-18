import unittest
from unittest.mock import patch

import golden_approval as gate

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


class ApprovalGate(unittest.TestCase):
    @patch.dict("os.environ", dict(HEAD_SHA="a" * 40, BASE_SHA="main", PR_NUMBER="124",
                                  GITHUB_REPOSITORY_OWNER="owner", BOOTSTRAP=""), clear=True)
    @patch("golden_approval.tree", side_effect=lambda ref: ref)
    @patch("golden_approval.api")
    def test_only_the_matching_open_pr_can_authorize_changes(self, api, tree):
        pr = dict(number=124, state="open", head={"sha": "a" * 40}, base={"ref": "main"},
                  body="Golden-Reason: balance")
        comment = dict(user=dict(login="owner", type="User"), body="/accept-golden " + "a" * 40)
        for other in ([], [dict(pr, number=125)], [dict(pr, state="closed")],
                      [dict(pr, head={"sha": "b" * 40})], [dict(pr, base={"ref": "dev"})]):
            api.return_value = other
            with self.assertRaises(SystemExit):
                gate.main()
        api.side_effect = [[pr], [comment]]
        gate.main()

    @patch.dict("os.environ", dict(HEAD_SHA="a" * 40, BASE_SHA="main", BOOTSTRAP="1",
                                  GITHUB_REPOSITORY_OWNER="owner"), clear=True)
    @patch("golden_approval.tree", side_effect=[gate.INITIAL, "old", "new", "old", "same", "same"])
    @patch("golden_approval.api", return_value=[])
    def test_only_pinned_bootstrap_or_unchanged_tree_passes_without_pr(self, api, tree):
        gate.main()
        with self.assertRaises(SystemExit):
            gate.main()
        gate.main()
        api.assert_called_once()


if __name__ == "__main__":
    unittest.main()
