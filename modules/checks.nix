{
  config,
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
    in
    {
      checks = {
        nixfmt = pkgs.runCommand "nixfmt-check" { src = srcForChecks; } ''
          ${pkgs.nixfmt}/bin/nixfmt --check $(find "$src" -name '*.nix' -type f)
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
