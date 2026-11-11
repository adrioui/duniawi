{ den, ... }:
{
  den.hosts.aarch64-darwin.adri.users.adrifadilah = { };

  den.aspects.adri = {
    includes = [
      den.aspects.base
      den.aspects.network
      den.aspects.darwin
      den.aspects.herdr
    ];

    darwin.system.stateVersion = 6;
  };
}
