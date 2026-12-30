import json
import unittest
from unittest.mock import Mock, patch

import backfill_summary_tr as bf


class SummaryModelFallbackTest(unittest.TestCase):
    OPP = {"title": "X", "eligibility_notes": "18-30 years", "funding_notes": "food"}
    GOOD = (json.dumps({
        "summary_tr": "Romanya'da on iki ay süren gönüllülük projesi.",
        "eligibility_notes_tr": "18-30 yaş arası gençler başvurabilir.",
        "funding_notes_tr": "Yemek ve konaklama karşılanır.",
    }), "stop")

    def test_empty_answer_moves_on_to_the_next_model(self):
        with patch.object(bf, "_chat", side_effect=[("", "length"), self.GOOD]) as chat:
            summary, elig, funding = bf.generate(self.OPP, "Gönüllülük")
        self.assertTrue(summary and elig and funding)
        self.assertEqual([c.args[1] for c in chat.call_args_list], bf.SUMMARY_MODELS[:2])

    def test_all_models_empty_returns_none(self):
        with patch.object(bf, "_chat", return_value=("", "length")):
            self.assertEqual(bf.generate(self.OPP, None), (None, None, None))

    def test_unreachable_model_is_not_waited_for_again(self):
        def post(messages, *, prefer, fallback, **_):
            calls.append((prefer, fallback))
            if prefer == bf.SUMMARY_MODELS[0]:
                return None
            res = Mock(status_code=200)
            res.json.return_value = {"choices": [
                {"message": {"content": self.GOOD[0]}, "finish_reason": "stop"}]}
            return res

        calls = []
        with patch.object(bf, "_UNREACHABLE", set()), \
                patch.object(bf.vs, "post_chat", side_effect=post):
            self.assertTrue(bf.generate(self.OPP, None)[0])
            self.assertTrue(bf.generate(self.OPP, None)[0])
        first, second = bf.SUMMARY_MODELS[:2]
        self.assertEqual(calls, [(first, False), (second, False), (second, False)])


if __name__ == "__main__":
    unittest.main()
