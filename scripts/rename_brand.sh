#!/usr/bin/env bash
# ============================================================================
# rename_brand.sh — تغيير اسم التطبيق وشعاره من أمر واحد.
#
# الاستخدام:
#   ./scripts/rename_brand.sh "دافونا" "Dafona" --icon path/to/icon_1024.png
#   ./scripts/rename_brand.sh "دافونا" "Dafona" --icon icon.png --mark mark.svg
#   ./scripts/rename_brand.sh "اسم مؤقت" "Temp" --de "..." --es "..." --fr "..."
#
# ماذا يغيّر:
#   - appTitle في ملفات الترجمة الخمسة + الملفات المولّدة منها
#   - android/app/src/main/res/values{,-en}/strings.xml
#   - ios/Runner/Info.plist (CFBundleDisplayName)
#   - كل مقاسات أيقونة أندرويد (عادية + تكيّفية) وأيقونة iOS وشاشة الإقلاع
#
# ماذا لا يغيّر: applicationId / bundle id (حتى تُثبَّت التحديثات فوق النسخة
# الحالية)، ولا الثيم، ولا روابط العودة nursing://auth-callback.
#
# العمل الفعلي في scripts/apply_brand.py — بايثون فقط، بلا حاجة إلى Flutter.
# ============================================================================
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "الاستخدام: $0 \"الاسم العربي\" \"Latin name\" --icon path/to/icon_1024.png [--mark file] [--splash file]" >&2
  exit 2
fi

AR_NAME="$1"
LATIN_NAME="$2"
shift 2

ICON=""; MARK=""; SPLASH=""
DE_NAME=""; ES_NAME=""; FR_NAME=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --icon) ICON="${2:-}"; shift 2 ;;
    --logo) ICON="${2:-}"; shift 2 ;;   # الاسم القديم، للتوافق
    --mark) MARK="${2:-}"; shift 2 ;;
    --splash) SPLASH="${2:-}"; shift 2 ;;
    --de) DE_NAME="${2:-}"; shift 2 ;;
    --es) ES_NAME="${2:-}"; shift 2 ;;
    --fr) FR_NAME="${2:-}"; shift 2 ;;
    *) echo "خيار غير معروف: $1" >&2; exit 2 ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ -z "$ICON" ]]; then
  echo "لازم --icon: صورة 1024×1024 (نفس الصورة بتولّد كل المقاسات)." >&2
  exit 2
fi
if [[ ! -f "$ICON" ]]; then echo "ملف الأيقونة غير موجود: $ICON" >&2; exit 1; fi
if [[ -n "$MARK" && ! -f "$MARK" ]]; then echo "ملف العلامة غير موجود: $MARK" >&2; exit 1; fi
if [[ -n "$SPLASH" && ! -f "$SPLASH" ]]; then echo "ملف شاشة البداية غير موجود: $SPLASH" >&2; exit 1; fi

args=(--ar "$AR_NAME" --latin "$LATIN_NAME" --icon "$ICON")
[[ -n "$MARK" ]] && args+=(--mark "$MARK")
[[ -n "$SPLASH" ]] && args+=(--splash "$SPLASH")
[[ -n "$DE_NAME" ]] && args+=(--de "$DE_NAME")
[[ -n "$ES_NAME" ]] && args+=(--es "$ES_NAME")
[[ -n "$FR_NAME" ]] && args+=(--fr "$FR_NAME")

python3 "$ROOT/scripts/apply_brand.py" "${args[@]}"

echo "== تحقق محلي (لو Flutter متاح) =="
if command -v flutter >/dev/null 2>&1; then
  ( cd "$ROOT/app" && flutter gen-l10n >/dev/null && dart format lib >/dev/null && flutter analyze )
else
  echo "  Flutter غير مثبّت هنا — التحليل والاختبارات بيتولّاهم CI على كل دفعة."
fi

echo "تم. الاسم الآن: $AR_NAME / $LATIN_NAME"
