import Base
import ./LAWS.bend as Laws
import ./model.bend as M

def Laws.no_user_scope_os_leak(a, c):
  match a c:
    case M.Base{} _:
      {==}
    case M.Network{} _:
      {==}
    case M.Darwin{} _:
      {==}
    case M.Desktop{} _:
      {==}
    case M.Herdr{} _:
      {==}
    case M.Dev{} M.Os{}:
      {==}
    case M.Dev{} M.Nixos{}:
      {==}
    case M.Dev{} M.DarwinCls{}:
      {==}
    case M.Dev{} M.HomeManager{}:
      {==}
    case M.Dev{} M.UserCls{}:
      {==}
    case M.Security{} M.Os{}:
      {==}
    case M.Security{} M.Nixos{}:
      {==}
    case M.Security{} M.DarwinCls{}:
      {==}
    case M.Security{} M.HomeManager{}:
      {==}
    case M.Security{} M.UserCls{}:
      {==}
    case M.Shell{} M.Os{}:
      {==}
    case M.Shell{} M.Nixos{}:
      {==}
    case M.Shell{} M.DarwinCls{}:
      {==}
    case M.Shell{} M.HomeManager{}:
      {==}
    case M.Shell{} M.UserCls{}:
      {==}
    case M.UserAdrifadilah{} M.Os{}:
      {==}
    case M.UserAdrifadilah{} M.Nixos{}:
      {==}
    case M.UserAdrifadilah{} M.DarwinCls{}:
      {==}
    case M.UserAdrifadilah{} M.HomeManager{}:
      {==}
    case M.UserAdrifadilah{} M.UserCls{}:
      {==}
    case M.UserAdrioui{} M.Os{}:
      {==}
    case M.UserAdrioui{} M.Nixos{}:
      {==}
    case M.UserAdrioui{} M.DarwinCls{}:
      {==}
    case M.UserAdrioui{} M.HomeManager{}:
      {==}
    case M.UserAdrioui{} M.UserCls{}:
      {==}

def Laws.single_host_confinement(u, h):
  match u h:
    case M.Adrifadilah{} M.Adri{}:
      {==}
    case M.Adrifadilah{} M.T14{}:
      {==}
    case M.Adrioui{} M.Adri{}:
      {==}
    case M.Adrioui{} M.T14{}:
      {==}

def Laws.closed_class_vocabulary(c):
  match c:
    case M.Os{}:
      {==}
    case M.Nixos{}:
      {==}
    case M.DarwinCls{}:
      {==}
    case M.HomeManager{}:
      {==}
    case M.UserCls{}:
      {==}

def Laws.root_only_nix_trusted_users(h):
  match h:
    case M.Adri{}:
      {==}
    case M.T14{}:
      {==}

def Laws.rootless_podman_only(h, u):
  match h u:
    case M.Adri{} M.Adrifadilah{}:
      {==}
    case M.Adri{} M.Adrioui{}:
      {==}
    case M.T14{} M.Adrifadilah{}:
      {==}
    case M.T14{} M.Adrioui{}:
      {==}

def Laws.host_firewall_and_sandbox(h):
  match h:
    case M.Adri{}:
      {==}
    case M.T14{}:
      {==}

def Laws.sshd_hardened(h):
  match h:
    case M.Adri{}:
      {==}
    case M.T14{}:
      {==}

def Laws.bounded_credentials_and_mcp(u):
  match u:
    case M.Adrifadilah{}:
      {==}
    case M.Adrioui{}:
      {==}

def Laws.t14_idle_lock_disabled():
  {==}
