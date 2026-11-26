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
    nixSandbox = darwin.nix.settings.sandbox;
    substituters = lib.sort builtins.lessThan darwin.nix.settings.extra-substituters;
    firewall = {
      inherit (darwin.networking.applicationFirewall)
        enable
        enableStealthMode
        allowSigned
        allowSignedApp
        ;
    };
    gpgAgent = {
      inherit (darwin.home-manager.users.adrifadilah.services.gpg-agent)
        defaultCacheTtl
        maxCacheTtl
        extraConfig
        ;
    };
    sessionPath = darwin.home-manager.users.adrifadilah.home.sessionPath;
    sshHosts = lib.sort builtins.lessThan (
      lib.attrNames darwin.home-manager.users.adrifadilah.programs.ssh.settings
    );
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
    substituters = lib.sort builtins.lessThan nixos.nix.settings.extra-substituters;
    sessionPath = nixos.home-manager.users.adrioui.home.sessionPath;
    sshHosts = lib.sort builtins.lessThan (
      lib.attrNames nixos.home-manager.users.adrioui.programs.ssh.settings
    );
    homeFiles = lib.sort builtins.lessThan (lib.attrNames nixos.home-manager.users.adrioui.home.file);
    boot = {
      rootDevice = nixos.fileSystems."/".device;
      rootFsType = nixos.fileSystems."/".fsType;
      espDevice = nixos.fileSystems."/boot".device;
      espFsType = nixos.fileSystems."/boot".fsType;
      espOptions = nixos.fileSystems."/boot".options;
      inherit (nixos) swapDevices;
      initrdAvailableKernelModules = nixos.boot.initrd.availableKernelModules;
      initrdKernelModules = nixos.boot.initrd.kernelModules;
      intelUpdateMicrocode = nixos.hardware.cpu.intel.updateMicrocode;
    };
    firewall = {
      trustedInterfaces = lib.sort builtins.lessThan nixos.networking.firewall.trustedInterfaces;
      tailscaleAllowedTCPPorts = nixos.networking.firewall.interfaces.tailscale0.allowedTCPPorts;
      tailscaleOpenFirewall = nixos.services.tailscale.openFirewall;
      tailscaleExtraSetFlags = nixos.services.tailscale.extraSetFlags;
    };
    openssh = {
      passwordAuthentication = nixos.services.openssh.settings.PasswordAuthentication;
      kbdInteractiveAuthentication = nixos.services.openssh.settings.KbdInteractiveAuthentication;
      permitRootLogin = nixos.services.openssh.settings.PermitRootLogin;
      maxAuthTries = nixos.services.openssh.settings.MaxAuthTries;
      allowUsers = nixos.services.openssh.settings.AllowUsers;
    };
    podmanRootSocket = nixos.systemd.sockets.podman.enable;
    gpgAgent = {
      inherit (nixos.home-manager.users.adrioui.services.gpg-agent)
        defaultCacheTtl
        maxCacheTtl
        extraConfig
        ;
    };
    screenLock = {
      idleDelay =
        nixos.home-manager.users.adrioui.dconf.settings."org/gnome/desktop/session".idle-delay.value;
      idleActivationEnabled =
        nixos.home-manager.users.adrioui.dconf.settings."org/gnome/desktop/screensaver".idle-activation-enabled;
      lockEnabled =
        nixos.home-manager.users.adrioui.dconf.settings."org/gnome/desktop/screensaver".lock-enabled;
    };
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
      netbird = [
        "services"
        "netbird"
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
