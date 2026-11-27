{
  config,
  den,
  inputs,
  lib,
  ...
}:
let
  expected = import ../tests/expected-facts.nix;

  srcForChecks = lib.cleanSourceWith {
    src = inputs.self;
    filter =
      path: _:
      let
        root = "${toString inputs.self}/";
        fullPath = toString path;
        relativePath = lib.removePrefix root fullPath;
      in
      !(
        relativePath == "result"
        || lib.hasPrefix "result-" relativePath
        || lib.hasPrefix ".git/" relativePath
        || lib.hasPrefix ".agents/" relativePath
        || lib.hasPrefix "thoughts/" relativePath
      );
  };

  osClasses = [
    "os"
    "nixos"
    "darwin"
  ];

  # Verify Den composition invariants directly via den.lib.capture:
  # 1. Both host & user captures are non-empty.
  # 2. User-scoped repo aspects emit no host OS classes (#694 clean).
  # 3. User entities stay confined to their own host.
  denGraphChecks =
    let
      adriHost = den.hosts.aarch64-darwin.adri;
      t14Host = den.hosts.x86_64-linux.t14;
      adriUser = adriHost.users.adrifadilah;
      t14User = t14Host.users.adrioui;

      captureHost =
        host: classes:
        den.lib.capture.captureWithPathsWith {
          inherit classes;
          root = den.lib.resolveEntity "host" { inherit host; };
          ctx = { inherit host; };
        };

      captureUser =
        host: user: classes:
        den.lib.capture.captureWithPathsWith {
          inherit classes;
          root = den.lib.resolveEntity "user" { inherit host user; };
          ctx = { inherit host user; };
        };

      adriHostCap = captureHost adriHost [
        "darwin"
        "os"
      ];
      t14HostCap = captureHost t14Host [
        "nixos"
        "os"
      ];
      adriUserCap = captureUser adriHost adriUser [ "homeManager" ];
      t14UserCap = captureUser t14Host t14User [
        "homeManager"
        "user"
      ];

      isNonEmptyDeferred =
        mod:
        let
          isNonEmptyItem = x: builtins.isFunction x || (builtins.isAttrs x && x != { });
          hasContent =
            entry:
            if builtins.isAttrs entry && entry ? imports then
              builtins.any isNonEmptyItem entry.imports
            else
              isNonEmptyItem entry;
        in
        builtins.isFunction mod || builtins.any hasContent (mod.imports or [ ]);

      leakingUserAspects =
        builtins.concatMap
          (
            aspectName:
            builtins.filter (cls: isNonEmptyDeferred (den.aspects.${aspectName}.${cls} or { })) osClasses
          )
          [
            "dev"
            "security"
            "shell"
            "adrifadilah"
            "adrioui"
          ];

      adriPaths = builtins.attrNames (adriHostCap.pathsByClass.darwin // adriHostCap.pathsByClass.os);
      t14Paths = builtins.attrNames (t14HostCap.pathsByClass.nixos // t14HostCap.pathsByClass.os);
      adriHomePaths = builtins.attrNames adriUserCap.pathsByClass.homeManager;
      t14HomePaths = builtins.attrNames t14UserCap.pathsByClass.homeManager;
      t14UserPaths = builtins.attrNames t14UserCap.pathsByClass.user;
    in
    {
      adriHostNonEmpty = adriPaths != [ ];
      t14HostNonEmpty = t14Paths != [ ];
      adriHomeNonEmpty = adriHomePaths != [ ];
      t14HomeNonEmpty = t14HomePaths != [ ];
      t14UserClassRouted = t14UserPaths != [ ];
      baseOsNonEmpty = isNonEmptyDeferred den.aspects.base.os;
      adriouiUserNonEmpty = isNonEmptyDeferred den.aspects.adrioui.user;
      noUserScopeOsLeak = leakingUserAspects == [ ];
      adriConfined = !builtins.any (lib.hasInfix "adrioui") adriPaths;
      t14Confined = !builtins.any (lib.hasInfix "adrifadilah") t14Paths;
    };

  # Independent evaluated security & policy invariants (cannot be silenced by editing expected-facts.nix).
  securityPolicyChecks =
    let
      darwin = inputs.self.darwinConfigurations.adri.config;
      nixos = inputs.self.nixosConfigurations.t14.config;
      adriHm = darwin.home-manager.users.adrifadilah;
      t14Hm = nixos.home-manager.users.adrioui;
      pkgNames = ps: map lib.getName ps;
      banned = [
        "amp-cli"
        "zellij"
        "orbstack"
      ];
      hasAnyBanned = xs: builtins.any (b: builtins.elem b xs) banned;
      gpgBounded =
        g:
        g.defaultCacheTtl <= 3600
        && g.maxCacheTtl <= 7200
        && !(lib.hasInfix "allow-preset-passphrase" g.extraConfig);
      mcpStorePinned =
        hm:
        let
          d = hm.home.activation.piBrowseMcp.data;
        in
        lib.hasInfix "/nix/store/" d && !(lib.hasInfix ''command: "browse"'' d);
    in
    {
      adriTrustedUsersRootOnly = darwin.nix.settings.trusted-users == [ "root" ];
      t14TrustedUsersRootOnly = nixos.nix.settings.trusted-users == [ "root" ];
      adriSandboxEnabled = darwin.nix.settings.sandbox != false;
      t14SandboxEnabled = nixos.nix.settings.sandbox == true;
      adriFirewallEnabled =
        darwin.networking.applicationFirewall.enable == true
        && darwin.networking.applicationFirewall.enableStealthMode == true
        && darwin.networking.applicationFirewall.allowSigned == true
        && darwin.networking.applicationFirewall.allowSignedApp == true;
      t14FirewallEnabled = nixos.networking.firewall.enable == true;
      t14TailscaleNotBlanketTrusted =
        !(builtins.elem "tailscale0" nixos.networking.firewall.trustedInterfaces);
      t14TailscaleOnlySshPort = nixos.networking.firewall.interfaces.tailscale0.allowedTCPPorts == [ 22 ];
      t14SshdHardened =
        nixos.services.openssh.settings.PasswordAuthentication == false
        && nixos.services.openssh.settings.KbdInteractiveAuthentication == false
        && nixos.services.openssh.settings.PermitRootLogin == "no"
        && nixos.services.openssh.settings.MaxAuthTries <= 3
        &&
          nixos.services.openssh.settings.AllowUsers == builtins.attrNames den.hosts.x86_64-linux.t14.users;
      t14PodmanRootlessOnly =
        nixos.systemd.sockets.podman.enable == false
        && !(builtins.elem "podman" nixos.users.users.adrioui.extraGroups);
      adriGpgBounded = gpgBounded adriHm.services.gpg-agent;
      t14GpgBounded = gpgBounded t14Hm.services.gpg-agent;
      adriBrowseMcpStorePinned = mcpStorePinned adriHm;
      t14BrowseMcpStorePinned = mcpStorePinned t14Hm;
      t14IdleLockZero =
        t14Hm.dconf.settings."org/gnome/desktop/session".idle-delay.value == 0
        && t14Hm.dconf.settings."org/gnome/desktop/screensaver".idle-activation-enabled == false;
      t14BootUuidsPreserved =
        nixos.fileSystems."/".device == "/dev/disk/by-uuid/768a42bb-a1ff-4fae-8020-8e6bffd89a4e"
        && nixos.fileSystems."/boot".device == "/dev/disk/by-uuid/44D0-3F20";
      adriNetbirdBootSafe =
        let
          args = darwin.launchd.daemons.netbird.serviceConfig.ProgramArguments;
        in
        builtins.length args == 3
        && builtins.elemAt args 0 == "/bin/sh"
        && builtins.elemAt args 1 == "-c"
        && lib.hasInfix "/bin/wait4path /nix/store" (builtins.elemAt args 2)
        && lib.hasInfix "/bin/mkdir -p /var/run/netbird" (builtins.elemAt args 2);
      noBannedTools =
        !(hasAnyBanned (pkgNames darwin.environment.systemPackages))
        && !(hasAnyBanned (pkgNames adriHm.home.packages))
        && !(hasAnyBanned (map (c: c.name) darwin.homebrew.casks))
        && !(hasAnyBanned (pkgNames nixos.environment.systemPackages))
        && !(hasAnyBanned (pkgNames t14Hm.home.packages));
    };
in
{
  perSystem =
    { inputs', pkgs, ... }:
    let
      actual = import ../tests/extract-facts.nix {
        inherit (pkgs) lib;
        inherit (config) systems;
        denSystems = config.den.systems;
        darwin = inputs.self.darwinConfigurations.adri.config;
        nixos = inputs.self.nixosConfigurations.t14.config;
      };

      expectedFile = pkgs.writeText "expected-facts.json" (builtins.toJSON expected);
      actualFile = pkgs.writeText "actual-facts.json" (builtins.toJSON actual);
      graphFile = pkgs.writeText "den-graph.json" (builtins.toJSON denGraphChecks);
      graphFailures = lib.filterAttrs (_: ok: !ok) denGraphChecks;
      securityFile = pkgs.writeText "security-policy.json" (builtins.toJSON securityPolicyChecks);
      securityFailures = lib.filterAttrs (_: ok: !ok) securityPolicyChecks;
      bendPkg = inputs'.bend.packages.default;
    in
    {
      checks = {
        nixfmt = pkgs.runCommand "nixfmt-check" { src = srcForChecks; } ''
          find "$src" -name '*.nix' -type f -exec ${pkgs.nixfmt}/bin/nixfmt --check {} +
          touch "$out"
        '';

        deadnix = pkgs.runCommand "deadnix-check" { src = srcForChecks; } ''
          ${pkgs.deadnix}/bin/deadnix --fail "$src"
          touch "$out"
        '';

        statix = pkgs.runCommand "statix-check" { src = srcForChecks; } ''
          ${pkgs.statix}/bin/statix check "$src"
          touch "$out"
        '';

        fact-contract = pkgs.runCommand "fact-contract" { } ''
          ${pkgs.diffutils}/bin/diff -u ${expectedFile} ${actualFile}
          touch "$out"
        '';

        den-graph = pkgs.runCommand "den-graph-check" { } ''
          cat ${graphFile}
          ${lib.optionalString (graphFailures != { }) ''
            echo "FAILED den-graph invariants: ${builtins.toJSON graphFailures}" >&2
            exit 1
          ''}
          touch "$out"
        '';

        security-lint = pkgs.runCommand "security-lint" { src = srcForChecks; } ''
          set -euo pipefail
          cat ${securityFile}
          ${lib.optionalString (securityFailures != { }) ''
            echo "FAILED security-policy invariants: ${builtins.toJSON securityFailures}" >&2
            exit 1
          ''}

          rg="${pkgs.ripgrep}/bin/rg"

          # Forbid deprecated/non-idiomatic Den surfaces and legacy multi-nixpkgs shims.
          if "$rg" -n 'den\.ctx\b|den\.stages\b|den\.lib\.per(Host|User|Home)\b|extraSpecialArgs|nixpkgs-stable|nixpkgs-cli|sops-nix' "$src/modules" -g '!checks.nix'; then
            echo "FAILED: forbidden deprecated Den or legacy Nix surface found in modules/" >&2
            exit 1
          fi

          # Enforce den.batteries.inputs' instead of manual hostPlatform.system indexing on flake inputs.
          if "$rg" -n 'inputs\.[a-zA-Z0-9_-]+\.packages\.\$\{pkgs\.stdenv\.hostPlatform\.system\}' "$src/modules"; then
            echo "FAILED: use inputs' (den.batteries.inputs') instead of inputs.<name>.packages.<system>" >&2
            exit 1
          fi

          # Forbid ambient secret exports in shell aspect.
          if "$rg" -n 'export [A-Z0-9_]*(API_KEY|TOKEN|SECRET)=' "$src/modules/aspects/shell.nix"; then
            echo "FAILED: ambient secret export in modules/aspects/shell.nix" >&2
            exit 1
          fi

          # Forbid removed tools from sneaking back into modules/ or pkgs/.
          if "$rg" -n '\b(amp-cli|ampOfficialModes|zellij|orbstack)\b' "$src/modules" "$src/pkgs" -g '!checks.nix'; then
            echo "FAILED: banned tool reference found" >&2
            exit 1
          fi

          # Secret scan over tracked flake source.
          ${pkgs.gitleaks}/bin/gitleaks detect --no-git --source "$src" --redact

          touch "$out"
        '';

        bend-proofs = pkgs.runCommand "bend-proofs-check" { src = srcForChecks; } ''
          set -euo pipefail
          work="$TMPDIR/bend"
          mkdir -p "$work"
          cp "$src/model.bend" "$src/LAWS.bend" "$src/PROOF.bend" "$work/"
          out_log="$(HOME="$TMPDIR" ${bendPkg}/bin/bend --check-only "$work/PROOF.bend" 2>&1)"
          printf '%s\n' "$out_log"
          printf '%s\n' "$out_log" | grep -q "ALL PROOFS CHECK"
          touch "$out"
        '';
      };

      devShells.default = pkgs.mkShell {
        packages = [
          bendPkg
          pkgs.deadnix
          pkgs.flake-checker
          pkgs.gitleaks
          pkgs.nixfmt-tree
          pkgs.ripgrep
          pkgs.statix
        ];

        shellHook = ''
          git config core.hooksPath .githooks 2>/dev/null || true
        '';
      };

      formatter = pkgs.nixfmt-tree;
    };
}
