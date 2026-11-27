import Base

type Host is Data:
  Adri{}
  T14{}

type User is Data:
  Adrifadilah{}
  Adrioui{}

type Aspect is Data:
  Base{}
  Network{}
  Darwin{}
  Desktop{}
  Herdr{}
  Dev{}
  Security{}
  Shell{}
  UserAdrifadilah{}
  UserAdrioui{}

type ClassKey is Data:
  Os{}
  Nixos{}
  DarwinCls{}
  HomeManager{}
  UserCls{}

type SandboxMode is Data:
  Off{}
  Relaxed{}
  Strict{}

# Den entity ownership: every user belongs to exactly one host.
def owner_host(u: User) -> Host:
  match u:
    case Adrifadilah{}:
      Adri{}
    case Adrioui{}:
      T14{}

def host_eq(a: Host, b: Host) -> Bool:
  match a b:
    case Adri{} Adri{}:
      True{}
    case T14{} T14{}:
      True{}
    case _ _:
      False{}

def user_lands_on(u: User, h: Host) -> Bool:
  match u h:
    case Adrifadilah{} Adri{}:
      True{}
    case Adrioui{} T14{}:
      True{}
    case _ _:
      False{}

# Den scope classification (#694 hygiene).
def is_user_scoped_aspect(a: Aspect) -> Bool:
  match a:
    case Dev{}:
      True{}
    case Security{}:
      True{}
    case Shell{}:
      True{}
    case UserAdrifadilah{}:
      True{}
    case UserAdrioui{}:
      True{}
    case _:
      False{}

def is_os_class(c: ClassKey) -> Bool:
  match c:
    case Os{}:
      True{}
    case Nixos{}:
      True{}
    case DarwinCls{}:
      True{}
    case _:
      False{}

# Actual emissions of each aspect in this repository.
def aspect_emits(a: Aspect, c: ClassKey) -> Bool:
  match a c:
    case Base{} Os{}:
      True{}
    case Base{} DarwinCls{}:
      True{}
    case Base{} Nixos{}:
      True{}
    case Network{} Os{}:
      True{}
    case Network{} DarwinCls{}:
      True{}
    case Network{} Nixos{}:
      True{}
    case Network{} HomeManager{}:
      True{}
    case Darwin{} DarwinCls{}:
      True{}
    case Darwin{} HomeManager{}:
      True{}
    case Desktop{} Nixos{}:
      True{}
    case Desktop{} HomeManager{}:
      True{}
    case Herdr{} DarwinCls{}:
      True{}
    case Herdr{} Nixos{}:
      True{}
    case Herdr{} HomeManager{}:
      True{}
    case Dev{} HomeManager{}:
      True{}
    case Security{} HomeManager{}:
      True{}
    case Shell{} HomeManager{}:
      True{}
    case UserAdrifadilah{} HomeManager{}:
      True{}
    case UserAdrioui{} HomeManager{}:
      True{}
    case UserAdrioui{} UserCls{}:
      True{}
    case _ _:
      False{}

def user_aspect_emits_os(+a: Aspect, +c: ClassKey) -> Bool:
  is_user_scoped_aspect(a) && is_os_class(c) && aspect_emits(a, c)

# Admitted class vocabulary under den.flakeModules.strict.
def class_admitted(c: ClassKey) -> Bool:
  match c:
    case Os{}:
      True{}
    case Nixos{}:
      True{}
    case DarwinCls{}:
      True{}
    case HomeManager{}:
      True{}
    case UserCls{}:
      True{}

# Privilege isolation: no non-root user in nix trusted-users or rootful podman.
def has_non_root_trusted_user(h: Host) -> Bool:
  match h:
    case Adri{}:
      False{}
    case T14{}:
      False{}

def podman_root_socket_enabled(h: Host) -> Bool:
  match h:
    case Adri{}:
      False{}
    case T14{}:
      False{}

def user_in_podman_group(u: User) -> Bool:
  match u:
    case Adrifadilah{}:
      False{}
    case Adrioui{}:
      False{}

# Host firewall & Nix sandbox posture.
def nix_sandbox(h: Host) -> SandboxMode:
  match h:
    case Adri{}:
      Relaxed{}
    case T14{}:
      Strict{}

def sandbox_enabled(m: SandboxMode) -> Bool:
  match m:
    case Off{}:
      False{}
    case Relaxed{}:
      True{}
    case Strict{}:
      True{}

def firewall_enabled(h: Host) -> Bool:
  match h:
    case Adri{}:
      True{}
    case T14{}:
      True{}

def tailscale_blanket_trusted(h: Host) -> Bool:
  match h:
    case Adri{}:
      False{}
    case T14{}:
      False{}

# SSH hardening on hosts running sshd.
def sshd_password_auth(h: Host) -> Bool:
  match h:
    case Adri{}:
      False{}
    case T14{}:
      False{}

def sshd_root_login(h: Host) -> Bool:
  match h:
    case Adri{}:
      False{}
    case T14{}:
      False{}

# Credential & MCP hygiene per user.
def gpg_default_ttl(u: User) -> U32:
  match u:
    case Adrifadilah{}:
      1800
    case Adrioui{}:
      1800

def gpg_max_ttl(u: User) -> U32:
  match u:
    case Adrifadilah{}:
      7200
    case Adrioui{}:
      7200

def gpg_allow_preset(u: User) -> Bool:
  match u:
    case Adrifadilah{}:
      False{}
    case Adrioui{}:
      False{}

def mcp_uses_immutable_store_path(u: User) -> Bool:
  match u:
    case Adrifadilah{}:
      True{}
    case Adrioui{}:
      True{}

def shell_exports_ambient_secrets(u: User) -> Bool:
  match u:
    case Adrifadilah{}:
      False{}
    case Adrioui{}:
      False{}

# t14 power & idle lock policy: never suspend, idle-delay = 0.
def t14_idle_delay() -> U32:
  0

def t14_idle_lock_enabled() -> Bool:
  False{}
