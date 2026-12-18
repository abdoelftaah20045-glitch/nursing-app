#!/usr/bin/env bash
# ============================================================================
# run_all.sh — يطبّق كل ملفات SQL على قاعدة Postgres مؤقتة ثم يشغّل اختبارات
# الصلاحيات (RLS). لا يلمس Supabase ولا يحتاج أي حساب.
#
# الاستخدام:
#   DATABASE_URL="postgresql://postgres@127.0.0.1:5432/postgres" ./tests/sql/run_all.sh
#   PGBIN=/path/to/postgres/bin ./tests/sql/run_all.sh      # يشغّل قاعدة مؤقتة بنفسه
# ============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PSQL=${PSQL:-psql}

if [[ -z "${DATABASE_URL:-}" ]]; then
  : "${PGBIN:?set DATABASE_URL or PGBIN}"
  PGDATA=${PGDATA:-/tmp/nursing-pg-test}
  PORT=${PGPORT:-55432}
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

run "$ROOT/tests/sql/00_shim.sql"
for f in "$ROOT"/sql/[0-9][0-9]_*.sql; do
  run "$f"
done

echo
echo "=== إعادة تشغيل كل الملفات للتأكد أنها آمنة التكرار ==="
run "$ROOT/tests/sql/00_shim.sql"
for f in "$ROOT"/sql/[0-9][0-9]_*.sql; do
  run "$f" >/dev/null
done

echo
echo "=== اختبارات الصلاحيات والعزل ==="
for t in "$ROOT"/tests/sql/[0-9][0-9]_*_test.sql; do
  run "$t"
done
echo
echo "ALL SQL CHECKS PASSED"
