{ den, inputs, ... }:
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
          den.aspects.base
          den.aspects.network
          den.aspects.desktop
          den.aspects.herdr
          den.aspects.t14Hardware
        ];

        nixos = {
          system.stateVersion = "26.05";

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "hm-backup";
          };
        };
      };
    };
  };
}
