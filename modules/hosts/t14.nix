{
  den,
  inputs,
  lib,
  ...
}:
{
  den = {
    hosts.x86_64-linux.t14 = {
      hostName = "nixos";
      users.adrioui = {
        uid = 1000;
        gid = 1000;
      };
    };

    aspects = {
      t14Hardware.nixos.imports = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t14
        inputs.nixos-hardware.nixosModules.common-cpu-intel
        ./t14/_hardware.nix
      ];

      t14 = {
        includes = [
          den.aspects.network
          den.aspects.desktop
          den.aspects.herdr
          den.aspects.t14Hardware
          (
            { host, ... }:
            {
              nixos.users.groups = lib.mapAttrs (_: u: { inherit (u) gid; }) (
                lib.filterAttrs (_: u: u.gid != null) host.users
              );
            }
          )
        ];

        nixos =
          { pkgs, ... }:
          {
            system.stateVersion = "26.05";

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
            };

            virtualisation.podman = {
              enable = true;
              dockerCompat = true;
            };

            systemd.sockets.podman.enable = lib.mkForce false;

            # `pasta` (passt) gives each worktree an isolated network namespace.
            environment.systemPackages = [ pkgs.passt ];

            programs.nix-ld.enable = true;
          };
      };
    };
  };
}
