{ inputs, ... }:
{
  den.aspects.base = {
    includes = [
      (
        { host, ... }:
        {
          os.nix.settings.trusted-users = builtins.attrNames host.users;
        }
      )
    ];

    os = {
      nix = {
        channel.enable = false;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          show-trace = true;
          log-lines = 50;
          extra-substituters = [ "https://pi.cachix.org" ];
          extra-trusted-public-keys = [
            "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
          ];
        };
        registry.nixpkgs.flake = inputs.nixpkgs;
        nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
        gc = {
          automatic = true;
          options = "--delete-older-than 14d";
        };
        optimise.automatic = true;
      };

      system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
      home-manager.backupFileExtension = "hm-backup";
    };

    darwin.nix.settings = {
      extra-substituters = [ "https://ibis.cachix.org" ];
      extra-trusted-public-keys = [
        "ibis.cachix.org-1:tKNWCdKmBXJFK1JE/SnA41z7U7XPFOnB7Nw0vLKXaLA="
      ];
    };

    nixos.nix.settings = {
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };
}
