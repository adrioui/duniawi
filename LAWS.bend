import Base
import ./model.bend as M

# Law 1: User-scoped aspects never emit host OS classes (#694 discipline).
law no_user_scope_os_leak:
  for a: M.Aspect
  for c: M.ClassKey
  {M.user_aspect_emits_os(a, c) == False{} : Bool}

# Law 2: Every user lands on its own declared host and never crosses hosts.
law single_host_confinement:
  for +u: M.User
  for +h: M.Host
  {M.user_lands_on(u, h) == M.host_eq(M.owner_host(u), h) : Bool}

# Law 3: The strict aspect class vocabulary admits every class in the model.
law closed_class_vocabulary:
  for c: M.ClassKey
  {M.class_admitted(c) == True{} : Bool}

# Law 4: No host grants non-root users Nix trusted-users authority.
law root_only_nix_trusted_users:
  for h: M.Host
  {M.has_non_root_trusted_user(h) == False{} : Bool}

# Law 5: Rootful Podman socket is disabled and no user is in the podman group.
law rootless_podman_only:
  for h: M.Host
  for u: M.User
  {(M.podman_root_socket_enabled(h) || M.user_in_podman_group(u)) == False{} : Bool}

# Law 6: Every host enables its firewall, enables Nix sandboxing, and avoids blanket tailscale0 trust.
law host_firewall_and_sandbox:
  for +h: M.Host
  {(M.firewall_enabled(h) && M.sandbox_enabled(M.nix_sandbox(h)) && Bool.not(M.tailscale_blanket_trusted(h))) == True{} : Bool}

# Law 7: sshd disallows password auth and root login on every host.
law sshd_hardened:
  for +h: M.Host
  {(M.sshd_password_auth(h) || M.sshd_root_login(h)) == False{} : Bool}

# Law 8: GPG cache TTLs are bounded (<= 3600s / <= 7200s), no preset passphrase,
# MCP commands use immutable store paths, and shells export no ambient secrets.
law bounded_credentials_and_mcp:
  for +u: M.User
  {(((M.gpg_default_ttl(u) <= 3600 : U32) && (M.gpg_max_ttl(u) <= 7200 : U32)) && (Bool.not(M.gpg_allow_preset(u)) && M.mcp_uses_immutable_store_path(u) && Bool.not(M.shell_exports_ambient_secrets(u)))) == True{} : Bool}

# Law 9: t14 keeps idle screen lock disabled (idle-delay = 0).
law t14_idle_lock_disabled:
  {(U32.is_eq(M.t14_idle_delay(), 0) && Bool.not(M.t14_idle_lock_enabled())) == True{} : Bool}
