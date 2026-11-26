{ den, ... }:
{
  den.hosts.aarch64-darwin.adri.users.adrifadilah = { };

  den.aspects.adri = {
    includes = [
      den.aspects.network
      den.aspects.darwin
      den.aspects.herdr
    ];

    darwin =
      { pkgs, ... }:
      {
        system.stateVersion = 6;

        environment.systemPackages = [
          pkgs.alacritty
          pkgs.kitty
        ];
      };
  };
}
