# Agent Guidance

## Bend

When using Bend:

- run `bend guide` to learn it
- use `LAWS.bend` to keep important rules
- run `bend PROOF.bend` before committing
- parallelize the code whenever possible
- never weaken or delete a law in `LAWS.bend` without explicit user instruction

## Den & Nix

- Strictly adhere to idiomatic Den: keep `inputs.den.flakeModules.strict` enabled, declare aspect class keys in `modules/defaults.nix`, use `den.batteries.inputs'` (never `inputs.<x>.packages.${pkgs.stdenv.hostPlatform.system}`), and never use deprecated shims (`den.ctx`, `den.stages`, `den.lib.perHost`/`perUser`/`perHome`).
- Maintain strict scope separation (#694 hygiene): user-scoped aspects (`dev`, `security`, `shell`, `adrifadilah`, `adrioui`) must never emit `os`, `nixos`, or `darwin` classes; account config uses the `user` class (`user-to-host`).
- Keep a single `nixpkgs` pin and minimal, DRY `pkgs/` derivations.
- Do not reintroduce removed tools (`amp`, `zellij`, `orbstack`); use rootless `podman` only.

## Security & Host Policy

- `nix.settings.trusted-users` must stay `[ "root" ]` on all hosts.
- `t14`: rootful `podman.socket` disabled, no user in `podman` group, `sshd` key-only (`PasswordAuthentication = false`, `KbdInteractiveAuthentication = false`, `PermitRootLogin = "no"`, `AllowUsers` derived from `host.users`), `tailscale0` firewall restricted to TCP/22 (never blanket `trustedInterfaces`), and idle screen lock stays disabled (`idle-delay = 0`, `idle-activation-enabled = false`).
- `adri`: macOS Application Firewall + Stealth Mode enabled, `nix.settings.sandbox = "relaxed"`.
- Both hosts: `gpg-agent` TTLs bounded (`<= 3600` / `<= 7200`, no `allow-preset-passphrase`), MCP commands pinned to immutable `/nix/store/` paths, no ambient Keychain secret exports in `~/.zshrc`.

## Commits & Verification

- Use `main` branch.
- Every commit must be atomic and strictly follow Conventional Commits with a subject line only (no commit body/description).
- Before committing, all local checks must pass:
  - `bend PROOF.bend`
  - `nix flake check --no-write-lock-file --no-update-lock-file`
