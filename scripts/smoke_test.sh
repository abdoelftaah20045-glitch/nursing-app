#!/usr/bin/env bash
# ============================================================================
# smoke_test.sh — اختبار دخان حقيقي على مشروع Supabase.
# يسجّل حسابًا جديدًا، يسجّل الدخول، ثم يقرأ الجداول الأساسية كـauthenticated
# ويتحقق أن الصفوف المزروعة (services / providers / profiles) مقروءة.
#
# الاستخدام:
#   SUPABASE_URL="https://<project>.supabase.co" \
#   SUPABASE_ANON_KEY="<anon key>" ./scripts/smoke_test.sh [email]
#
# لا يطبع أي مفتاح، ولا يكتب شيئًا غير مستخدم اختبار واحد.
# ============================================================================
set -uo pipefail

: "${SUPABASE_URL:?set SUPABASE_URL}"
: "${SUPABASE_ANON_KEY:?set SUPABASE_ANON_KEY}"

EMAIL=${1:-"smoke$(date +%s)@example.com"}
PASSWORD=${SMOKE_PASSWORD:-"SmokeTest123!"}
fail=0

say() { printf '%s\n' "$*"; }
check() { # check <label> <expected_min> <json>
  local label=$1 expected=$2 json=$3 count
  count=$(printf '%s' "$json" | python3 -c 'import sys,json
try:
    data=json.load(sys.stdin)
except Exception:
    print(-1); raise SystemExit
print(len(data) if isinstance(data,list) else -1)' 2>/dev/null)
  if [ "$count" -ge "$expected" ] 2>/dev/null; then
    say "PASS  $label ($count rows)"
  else
    say "FAIL  $label (rows=$count, expected>=$expected)"
    fail=1
  fi
}

say "== signup: $EMAIL"
signup=$(curl -sS -X POST "$SUPABASE_URL/auth/v1/signup" \
  -H "apikey: $SUPABASE_ANON_KEY" -H 'Content-Type: application/json' \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\",\"data\":{\"full_name\":\"Smoke Test\",\"requested_role\":\"patient\"}}")
if printf '%s' "$signup" | grep -q '"id"'; then
  say "PASS  signup created a user"
else
  say "FAIL  signup: $(printf '%s' "$signup" | head -c 200)"
  fail=1
fi

say "== sign-in"
token=$(curl -sS -X POST "$SUPABASE_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $SUPABASE_ANON_KEY" -H 'Content-Type: application/json' \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}" \
  | python3 -c 'import sys,json
try: print(json.load(sys.stdin).get("access_token",""))
except Exception: print("")')

if [ -z "$token" ]; then
  say "BLOCKED  sign-in: no access token (غالبًا 'Email not confirmed')"
  say "         فعّل الدخول: Supabase → Authentication → Providers → Email → Confirm email = OFF"
  exit 2
fi
say "PASS  sign-in returned a session"

auth=(-H "apikey: $SUPABASE_ANON_KEY" -H "Authorization: Bearer $token")

check "services readable"      1 "$(curl -sS "$SUPABASE_URL/rest/v1/services?select=code&limit=50" "${auth[@]}")"
check "service_categories"     1 "$(curl -sS "$SUPABASE_URL/rest/v1/service_categories?select=id&limit=50" "${auth[@]}")"
check "own profile row"        1 "$(curl -sS "$SUPABASE_URL/rest/v1/profiles?select=id&limit=5" "${auth[@]}")"
check "own patient_profiles"   1 "$(curl -sS "$SUPABASE_URL/rest/v1/patient_profiles?select=profile_id&limit=5" "${auth[@]}")"

if [ "$fail" -eq 0 ]; then
  say "SMOKE TEST PASSED"
else
  say "SMOKE TEST FAILED"
fi
exit "$fail"
