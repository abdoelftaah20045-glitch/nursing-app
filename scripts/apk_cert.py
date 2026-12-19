#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
apk_cert.py — يطبع شهادة التوقيع لملف APK.

لماذا ليس `keytool -printcert -jarfile`؟
لأن نسخ الإصدار موقّعة بمخطط v2/v3 فقط (بلا توقيع JAR القديم)، وkeytool
بيقرأ توقيع JAR وحده، فبيطلع فاضي من غير أي خطأ. السكربت هنا بيقرأ
كتلة توقيع APK مباشرة ويطبع بصمة SHA-256.

الاستخدام:
  python3 scripts/apk_cert.py path/to/app.apk
"""

from __future__ import annotations

import struct
import subprocess
import sys
import tempfile
from pathlib import Path

V2_ID = 0x7109871A
V3_ID = 0xF05368C0
MAGIC = b"APK Sig Block 42"


def _lp(buf: bytes, off: int) -> tuple[bytes, int]:
    """يقرأ طولًا 4 بايت ثم القيمة."""
    (n,) = struct.unpack_from("<I", buf, off)
    off += 4
    return buf[off : off + n], off + n


def first_certificate(apk: Path) -> bytes:
    data = apk.read_bytes()
    eocd = data.rfind(b"PK\x05\x06")
    if eocd < 0:
        raise SystemExit("مش ملف APK صالح (مفيش EOCD)")
    (cd_offset,) = struct.unpack_from("<I", data, eocd + 16)
    if data[cd_offset - 16 : cd_offset] != MAGIC:
        raise SystemExit("مفيش كتلة توقيع APK (الملف غير موقّع؟)")
    (size,) = struct.unpack_from("<Q", data, cd_offset - 24)
    start = cd_offset - size - 8

    offset = start + 8
    pairs: dict[int, bytes] = {}
    while offset < cd_offset - 24:
        (length,) = struct.unpack_from("<Q", data, offset)
        (pair_id,) = struct.unpack_from("<I", data, offset + 8)
        pairs[pair_id] = data[offset + 12 : offset + length]
        offset += length

    for pair_id, label in ((V2_ID, "v2"), (V3_ID, "v3")):
        if pair_id not in pairs:
            continue
        signers, _ = _lp(pairs[pair_id], 0)
        signer, _ = _lp(signers, 0)
        signed_data, _ = _lp(signer, 0)
        _, off = _lp(signed_data, 0)          # digests
        certificates, _ = _lp(signed_data, off)
        certificate, _ = _lp(certificates, 0)
        print(f"مخطط التوقيع: {label}")
        return certificate

    raise SystemExit("مفيش توقيع v2 ولا v3")


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit("الاستخدام: apk_cert.py path/to/app.apk")
    apk = Path(sys.argv[1])
    if not apk.is_file():
        raise SystemExit(f"الملف غير موجود: {apk}")
    der = first_certificate(apk)
    with tempfile.NamedTemporaryFile(suffix=".der", delete=False) as handle:
        handle.write(der)
        path = handle.name
    out = subprocess.run(
        ["keytool", "-printcert", "-file", path], capture_output=True, text=True
    )
    text = out.stdout or out.stderr
    for line in text.splitlines():
        if any(
            key in line
            for key in ("Owner:", "Issuer:", "Valid from", "SHA256:", "SHA1:")
        ):
            print(line.rstrip())
    Path(path).unlink(missing_ok=True)


if __name__ == "__main__":
    main()
