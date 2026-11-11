{ den, ... }:
{
  den.aspects.adrioui = {
    includes = [
      den.aspects.dev
      den.aspects.security
      den.aspects.shell
      den.batteries.host-aspects
    ];

    homeManager.home.stateVersion = "26.05";

    nixos =
      { user, ... }:
      {
        users.groups.${user.userName}.gid = user.gid;

        users.users.${user.userName} = {
          inherit (user) uid;
          group = user.userName;
          description = "Adri Fadilah";
          extraGroups = [
            "podman"
            "video"
            "render"
          ];
        };
      };
  };
}
