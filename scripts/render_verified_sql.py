#!/usr/bin/env python3
"""src/data/verified-opportunities.json → docs/sql/131 içindeki kayıt bloğu.

Sitenin yedek listesi ile veritabanına eklenecek kayıtlar tek dosyadan gelir.
JSON değişince çalıştır:  python3 scripts/render_verified_sql.py
130 eski hâliyle duruyor; listenin tamamı 131'de.
Eşit olup olmadığını tests/test_verified_opportunities.py denetler.
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "src/data/verified-opportunities.json"
SQL = ROOT / "docs/sql/131_more_categories_and_opportunities.sql"
BEGIN = "-- <kayitlar> (scripts/render_verified_sql.py üretir; elle düzenleme)"
END = "-- </kayitlar>"


def render(data):
    rows = json.dumps(data["opportunities"], ensure_ascii=False, indent=1)
    if "$kayit$" in rows:
        raise ValueError("Kayıt metni SQL sınırlayıcısını içeriyor")
    return f"{BEGIN}\ninsert into yeni_kayitlar\nselect * from jsonb_populate_recordset(null::yeni_kayitlar, $kayit${rows}$kayit$::jsonb);\n{END}"


def replace_block(sql, block):
    start, end = sql.index(BEGIN), sql.index(END) + len(END)
    return sql[:start] + block + sql[end:]


if __name__ == "__main__":
    block = render(json.loads(DATA.read_text(encoding="utf-8")))
    SQL.write_text(replace_block(SQL.read_text(encoding="utf-8"), block), encoding="utf-8")
    print(f"✓ {SQL.relative_to(ROOT)}")
