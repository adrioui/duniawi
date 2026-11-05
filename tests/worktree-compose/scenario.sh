#!/usr/bin/env bash
# Worktree Compose isolation scenario.
#   scenario.sh broken [n]      reproduce the shared-project failure
#   scenario.sh fixed  [n]      run n isolated stacks, assert cross-project safety
#   scenario.sh lifecycle       kill -9 during up, then assert clean teardown
#
# Requires a Docker-compatible socket with Compose v2:
#   DOCKER_HOST=unix:///run/user/1000/podman/podman.sock
#   COMPOSE=/nix/store/.../bin/docker-compose
set -uo pipefail

MODE=${1:?usage: scenario.sh broken|fixed|lifecycle [count]}
COUNT=${2:-2}
ROOT=$(cd "$(dirname "$0")" && pwd)
COMPOSE=${COMPOSE:-docker-compose}
export DOCKER_HOST=${DOCKER_HOST:-unix:///run/user/1000/podman/podman.sock}
RUN=$(mktemp -d /tmp/wtc.XXXXXX)
PFX="wtc$(date +%s)"

fail() {
  printf 'ASSERT_FAIL: %s\n' "$*" >&2
  exit 1
}
ok() { printf 'ASSERT_OK: %s\n' "$*"; }
log() { printf '\n### %s\n' "$*"; }

compose() { "$COMPOSE" "$@"; }

cleanup() {
  set +e
  for i in $(seq 1 "$COUNT"); do
    compose -p "${PFX}-wt${i}" -f "$RUN/wt${i}/src/backend/compose.yaml" down -v --remove-orphans >/dev/null 2>&1
  done
  compose -p backend -f "$RUN/wt1/src/backend/compose.yaml" down -v --remove-orphans >/dev/null 2>&1
  podman network rm -f wtc-net >/dev/null 2>&1
  podman volume rm -f wtc-db-data >/dev/null 2>&1
  rm -rf "$RUN"
}
trap cleanup EXIT

prepare() {
  local i
  for i in $(seq 1 "$COUNT"); do
    mkdir -p "$RUN/wt$i"
    cp -a "$ROOT/$MODE/." "$RUN/wt$i/"
  done
}

derived_project() {
  compose -f "$1" config 2>/dev/null | sed -n 's/^name: //p' | head -1
}

build_one() { # worktree-dir [compose args...]
  local dir=$1
  shift
  (cd "$dir/src/backend" && compose "$@" build >/dev/null)
}

up() { # worktree-dir marker [compose args...]
  local dir=$1 marker=$2
  shift 2
  (cd "$dir/src/backend" && MARKER="$marker" compose "$@" up -d --no-build)
}

host_port() { # project service container-port
  compose -p "$1" port "$2" "$3" 2>/dev/null | sed 's/.*://'
}

wait_api() { # host-port expected-body [seconds]
  local port=$1 expected=$2 timeout=${3:-240} body i
  for ((i = 0; i < timeout; i++)); do
    if body=$(curl -fsS --max-time 2 "http://127.0.0.1:$port/" 2>/dev/null); then
      [[ "$body" == "$expected" ]] && return 0
      printf 'unexpected body on %s: %s\n' "$port" "$body" >&2
      return 1
    fi
    sleep 1
  done
  return 1
}

rss_for() { # project
  podman stats --no-stream --format '{{.Name}} {{.MemUsage}}' 2>/dev/null |
    grep "^$1" | awk '{print $2}' | tr '\n' ',' || true
}

disk_for() { # project
  local mp
  mp=$(podman volume inspect "$1_db-data" --format '{{.Mountpoint}}' 2>/dev/null) || return 0
  podman unshare du -sm "$mp" 2>/dev/null | awk '{print $1}'
}

ports_for() { # p1 p2 ...
  local p
  for p in "$@"; do ss -ltn 2>/dev/null | awk -v p=":$p" '$4 ~ p {print $4}'; done
}

broken() {
  log "broken: two worktrees, default project name"
  prepare
  podman network create wtc-net >/dev/null 2>&1 || true
  podman volume create wtc-db-data >/dev/null 2>&1 || true

  local p1 p2 before after rc projects
  build_one "$RUN/wt1" || fail "build wt1"
  build_one "$RUN/wt2" || fail "build wt2"
  p1=$(derived_project "$RUN/wt1/src/backend/compose.yaml")
  p2=$(derived_project "$RUN/wt2/src/backend/compose.yaml")
  echo "derived_project_wt1=${p1:-unset}"
  echo "derived_project_wt2=${p2:-unset}"
  [[ -n "$p1" && "$p1" == "$p2" ]] || fail "expected both worktrees to derive the same project"

  up "$RUN/wt1" wt-a || fail "first up failed"
  wait_api 3014 "wt-a:10000" || fail "first api did not answer"
  before=$(curl -fsS --max-time 2 http://127.0.0.1:3014/)
  echo "marker_after_wt1=${before}"

  set +e
  up "$RUN/wt2" wt-b >/tmp/wtc-second-up.log 2>&1
  rc=$?
  set -e
  echo "second_up_rc=${rc}"
  sed -n '1,6p' /tmp/wtc-second-up.log

  sleep 2
  after=$(curl -fsS --max-time 2 http://127.0.0.1:3014/ 2>/dev/null || echo down)
  echo "marker_after_wt2=${after}"

  projects=$(podman ps -a --filter label=com.docker.compose.project --format '{{.Label "com.docker.compose.project"}}' |
    sort -u | tr '\n' ',' | sed 's/,$//')
  echo "compose_projects=${projects}"
  echo "api_containers=$(podman ps -a --filter name=wtc-api --format '{{.Names}}' | tr '\n' ',')"

  (cd "$RUN/wt1/src/backend" && compose down -v --remove-orphans >/dev/null 2>&1)
  sleep 2
  if curl -fsS --max-time 2 http://127.0.0.1:3014/ >/dev/null 2>&1; then
    fail "wt2 survived down in wt1; the failure did not reproduce"
  fi
  ok "down in wt1 removed every container of the shared project"
  [[ "$projects" == "$p1" ]] || fail "expected exactly one project, got ${projects}"
  ok "two worktrees shared one project (${p1})"
  echo "RESULT=BROKEN_REPRODUCED"
}

fixed() {
  log "fixed: ${COUNT} worktrees, explicit project names"
  prepare

  local i p port t0 t1 body start_ms down_ms vol_before vol_after
  local -a ports projects
  volsize() { podman unshare du -sm "$HOME/.local/share/containers/storage/volumes" 2>/dev/null | awk '{print $1}'; }
  vol_before=$(volsize)
  for i in $(seq 1 "$COUNT"); do
    build_one "$RUN/wt$i" -p "${PFX}-wt${i}" || fail "build wt${i}"
  done
  for i in $(seq 1 "$COUNT"); do
    p="${PFX}-wt${i}"
    projects+=("$p")
    t0=$(date +%s%N)
    up "$RUN/wt$i" "wt-${i}" -p "$p" || fail "up ${p} failed"
    ports+=("$(host_port "$p" api 3000)")
    wait_api "${ports[$((i - 1))]}" "wt-${i}:10000" || fail "api ${p} did not answer"
    t1=$(date +%s%N)
    printf 'START %s %sms\n' "$p" "$(((t1 - t0) / 1000000))"
  done

  for i in $(seq 1 "$COUNT"); do
    body=$(curl -fsS --max-time 2 "http://127.0.0.1:${ports[$((i - 1))]}/")
    [[ "$body" == "wt-${i}:10000" ]] || fail "wt${i} returned ${body}"
    ok "wt${i} on port ${ports[$((i - 1))]} returned ${body}"
  done

  local all_ports
  all_ports=$(
    IFS=,
    echo "${ports[*]}"
  )
  echo "HOST_PORTS=${all_ports}"
  echo "RSS=$(rss_for "$PFX")"
  vol_after=$(volsize)
  echo "VOLUMES_MB_BEFORE=${vol_before:-0}"
  echo "VOLUMES_MB_AFTER=${vol_after:-0}"
  echo "VOLUMES_MB_DELTA=$((${vol_after:-0} - ${vol_before:-0}))"
  echo "DISK_MB=$(disk_for "${PFX}-wt1")"
  echo "PORTS_ON_HOST=$(ports_for "${ports[@]}" | tr '\n' ',')"

  log "one project down"
  t0=$(date +%s%N)
  compose -p "${PFX}-wt1" -f "$RUN/wt1/src/backend/compose.yaml" down --remove-orphans >/dev/null 2>&1
  t1=$(date +%s%N)
  printf 'TEARDOWN_ONE_MS=%s\n' "$(((t1 - t0) / 1000000))"

  if ((COUNT >= 2)); then
    body=$(curl -fsS --max-time 2 "http://127.0.0.1:${ports[1]}/")
    [[ "$body" == "wt-2:10000" ]] || fail "down of wt1 disturbed wt2 (got ${body})"
    ok "down of wt1 left wt2 serving"
  fi

  local vol_created
  vol_created=$(podman volume inspect "${PFX}-wt1_db-data" --format '{{.CreatedAt}}')
  podman volume exists "${PFX}-wt1_db-data" &&
    ok "wt1 volume retained after down without -v" ||
    fail "wt1 volume disappeared"

  log "restart wt1 keeps its seeded volume"
  up "$RUN/wt1" "wt-1" -p "${PFX}-wt1" >/dev/null || fail "restart wt1 failed"
  local newport
  newport=$(host_port "${PFX}-wt1" api 3000)
  wait_api "$newport" "wt-1:10000" || fail "wt1 did not recover its data"
  [[ "$(podman volume inspect "${PFX}-wt1_db-data" --format '{{.CreatedAt}}')" == "$vol_created" ]] ||
    fail "wt1 volume was recreated"
  ok "wt1 restarted on the same volume, marker data intact, port ${newport}"

  log "full teardown"
  for i in $(seq 1 "$COUNT"); do
    t0=$(date +%s%N)
    compose -p "${PFX}-wt${i}" -f "$RUN/wt${i}/src/backend/compose.yaml" down -v --remove-orphans >/dev/null 2>&1
    t1=$(date +%s%N)
    printf 'TEARDOWN %s %sms\n' "${PFX}-wt${i}" "$(((t1 - t0) / 1000000))"
  done

  sleep 2
  local leftover
  leftover=$(podman ps -a --filter label=com.docker.compose.project --format '{{.Label "com.docker.compose.project"}}' | grep -c "^${PFX}" || true)
  [[ "$leftover" == "0" ]] || fail "leftover containers for ${PFX}"
  leftover=$(podman network ls --format '{{.Name}}' | grep -c "^${PFX}" || true)
  [[ "$leftover" == "0" ]] || fail "leftover networks for ${PFX}"
  leftover=$(podman volume ls --format '{{.Name}}' | grep -c "^${PFX}" || true)
  [[ "$leftover" == "0" ]] || fail "leftover volumes for ${PFX}"
  for port in "${ports[@]}"; do
    if ss -ltn 2>/dev/null | grep -q ":$port "; then
      fail "host port ${port} still bound"
    fi
  done
  ok "no containers, networks, volumes, or ports left"
  echo "RESULT=FIXED_PASS"
}

lifecycle() {
  log "lifecycle: kill -9 during up, then clean"
  MODE=fixed
  COUNT=1
  prepare
  local p="${PFX}-wt1"

  build_one "$RUN/wt1" -p "$p" || fail "build lifecycle"
  (cd "$RUN/wt1/src/backend" && MARKER=wt-1 compose -p "$p" up) >/tmp/wtc-kill.log 2>&1 &
  local pid=$!
  sleep 1
  kill -9 "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  sleep 2
  compose -p "$p" -f "$RUN/wt1/src/backend/compose.yaml" down -v --remove-orphans >/dev/null 2>&1
  sleep 2

  local leftover
  leftover=$(podman ps -a --filter label=com.docker.compose.project="$p" --format '{{.Names}}' | wc -l)
  [[ "$leftover" == "0" ]] || fail "leftover containers after kill"
  leftover=$(podman network ls --format '{{.Name}}' | grep -c "^$p" || true)
  [[ "$leftover" == "0" ]] || fail "leftover network after kill"
  leftover=$(podman volume ls --format '{{.Name}}' | grep -c "^$p" || true)
  [[ "$leftover" == "0" ]] || fail "leftover volume after kill"
  ok "kill -9 during up leaves nothing after down -v"
  echo "RESULT=LIFECYCLE_PASS"
}

case "$MODE" in
  broken) broken ;;
  fixed) fixed ;;
  lifecycle) lifecycle ;;
  *) fail "unknown mode: $MODE" ;;
esac
