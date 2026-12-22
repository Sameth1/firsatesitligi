import json
import re
import unittest
from datetime import date

from discovery_gate import VALID_CATEGORIES
from scripts import render_verified_sql as render
from validate_submissions import REVISION_SYSTEM_PROMPT

DATA = json.loads(render.DATA.read_text(encoding="utf-8"))
ROWS = DATA["opportunities"]


class VerifiedOpportunitiesTests(unittest.TestCase):
    def test_sql_matches_json(self):
        sql = render.SQL.read_text(encoding="utf-8")
        self.assertIn(render.render(DATA), sql, "scripts/render_verified_sql.py çalıştırılmalı")

    def test_every_row_has_an_end_date(self):
        # Son tarihsiz kayıt yedek listede sonsuza dek "açık" görünmesin.
        for row in ROWS:
            with self.subTest(row["title"]):
                last_day = date.fromisoformat(row["deadline"] or row["expires_on"])
                self.assertGreater(last_day, date.fromisoformat(DATA["checked_on"]))
                self.assertTrue(row["deadline"] or row["deadline_notes"])

    def test_categories_are_in_step(self):
        # Türler src/lib/categories.ts'te; ikon, SQL ve ajan yönergesi geride kalmasın.
        sql = render.SQL.read_text(encoding="utf-8")
        install = (render.ROOT / "docs/sql/000_fresh_install.sql").read_text(encoding="utf-8")
        for slug in VALID_CATEGORIES:
            with self.subTest(slug):
                self.assertTrue((render.ROOT / f"public/icons/{slug}.webp").exists())
                self.assertIn(f"('{slug}',", sql + install)
                self.assertRegex(REVISION_SYSTEM_PROMPT, rf"\b{slug}\b")
        self.assertLessEqual({r["category_slug"] for r in ROWS}, VALID_CATEGORIES)

    def test_rows_are_complete(self):
        fields = set(re.findall(r"value: '([a-z_]+)'",
                                (render.ROOT / "src/lib/fields.ts").read_text(encoding="utf-8")))
        self.assertEqual(len({r["id"] for r in ROWS}), len(ROWS))
        for row in ROWS:
            with self.subTest(row["title"]):
                self.assertRegex(row["official_url"], r"^https://")
                self.assertRegex(row["details_url"], r"^https://")
                self.assertLessEqual(set(row["target_fields"]), fields | {"all"})
                self.assertIn(row["application_route_status"], ("verified", "guided"))
                self.assertEqual(row["application_route_status"] == "verified",
                                 row["application_method"] is not None)
                for code in row["host_countries"]:
                    self.assertRegex(code, r"^[A-Z]{2}$")


if __name__ == "__main__":
    unittest.main()
