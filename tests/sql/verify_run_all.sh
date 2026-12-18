#!/usr/bin/env bash
# ============================================================================
# verify_run_all.sh — يتحقق أن sql/run-all.sql يعمل من أوله لآخره على قاعدة
# فاضية، وأن تنفيذه مرتين متتاليتين لا يفشل (آمن التكرار)، ثم يشغّل كل
# اختبارات الصلاحيات والعزل.
#
# الاستخدام:
#   PGBIN=/path/to/postgres/bin ./tests/sql/verify_run_all.sh
#   DATABASE_URL="postgresql://postgres@127.0.0.1:5432/postgres" ./tests/sql/verify_run_all.sh
# ============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PSQL=${PSQL:-psql}

if [[ -z "${DATABASE_URL:-}" ]]; then
  : "${PGBIN:?set DATABASE_URL or PGBIN}"
  PGDATA=${PGDATA:-/tmp/nursing-pg-runall}
  PORT=${PGPORT:-55433}
  rm -rf "$PGDATA"
  "$PGBIN/initdb" -D "$PGDATA" -U postgres --auth=trust >/dev/null
  "$PGBIN/pg_ctl" -D "$PGDATA" -l "$PGDATA/server.log" \
    -o "-p $PORT -k $PGDATA -c listen_addresses=127.0.0.1" start >/dev/null
  trap '"$PGBIN/pg_ctl" -D "$PGDATA" -m immediate stop >/dev/null 2>&1 || true' EXIT
  DATABASE_URL="postgresql://postgres@127.0.0.1:$PORT/postgres"
fi

run() {
  echo "-- $1"
  $PSQL "$DATABASE_URL" -v ON_ERROR_STOP=1 -q -f "$1"
}

# قاعدة Supabase المصغّرة للاختبار فقط (auth/storage). لا تُشغَّل على Supabase أبدًا.
run "$ROOT/tests/sql/00_shim.sql"

echo
echo "=== تنفيذ run-all.sql مرة واحدة على قاعدة فاضية ==="
run "$ROOT/sql/run-all.sql"

echo
echo "=== تنفيذ run-all.sql مرة ثانية للتأكد أنه آمن التكرار ==="
run "$ROOT/sql/run-all.sql"

echo
echo "=== اختبارات الصلاحيات والعزل ==="
for t in "$ROOT"/tests/sql/[0-9][0-9]_*_test.sql; do
  run "$t"
done
echo
echo "ALL SQL CHECKS PASSED"
