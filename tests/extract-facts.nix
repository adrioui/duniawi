{
  lib,
  darwin,
  nixos,
  systems,
  denSystems,
}:
let
  names = ps: lib.unique (lib.sort builtins.lessThan (map lib.getName ps));

  shellName = user: user.shell.pname or (lib.getName user.shell);

  caskNames = config: lib.sort builtins.lessThan (map (c: c.name) config.homebrew.casks);

  serviceFlags = config: flags: lib.mapAttrs (_: path: lib.getAttrFromPath path config) flags;
in
{
  inherit systems denSystems;

  adri = {
    system = darwin.nixpkgs.hostPlatform.system;
    hostName = darwin.networking.hostName;
    primaryUser = darwin.system.primaryUser;
    systemStateVersion = darwin.system.stateVersion;
    homeStateVersion = darwin.home-manager.users.adrifadilah.home.stateVersion;
    user = {
      name = "adrifadilah";
      home = darwin.users.users.adrifadilah.home;
      shell = shellName darwin.users.users.adrifadilah;
    };
    trustedUsers = darwin.nix.settings.trusted-users;
    sessionPath = darwin.home-manager.users.adrifadilah.home.sessionPath;
    homeFiles = lib.sort builtins.lessThan (
      lib.attrNames darwin.home-manager.users.adrifadilah.home.file
    );
    casks = caskNames darwin;
    packages = {
      system = names darwin.environment.systemPackages;
      home = names darwin.home-manager.users.adrifadilah.home.packages;
    };
    services = {
      tailscale = darwin.services.tailscale.enable;
      netbird = darwin.launchd.daemons ? netbird;
    };
  };

  t14 = {
    system = nixos.nixpkgs.hostPlatform.system;
    hostName = nixos.networking.hostName;
    systemStateVersion = nixos.system.stateVersion;
    homeStateVersion = nixos.home-manager.users.adrioui.home.stateVersion;
    user = {
      name = "adrioui";
      uid = nixos.users.users.adrioui.uid;
      gid = nixos.users.groups.adrioui.gid;
      home = nixos.users.users.adrioui.home;
      group = nixos.users.users.adrioui.group;
      shell = shellName nixos.users.users.adrioui;
      extraGroups = lib.sort builtins.lessThan nixos.users.users.adrioui.extraGroups;
    };
    trustedUsers = nixos.nix.settings.trusted-users;
    sessionPath = nixos.home-manager.users.adrioui.home.sessionPath;
    homeFiles = lib.sort builtins.lessThan (lib.attrNames nixos.home-manager.users.adrioui.home.file);
    packages = {
      system = names nixos.environment.systemPackages;
      home = names nixos.home-manager.users.adrioui.home.packages;
    };
    services = serviceFlags nixos {
      tailscale = [
        "services"
        "tailscale"
        "enable"
      ];
      podman = [
        "virtualisation"
        "podman"
        "enable"
      ];
      gnome = [
        "services"
        "desktopManager"
        "gnome"
        "enable"
      ];
      gdm = [
        "services"
        "displayManager"
        "gdm"
        "enable"
      ];
      firewall = [
        "networking"
        "firewall"
        "enable"
      ];
      openssh = [
        "services"
        "openssh"
        "enable"
      ];
      tlp = [
        "services"
        "tlp"
        "enable"
      ];
      pipewire = [
        "services"
        "pipewire"
        "enable"
      ];
      printing = [
        "services"
        "printing"
        "enable"
      ];
      fwupd = [
        "services"
        "fwupd"
        "enable"
      ];
    };
  };
}
