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
in
{
  perSystem =
    { pkgs, ... }:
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
      };

      devShells.default = pkgs.mkShell {
        packages = [
          pkgs.actionlint
          pkgs.deadnix
          pkgs.flake-checker
          pkgs.gitleaks
          pkgs.nixfmt-tree
          pkgs.statix
        ];
      };

      formatter = pkgs.nixfmt-tree;
    };
}
