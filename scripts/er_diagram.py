#!/usr/bin/env python3
"""يبني مخطط العلاقات (ER) من ملفات sql/ نفسها، ثم يرسمه بـ graphviz.

الاستخدام:
    python3 scripts/er_diagram.py            # يكتب docs/er-diagram.dot و docs/er-diagram.png

لا يحتاج أي اتصال بقاعدة البيانات: يقرأ تعريفات الجداول والمفاتيح الأجنبية من SQL.
"""
from __future__ import annotations

import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SQL_DIR = ROOT / "sql"
OUT_DOT = ROOT / "docs" / "er-diagram.dot"
OUT_PNG = ROOT / "docs" / "er-diagram.png"

CREATE_RE = re.compile(r"create table if not exists public\.(\w+)\s*\(", re.IGNORECASE)
FK_RE = re.compile(r"references public\.(\w+)\s*\(", re.IGNORECASE)


def parse_tables() -> dict[str, set[str]]:
    """اسم الجدول -> مجموعة الجداول التي يشير إليها."""
    tables: dict[str, set[str]] = {}
    for path in sorted(SQL_DIR.glob("[0-9][0-9]_*.sql")):
        text = path.read_text(encoding="utf-8")
        # نقرأ كل عبارة create table على حدة حتى نعرف حدود الجدول.
        for match in CREATE_RE.finditer(text):
            name = match.group(1)
            depth = 0
            index = match.end() - 1
            while index < len(text):
                char = text[index]
                if char == "(":
                    depth += 1
                elif char == ")":
                    depth -= 1
                    if depth == 0:
                        break
                index += 1
            body = text[match.end() : index]
            tables.setdefault(name, set()).update(
                fk.lower() for fk in FK_RE.findall(body)
            )
    return tables


def build_dot(tables: dict[str, set[str]]) -> str:
    lines = [
        "digraph er {",
        '  graph [rankdir=LR, fontname="Helvetica", nodesep=0.35, ranksep=0.9, splines=true];',
        '  node [shape=box, style="rounded,filled", fillcolor="#EEF3FA", '
        'fontname="Helvetica", fontsize=11, margin="0.12,0.06"];',
        '  edge [color="#8A9BB5", arrowsize=0.6];',
        "",
    ]
    for name in sorted(tables):
        lines.append(f'  "{name}";')
    lines.append("")
    for name in sorted(tables):
        for target in sorted(tables[name]):
            if target in tables and target != name:
                lines.append(f'  "{name}" -> "{target}";')
    lines.append("}")
    return "\n".join(lines) + "\n"


def main() -> int:
    tables = parse_tables()
    if not tables:
        print("لم أجد أي جدول في sql/", file=sys.stderr)
        return 1
    OUT_DOT.write_text(build_dot(tables), encoding="utf-8")
    subprocess.run(
        ["dot", "-Tpng", "-Gdpi=140", str(OUT_DOT), "-o", str(OUT_PNG)],
        check=True,
    )
    print(f"{len(tables)} جدولًا، والمخطط في {OUT_PNG.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
