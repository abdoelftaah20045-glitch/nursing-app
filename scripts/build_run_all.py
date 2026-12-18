#!/usr/bin/env python3
"""يبني sql/run-all.sql من ملفات sql/ المرقّمة، بنفس ترتيب أسمائها، داخل معاملة واحدة."""
from __future__ import annotations

import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
SQL_DIR = ROOT / "sql"
OUT = SQL_DIR / "run-all.sql"

HEADER = """-- ============================================================================
-- run-all.sql — كل ميجريشنات قاعدة البيانات في ملف واحد.
--
-- هذا الملف مُولَّد من ملفات sql/ المرقّمة، بنفس ترتيبها، داخل معاملة واحدة.
-- لا تعدّله يدويًا؛ عدّل الملف المرقّم ثم أعد التوليد:
--     python3 scripts/build_run_all.py
--
-- التنفيذ على مشروع Supabase جديد: الصق الملف كاملًا في SQL Editor ثم Run.
-- كل الجداول والدوال والسياسات آمنة التكرار: تنفيذ الملف مرتين لا يُنشئ تكرارًا.
-- الملفات المرقّمة تبقى في sql/ للمراجعة وللتحقق من أي خطأ خطوة بخطوة.
-- ============================================================================

begin;
"""


def main() -> int:
    parts = [HEADER]
    for path in sorted(SQL_DIR.glob("[0-9][0-9]_*.sql")):
        parts.append(f"\n-- ===================== {path.name} =====================\n")
        parts.append(path.read_text(encoding="utf-8").rstrip() + "\n")
    parts.append("\ncommit;\n")
    OUT.write_text("".join(parts), encoding="utf-8")
    print(f"{OUT.relative_to(ROOT)} — {OUT.stat().st_size} بايت")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
