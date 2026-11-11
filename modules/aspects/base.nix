{ inputs, ... }:
let
  common = _: {
    nix = {
      settings = {
        show-trace = true;
        log-lines = 50;
      };

      gc = {
        automatic = true;
        options = "--delete-older-than 14d";
      };

      optimise.automatic = true;
    };

    system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  };
in
{
  den.aspects.base = {
    os = {
      imports = [ common ];

      nix = {
        channel.enable = false;
        settings.experimental-features = [
          "nix-command"
          "flakes"
        ];
        registry.nixpkgs.flake = inputs.nixpkgs;
        nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
      };
    };

    darwin.nix.settings = {
      extra-substituters = [
        "https://ibis.cachix.org"
        "https://pi.cachix.org"
      ];
      extra-trusted-public-keys = [
        "ibis.cachix.org-1:tKNWCdKmBXJFK1JE/SnA41z7U7XPFOnB7Nw0vLKXaLA="
        "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
      ];

      trusted-users = [ "adrifadilah" ];
    };

    nixos.nix.settings = {
      extra-substituters = [
        "https://cache.numtide.com"
        "https://pi.cachix.org"
      ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
      ];

      trusted-users = [ "adrioui" ];
    };
  };
}
