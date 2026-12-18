#!/usr/bin/env bash
# ============================================================================
# rename_brand.sh — تغيير اسم التطبيق من أمر واحد.
#
# الاستخدام:
#   ./scripts/rename_brand.sh "سترنا" "Setrna"
#   ./scripts/rename_brand.sh "سترنا" "Setrna" --logo path/to/logo.png
#   ./scripts/rename_brand.sh "اسم مؤقت" "Temp" --de "..." --es "..." --fr "..."  (لاسم وصفي مترجم)
#
# ماذا يغيّر:
#   - appTitle في ملفات الترجمة الخمسة (ar بالاسم العربي، والباقي بالاسم اللاتيني)
#   - android/app/src/main/res/values/strings.xml وvalues-en/strings.xml
#   - ios/Runner/Info.plist (CFBundleDisplayName)
#   - logo.png في assets/branding لو مرّر --logo، ثم يولّد أيقونات كل المقاسات
#
# ماذا لا يغيّر: applicationId / bundle id (حتى تُثبَّت التحديثات فوق النسخة الحالية).
# ============================================================================
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "الاستخدام: $0 \"الاسم العربي\" \"Latin name\" [--logo path.png]" >&2
  exit 2
fi

AR_NAME="$1"
EN_NAME="$2"
shift 2

LOGO=""
DE_NAME=""; ES_NAME=""; FR_NAME=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --logo) LOGO="${2:-}"; shift 2 ;;
    --de) DE_NAME="${2:-}"; shift 2 ;;
    --es) ES_NAME="${2:-}"; shift 2 ;;
    --fr) FR_NAME="${2:-}"; shift 2 ;;
    *) echo "خيار غير معروف: $1" >&2; exit 2 ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/app"

echo "== تحديث ملفات الترجمة =="
python3 - "$APP" "$AR_NAME" "$EN_NAME" "${DE_NAME:-$EN_NAME}" "${ES_NAME:-$EN_NAME}" "${FR_NAME:-$EN_NAME}" <<'PY'
import json, sys, collections, pathlib

app, ar_name, en_name, de_name, es_name, fr_name = sys.argv[1:7]
values = {'ar': ar_name, 'en': en_name, 'de': de_name, 'es': es_name, 'fr': fr_name}
for lang, name in values.items():
    path = pathlib.Path(app) / 'lib' / 'l10n' / f'app_{lang}.arb'
    data = json.loads(path.read_text(), object_pairs_hook=collections.OrderedDict)
    data['appTitle'] = name
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    print(f"  {path.name}: appTitle = {name}")
PY

echo "== اسم الأيقونة على أندرويد =="
python3 - "$APP" "$AR_NAME" "$EN_NAME" <<'PY'
import sys, pathlib, re
app, ar_name, en_name = sys.argv[1], sys.argv[2], sys.argv[3]
base = pathlib.Path(app) / 'android' / 'app' / 'src' / 'main' / 'res'
for rel, name in (('values/strings.xml', ar_name), ('values-en/strings.xml', en_name)):
    path = base / rel
    text = path.read_text()
    text = re.sub(r'<string name="app_name">.*?</string>',
                  f'<string name="app_name">{name}</string>', text)
    path.write_text(text)
    print(f"  {rel}: {name}")
PY

echo "== اسم التطبيق على iOS =="
python3 - "$APP" "$EN_NAME" <<'PY'
import sys, pathlib, re
app, name = sys.argv[1], sys.argv[2]
path = pathlib.Path(app) / 'ios' / 'Runner' / 'Info.plist'
text = path.read_text()
text = re.sub(r'(<key>CFBundleDisplayName</key>\s*<string>).*?(</string>)',
              rf'\g<1>{name}\g<2>', text, flags=re.S)
path.write_text(text)
print(f"  Info.plist CFBundleDisplayName: {name}")
PY

if [[ -n "$LOGO" ]]; then
  if [[ ! -f "$LOGO" ]]; then echo "ملف الشعار غير موجود: $LOGO" >&2; exit 1; fi
  echo "== استبدال الشعار وتوليد الأيقونات =="
  cp "$LOGO" "$APP/assets/branding/logo.png"
  ( cd "$APP" && dart run flutter_launcher_icons )
fi

echo "== إعادة توليد الترجمة والتحقق =="
( cd "$APP" && "${FLUTTER:-flutter}" gen-l10n >/dev/null && "${DART:-dart}" format lib >/dev/null && "${FLUTTER:-flutter}" analyze )

echo "تم. الاسم الآن: $AR_NAME / $EN_NAME"
