_:
let
  mkUint32 = value: {
    _type = "gvariant";
    type = "u";
    inherit value;
    __toString = self: "@${self.type} ${toString self.value}";
  };
in
{
  den.aspects.desktop = {
    nixos =
      { pkgs, ... }:
      {
        boot = {
          loader.systemd-boot = {
            enable = true;
            configurationLimit = 10;
          };
          loader.efi.canTouchEfiVariables = true;
          tmp.cleanOnBoot = true;
        };

        time.timeZone = "Asia/Jakarta";

        hardware.graphics.enable = true;

        services = {
          displayManager.gdm.enable = true;
          desktopManager.gnome.enable = true;

          printing.enable = true;
          avahi.nssmdns4 = true;

          pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
          };

          fwupd.enable = true;
          power-profiles-daemon.enable = false;

          journald.settings.Journal.SystemMaxUse = "1G";
        };

        systemd.sleep.settings.Sleep = {
          AllowSuspend = "no";
          AllowHibernation = "no";
          AllowHybridSleep = "no";
          AllowSuspendThenHibernate = "no";
        };

        services.logind.settings.Login = {
          HandleLidSwitch = "ignore";
          HandleLidSwitchExternalPower = "ignore";
          HandleLidSwitchDocked = "ignore";
          HandleSuspendKey = "ignore";
          HandleHibernateKey = "ignore";
          IdleAction = "ignore";
        };

        services.upower.criticalPowerAction = "PowerOff";

        zramSwap.enable = true;

        programs.firefox.enable = true;

        fonts.packages = [ pkgs.nerd-fonts.hack ];

        environment = {
          sessionVariables = {
            NIXOS_OZONE_WL = "1";
            MOZ_ENABLE_WAYLAND = "1";
          };

          systemPackages = with pkgs; [
            chromium
            dconf-editor
            file
            git
            gnome-tweaks
            htop
            lsof
            pciutils
            unzip
            usbutils
            vim
            wget
            zip
          ];
        };
      };

    homeManager =
      { inputs', pkgs, ... }:
      {
        home.packages = [
          inputs'.helium.packages.default
          pkgs.ffmpeg
          pkgs.qbittorrent
          pkgs.slack
          pkgs.yt-dlp
        ];

        gtk = {
          enable = true;
          theme = {
            name = "Adwaita";
            package = pkgs.gnome-themes-extra;
          };
          iconTheme = {
            name = "Adwaita";
            package = pkgs.adwaita-icon-theme;
          };
          cursorTheme = {
            name = "Adwaita";
            package = pkgs.adwaita-icon-theme;
          };
          font = {
            name = "Adwaita Sans";
            size = 11;
            package = pkgs.adwaita-fonts;
          };
        };

        dconf.settings = {
          "org/gnome/desktop/interface" = {
            color-scheme = "prefer-dark";
            gtk-theme = "Adwaita";
            icon-theme = "Adwaita";
            cursor-theme = "Adwaita";
            font-name = "Adwaita Sans 11";
            document-font-name = "Adwaita Sans 11";
            monospace-font-name = "Hack 10";
          };
          "org/gnome/desktop/session" = {
            idle-delay = mkUint32 300;
          };
          "org/gnome/desktop/screensaver" = {
            idle-activation-enabled = true;
            lock-enabled = true;
          };
          "org/gnome/desktop/wm/preferences" = {
            button-layout = "appmenu:minimize,maximize,close";
          };
          "org/gnome/settings-daemon/plugins/power" = {
            idle-dim = false;
            sleep-inactive-ac-type = "nothing";
            sleep-inactive-battery-type = "nothing";
            power-button-action = "interactive";
          };
        };

        xdg.mimeApps = {
          enable = true;
          defaultApplications = {
            "text/html" = "helium.desktop";
            "application/xhtml+xml" = "helium.desktop";
            "x-scheme-handler/http" = "helium.desktop";
            "x-scheme-handler/https" = "helium.desktop";
          };
        };
      };
  };
}
