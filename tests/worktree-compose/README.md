# Per-worktree Compose isolation

Reproduces the failure that makes two worktrees of one repository collide when
they run the same Compose stack, then proves the smallest fix.

The `broken` fixture mirrors the real files under
`~/.herdr/worktrees/*/*/src`: `include`, fixed `container_name`, an
`external: true` network and volume, fixed host ports, a `build` service, and
`develop.watch`. The `fixed` fixture has the same services with the three
project-scoping fixes applied.

## What differs

| Shared object | broken | fixed |
| --- | --- | --- |
| project name | derived from `src/backend` on both worktrees | `-p` per worktree |
| `container_name` | `wtc-db`, `wtc-api`, `wtc-cache` | removed |
| project network | `external: true` `wtc-net` | Compose project network |
| database volume | `external: true` `wtc-db-data` | `<project>_db-data` |
| host ports | `3014:3000`, `5400:5432`, `6379:6379` | `127.0.0.1::3000`, `127.0.0.1::5432`, `127.0.0.1::6379` |

## Run it

Requires a Docker-compatible socket and Compose v2. On t14:

```sh
export DOCKER_HOST=unix:///run/user/1000/podman/podman.sock
export COMPOSE=/nix/store/.../bin/docker-compose

bash scenario.sh broken 2   # expects RESULT=BROKEN_REPRODUCED
bash scenario.sh fixed 2    # expects RESULT=FIXED_PASS
bash scenario.sh lifecycle  # expects RESULT=LIFECYCLE_PASS
```

`fixed N` starts `N` worktrees, asserts that each API returns its own marker
from its own database, tears one down and checks the other, restarts it on the
same volume, then proves no containers, networks, volumes, or ports remain.

The flake check runs the same three modes in a VM:

```sh
nix build .#checks.x86_64-linux.worktree-compose
```

## Bend model

`bend/` holds the naming rules as Bend laws:

```sh
bend bend/PROOF.bend   # ALL PROOFS CHECK
bend bend/model.bend   # wt-a_default, wt-b_default
```

Bend cannot spawn processes, so it proves the naming invariants while
`scenario.sh` runs the actual daemons.

## Observed on t14

| Mode | Result |
| --- | --- |
| broken, 2 worktrees | both derive project `backend`; the second `up` recreates the first stack and the API switches from `wt-a` to `wt-b`; `down` in either removes both |
| fixed, 1 worktree | start 5.2 s, teardown 10.8 s, RSS 29.5 MB, disk 47 MB, 1 host port |
| fixed, 2 worktrees | starts 5.0 s and 5.0 s, teardown 10.8 s each, RSS 57 MB, disk 92 MB, 2 host ports |
| fixed, 3 worktrees | starts 4.5 s, 6.4 s, 8.0 s, teardown 11 s each, RSS 84 MB, 3 host ports |
| lifecycle | `kill -9` during `up`, then `down -v`: no containers, networks, or volumes remain |
