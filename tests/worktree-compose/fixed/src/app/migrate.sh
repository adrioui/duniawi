#!/bin/sh
set -eu

i=0
until pg_isready -h "$PGHOST" -U "$PGUSER" -d "$PGDATABASE" -q; do
  i=$((i + 1))
  [ "$i" -ge 60 ] && { echo "database not ready" >&2; exit 1; }
  sleep 1
done

psql -v ON_ERROR_STOP=1 -q <<SQL
CREATE TABLE IF NOT EXISTS items (id bigserial PRIMARY KEY, marker text NOT NULL);
TRUNCATE items;
INSERT INTO items (marker) SELECT '${MARKER}' FROM generate_series(1, 10000);
SQL
