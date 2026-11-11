{ lib, ... }:
{
  den.aspects.herdr = {
    darwin =
      { pkgs, ... }:
      {
        environment.systemPackages = [
          (pkgs.callPackage ../../pkgs/herdr-app.nix { })
          (pkgs.callPackage ../../pkgs/herdr-core.nix { })
        ];
      };

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [
          (pkgs.callPackage ../../pkgs/herdr-core.nix { })
        ];
      };

    homeManager =
      { pkgs, ... }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        home.packages = [
          (pkgs.callPackage ../../pkgs/herdr-app.nix { })
        ];
      };
  };
}
