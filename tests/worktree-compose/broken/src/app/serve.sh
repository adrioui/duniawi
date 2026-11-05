#!/bin/sh
set -eu

while true; do
  body=$(psql -tA -c "select marker || ':' || count(*) from items group by marker")
  len=$(printf '%s' "$body" | wc -c)
  printf 'HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: %s\r\n\r\n%s' \
    "$len" "$body" | nc -l -p 3000
done
