import unittest
from unittest import mock

import backfill_apply_links as backfill
from application_links import ApplicationRoute


def route(verified, status):
    return ApplicationRoute(None, "https://example.org", "portal", verified, status,
                            "https://example.org", None, "r", details_status_code=status)


class TransientFailureTests(unittest.TestCase):
    def test_unreachable_page_is_left_untouched(self):
        # Zaman aşımı, güvenlik duvarı ve sunucu hatası "başvuru linki yok"
        # kanıtı değil.
        for status in (None, 403, 429, 503):
            with self.subTest(status=status):
                self.assertTrue(backfill.transient_failure(route(False, status)))

    def test_definitive_results_are_applied(self):
        self.assertFalse(backfill.transient_failure(route(False, 200)))
        self.assertFalse(backfill.transient_failure(route(False, 404)))
        self.assertFalse(backfill.transient_failure(route(True, None)))


class HandVerifiedTests(unittest.TestCase):
    def test_only_hand_verified_direct_links_are_protected(self):
        hand = "Elle kontrol, 22 Aralık 2026"
        for status, evidence, expected in (
            ("verified", hand, True),
            ("guided", hand, False),
            ("verified", "Apply now", False),
            ("verified", None, False),
        ):
            with self.subTest(status=status, evidence=evidence):
                self.assertEqual(backfill.hand_verified({
                    "application_route_status": status,
                    "application_url_evidence": evidence,
                }), expected)

    def test_run_leaves_hand_verified_rows_untouched(self):
        row = {"id": "1", "title": "T", "official_url": "https://example.org/form",
               "details_url": "https://example.org", "application_route_status": "verified",
               "application_url_evidence": "Elle kontrol, 22 Aralık 2026"}
        with mock.patch.object(backfill, "fetch_active", return_value=[row]), \
                mock.patch.object(backfill, "resolve_application_route") as resolve, \
                mock.patch.object(backfill, "patch") as patch, \
                mock.patch("sys.argv", ["x", "--apply"]):
            backfill.main()
        resolve.assert_not_called()
        patch.assert_not_called()


class RestoreMissingTests(unittest.TestCase):
    DAAD = "https://www2.daad.de/deutschland/stipendium/datenbank/en/21148-scholarship-database/?detail=10000220"

    def test_wrongly_hidden_official_page_is_restorable(self):
        row = {"application_route_status": "missing", "review_flag": "application_link_missing",
               "details_url": self.DAAD}
        self.assertTrue(backfill.restorable_missing(row))

    def test_other_states_are_not_touched(self):
        for row in (
            {"application_route_status": "guided", "review_flag": "application_link_missing",
             "details_url": self.DAAD},
            {"application_route_status": "missing", "review_flag": None, "details_url": self.DAAD},
            {"application_route_status": "missing", "review_flag": "application_link_missing",
             "details_url": "https://www.nasilgitmis.com/blog/x"},
        ):
            with self.subTest(row=row):
                self.assertFalse(backfill.restorable_missing(row))
