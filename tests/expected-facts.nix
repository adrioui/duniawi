# Frozen fact contract.
#
# This file records the facts that must not drift silently. The
# `fact-contract` check compares the evaluated configurations with these
# values. Update it only in the same commit as the intended fact change.

{
  adri = {
    casks = [
      "anydesk"
      "cloudflare-warp"
      "codex"
      "cycling74-max"
      "dbeaver-community"
      "discord"
      "firefox"
      "font-hack-nerd-font"
      "ghostty"
      "obs"
      "obsidian"
      "plugdata"
      "protonvpn"
      "raycast"
      "steam"
      "touchdesigner"
      "typora"
      "warp"
      "yoink"
      "zen"
    ];
    firewall = {
      allowSigned = true;
      allowSignedApp = true;
      enable = true;
      enableStealthMode = true;
    };
    gpgAgent = {
      defaultCacheTtl = 1800;
      extraConfig = "";
      maxCacheTtl = 7200;
    };
    homeFiles = [
      "./.zprofile"
      "./.zshenv"
      "./.zshrc"
      ".ssh/config"
      "/Users/adrifadilah/.cache/.keep"
      "/Users/adrifadilah/.config/direnv/lib/hm-nix-direnv.sh"
      "/Users/adrifadilah/.config/starship.toml"
      "/Users/adrifadilah/.gnupg/gpg-agent.conf"
      "/Users/adrifadilah/.gnupg/gpg.conf"
      "/Users/adrifadilah/.local/state/.keep"
      "Applications/Home Manager Apps"
      "Documents/Max 9/Packages/nn_tilde"
      "Library/Fonts/.home-manager-fonts-version"
    ];
    homeStateVersion = "23.11";
    hostName = "adri";
    nixSandbox = "relaxed";
    packages = {
      home = [
        "ShellCheck"
        "age"
        "bat"
        "bend"
        "browse"
        "btop"
        "bun"
        "coreutils"
        "cosign"
        "curl"
        "deadnix"
        "direnv"
        "dive"
        "eslint"
        "eza"
        "fastfetch"
        "fd"
        "fzf"
        "gcc-wrapper"
        "gh"
        "gnumake"
        "gnupg"
        "go"
        "go-containerregistry"
        "grype"
        "hadolint"
        "helix"
        "hm-session-vars.sh"
        "home-configuration-reference-manpage"
        "jq"
        "k6"
        "lazydocker"
        "lazygit"
        "man-db"
        "maven"
        "mkdocs"
        "neovim"
        "nix-tree"
        "nix-zsh-completions"
        "nixd"
        "nixfmt-tree"
        "nodejs"
        "opencode2"
        "osv-scanner"
        "pi-coding-agent"
        "pkg-config-wrapper"
        "pnpm"
        "podman"
        "postgresql"
        "python3"
        "rclone"
        "ripgrep"
        "rustup"
        "skopeo"
        "sops"
        "sqlite"
        "starship"
        "statix"
        "syft"
        "tmux"
        "tree"
        "trivy"
        "uv"
        "vim"
        "yq"
        "yt-dlp"
        "zed-editor"
        "zoxide"
        "zsh"
        "zulu-ca-jdk"
      ];
      system = [
        "alacritty"
        "bash-interactive"
        "darwin-help"
        "darwin-manpages"
        "darwin-manual-html"
        "darwin-option"
        "darwin-rebuild"
        "darwin-uninstaller"
        "darwin-version"
        "ffmpeg"
        "helium"
        "herdr-app"
        "herdr-core"
        "kerja"
        "kitty"
        "netbird-client"
        "nix"
        "nix-info"
        "nix-zsh-completions"
        "puredata-with-externals"
        "qbittorrent"
        "tailscale"
        "texinfo-interactive"
        "xcodebuildmcp"
        "zsh"
      ];
    };
    primaryUser = "adrifadilah";
    services = {
      netbird = true;
      tailscale = true;
    };
    sessionPath = [
      "$HOME/.npm-global/bin"
      "$HOME/.local/bin"
    ];
    sshHosts = [
      "kerja btj-bliv-dev"
      "t14"
    ];
    substituters = [
      "https://ibis.cachix.org"
      "https://pi.cachix.org"
    ];
    system = "aarch64-darwin";
    systemStateVersion = 6;
    trustedUsers = [
      "root"
    ];
    user = {
      home = "/Users/adrifadilah";
      name = "adrifadilah";
      shell = "zsh";
    };
  };
  denSystems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];
  systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];
  t14 = {
    boot = {
      espDevice = "/dev/disk/by-uuid/44D0-3F20";
      espFsType = "vfat";
      espOptions = [
        "fmask=0077"
        "dmask=0077"
      ];
      initrdAvailableKernelModules = [
        "ahci"
        "ata_piix"
        "atkbd"
        "autofs"
        "efivarfs"
        "ehci_hcd"
        "ehci_pci"
        "ext2"
        "ext4"
        "hid_apple"
        "hid_cherry"
        "hid_corsair"
        "hid_generic"
        "hid_lenovo"
        "hid_logitech_dj"
        "hid_logitech_hidpp"
        "hid_microsoft"
        "hid_roccat"
        "i8042"
        "mmc_block"
        "nvme"
        "ohci_hcd"
        "ohci_pci"
        "pata_marvell"
        "pcips2"
        "sata_nv"
        "sata_sis"
        "sata_uli"
        "sata_via"
        "sd_mod"
        "sdhci_pci"
        "sr_mod"
        "thunderbolt"
        "tpm-crb"
        "tpm-tis"
        "uhci_hcd"
        "usb_storage"
        "usbhid"
        "xhci_hcd"
        "xhci_pci"
      ];
      initrdKernelModules = [
        "dm_mod"
        "i915"
      ];
      intelUpdateMicrocode = true;
      rootDevice = "/dev/disk/by-uuid/768a42bb-a1ff-4fae-8020-8e6bffd89a4e";
      rootFsType = "ext4";
      swapDevices = [ ];
    };
    firewall = {
      tailscaleAllowedTCPPorts = [
        22
      ];
      tailscaleExtraSetFlags = [
        "--ssh"
      ];
      tailscaleOpenFirewall = true;
      trustedInterfaces = [
        "lo"
      ];
    };
    gpgAgent = {
      defaultCacheTtl = 1800;
      extraConfig = "";
      maxCacheTtl = 7200;
    };
    homeFiles = [
      "./.zprofile"
      "./.zshenv"
      "./.zshrc"
      ".ssh/config"
      "/home/adrioui/.cache/.keep"
      "/home/adrioui/.config/dconf/.keep"
      "/home/adrioui/.config/direnv/lib/hm-nix-direnv.sh"
      "/home/adrioui/.config/environment.d/10-home-manager.conf"
      "/home/adrioui/.config/fontconfig/conf.d/10-hm-fonts.conf"
      "/home/adrioui/.config/fontconfig/conf.d/10-hm-rendering.conf"
      "/home/adrioui/.config/fontconfig/conf.d/52-hm-default-fonts.conf"
      "/home/adrioui/.config/gtk-3.0/settings.ini"
      "/home/adrioui/.config/gtk-4.0/settings.ini"
      "/home/adrioui/.config/mimeapps.list"
      "/home/adrioui/.config/starship.toml"
      "/home/adrioui/.config/systemd/user/gpg-agent.service"
      "/home/adrioui/.config/systemd/user/gpg-agent.socket"
      "/home/adrioui/.config/systemd/user/sockets.target.wants/gpg-agent.socket"
      "/home/adrioui/.config/systemd/user/tray.target"
      "/home/adrioui/.gnupg/gpg-agent.conf"
      "/home/adrioui/.gnupg/gpg.conf"
      "/home/adrioui/.gtkrc-2.0"
      "/home/adrioui/.local/share/applications/mimeapps.list"
      "/home/adrioui/.local/state/.keep"
    ];
    homeStateVersion = "26.05";
    hostName = "nixos";
    openssh = {
      allowUsers = [
        "adrioui"
      ];
      kbdInteractiveAuthentication = false;
      maxAuthTries = 3;
      passwordAuthentication = false;
      permitRootLogin = "no";
    };
    packages = {
      home = [
        "ShellCheck"
        "adwaita-fonts"
        "adwaita-icon-theme"
        "age"
        "bat"
        "bend"
        "browse"
        "btop"
        "bun"
        "coreutils"
        "cosign"
        "curl"
        "deadnix"
        "direnv"
        "dive"
        "dummy-fc-dir1"
        "dummy-fc-dir2"
        "dummy-xdg-mime-dirs1"
        "dummy-xdg-mime-dirs2"
        "eslint"
        "eza"
        "fastfetch"
        "fd"
        "ffmpeg"
        "fzf"
        "gcc-wrapper"
        "gh"
        "gnome-themes-extra"
        "gnumake"
        "gnupg"
        "go"
        "go-containerregistry"
        "grype"
        "hadolint"
        "helium"
        "helix"
        "herdr-app"
        "hm-session-vars.sh"
        "home-configuration-reference-manpage"
        "jq"
        "k6"
        "lazydocker"
        "lazygit"
        "man-db"
        "maven"
        "mkdocs"
        "neovim"
        "nix-tree"
        "nix-zsh-completions"
        "nixd"
        "nixfmt-tree"
        "nodejs"
        "opencode2"
        "openjdk"
        "osv-scanner"
        "pi-coding-agent"
        "pkg-config-wrapper"
        "pnpm"
        "postgresql"
        "python3"
        "qbittorrent"
        "rclone"
        "ripgrep"
        "rustup"
        "shared-mime-info"
        "skopeo"
        "slack"
        "sops"
        "sqlite"
        "starship"
        "statix"
        "syft"
        "tmux"
        "tree"
        "trivy"
        "uv"
        "vim"
        "yq"
        "yt-dlp"
        "zed-editor"
        "zoxide"
        "zsh"
      ];
      system = [
        "accountsservice"
        "acl"
        "adwaita-icon-theme"
        "at-spi2-core"
        "attr"
        "autostart-ibus-daemon"
        "avahi"
        "baobab"
        "bash-interactive"
        "bcache-tools"
        "bind"
        "bluez"
        "bolt"
        "bzip2"
        "chromium"
        "colord"
        "coreutils-full"
        "cpio"
        "cups"
        "cups-pk-helper"
        "curl"
        "dbus"
        "dbus-broker"
        "dconf"
        "dconf-editor"
        "decibels"
        "diffutils"
        "dleyna"
        "dosfstools"
        "e2fsprogs"
        "epiphany"
        "evolution-with-plugins"
        "file"
        "findutils"
        "firefox"
        "fontconfig"
        "fuse"
        "fwupd"
        "gawk"
        "gdm"
        "geoclue"
        "git"
        "glib"
        "glibc"
        "glibc-locales"
        "glycin-thumbnailer"
        "gnome-backgrounds"
        "gnome-bluetooth"
        "gnome-browser-connector"
        "gnome-calculator"
        "gnome-calendar"
        "gnome-characters"
        "gnome-clocks"
        "gnome-color-manager"
        "gnome-connections"
        "gnome-console"
        "gnome-contacts"
        "gnome-control-center"
        "gnome-disk-utility"
        "gnome-font-viewer"
        "gnome-initial-setup"
        "gnome-keyring"
        "gnome-logs"
        "gnome-maps"
        "gnome-menus"
        "gnome-music"
        "gnome-online-accounts"
        "gnome-remote-desktop"
        "gnome-session"
        "gnome-settings-daemon"
        "gnome-shell"
        "gnome-system-monitor"
        "gnome-text-editor"
        "gnome-tour"
        "gnome-tweaks"
        "gnome-user-docs"
        "gnome-user-share"
        "gnome-weather"
        "gnugrep"
        "gnused"
        "gnutar"
        "gst-thumbnailers"
        "gtk+3"
        "gtk3-immodule.cache"
        "gvfs"
        "gzip"
        "herdr-core"
        "hicolor-icon-theme"
        "hostname-debian"
        "htop"
        "ibus-with-plugins"
        "iproute2"
        "iptables"
        "iputils"
        "kbd"
        "kerja"
        "kexec-tools"
        "kmod"
        "ld-library-path"
        "less"
        "libcap"
        "libressl"
        "libsecret"
        "linux-pam"
        "localsearch"
        "loupe"
        "lsof"
        "lvm2"
        "man-db"
        "mkpasswd"
        "modemmanager"
        "mtools"
        "nano"
        "nautilus"
        "ncurses"
        "netbird-client"
        "networkmanager"
        "nix"
        "nix-bash-completions"
        "nix-info"
        "nix-zsh-completions"
        "nixos-background-info"
        "nixos-build-vms"
        "nixos-configuration-reference-manpage"
        "nixos-enter"
        "nixos-firewall-tool"
        "nixos-generate-config"
        "nixos-help"
        "nixos-icons"
        "nixos-install"
        "nixos-manual-html"
        "nixos-option"
        "nixos-rebuild-ng"
        "nixos-version"
        "openresolv"
        "openssh"
        "orca"
        "papers"
        "passt"
        "patch"
        "pciutils"
        "perl"
        "pipewire"
        "podman"
        "podman-docker-compat"
        "polkit"
        "procps"
        "rsync"
        "rtkit"
        "rygel"
        "seahorse"
        "shadow"
        "shared-mime-info"
        "showtime"
        "simple-scan"
        "snapshot"
        "sound-theme-freedesktop"
        "speech-dispatcher"
        "strace"
        "sudo"
        "sushi"
        "systemd"
        "tailscale"
        "tecla"
        "texinfo-interactive"
        "time"
        "tinysparql"
        "tlp"
        "udisks"
        "unzip"
        "upower"
        "usbutils"
        "util-linux"
        "vim"
        "wget"
        "which"
        "wireplumber"
        "wpa_supplicant"
        "xdg-desktop-portal"
        "xdg-desktop-portal-gnome"
        "xdg-desktop-portal-gtk"
        "xdg-user-dirs"
        "xdg-user-dirs-gtk"
        "xdg-utils"
        "xz"
        "yelp"
        "zip"
        "zsh"
        "zstd"
      ];
    };
    podmanRootSocket = false;
    screenLock = {
      idleActivationEnabled = false;
      idleDelay = 0;
    };
    services = {
      firewall = true;
      fwupd = true;
      gdm = true;
      gnome = true;
      netbird = true;
      openssh = true;
      pipewire = true;
      podman = true;
      printing = true;
      tailscale = true;
      tlp = true;
    };
    sessionPath = [
      "$HOME/.npm-global/bin"
      "$HOME/.local/bin"
    ];
    sshHosts = [
      "github.com"
      "kerja btj-bliv-dev"
    ];
    substituters = [
      "https://cache.numtide.com"
      "https://pi.cachix.org"
    ];
    system = "x86_64-linux";
    systemStateVersion = "26.05";
    trustedUsers = [
      "root"
    ];
    user = {
      extraGroups = [
        "networkmanager"
        "render"
        "video"
        "wheel"
      ];
      gid = 1000;
      group = "adrioui";
      home = "/home/adrioui";
      name = "adrioui";
      shell = "zsh";
      uid = 1000;
    };
  };
}
