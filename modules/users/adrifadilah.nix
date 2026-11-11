{ den, ... }:
{
  den.aspects.adrifadilah = {
    includes = [
      den.aspects.dev
      den.aspects.security
      den.aspects.shell
      den.batteries.host-aspects
    ];

    homeManager.home.stateVersion = "23.11";
  };
}
