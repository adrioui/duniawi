_: {
  den.aspects.adrioui = {
    homeManager.home.stateVersion = "26.05";

    user =
      { user, ... }:
      {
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
}
