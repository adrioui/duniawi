{ lib, ... }:
{
  den.aspects.network = {
    includes = [
      (
        { host, ... }:
        {
          nixos.services.openssh.settings.AllowUsers = builtins.attrNames host.users;
        }
      )
    ];

    os =
      { pkgs, ... }:
      {
        services.tailscale.enable = true;

        environment.systemPackages = [
          (pkgs.writeShellScriptBin "kerja" ''
            exec ${lib.getExe pkgs.netbird} up \
              --management-url https://netbird.bangunindo.io:33073 \
              --admin-url https://netbird.bangunindo.io:443 "$@"
          '')
        ];
      };

    darwin =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.netbird ];

        launchd.daemons.netbird = {
          serviceConfig = {
            Label = "io.netbird.client";
            ProgramArguments = [
              "/bin/sh"
              "-c"
              "/bin/wait4path /nix/store && /bin/mkdir -p /var/run/netbird /var/log/netbird && /bin/rm -f /var/run/netbird/sock && exec ${lib.getExe pkgs.netbird} service run"
            ];
            RunAtLoad = true;
            KeepAlive = true;
            StandardOutPath = "/var/log/netbird/client.log";
            StandardErrorPath = "/var/log/netbird/client.error.log";
          };
        };

        homebrew.casks = [
          "protonvpn"
          "cloudflare-warp"
        ];
      };

    nixos =
      { pkgs, ... }:
      {
        services = {
          netbird.enable = true;

          openssh = {
            enable = true;
            openFirewall = false;
            settings = {
              PasswordAuthentication = false;
              KbdInteractiveAuthentication = false;
              PermitRootLogin = "no";
              MaxAuthTries = 3;
            };
          };

          tailscale = {
            useRoutingFeatures = "client";
            openFirewall = true;
            extraSetFlags = [ "--ssh" ];
          };
        };

        networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];

        systemd.services.tailscale-up = {
          description = "Ensure Tailscale stays up";
          after = [
            "network-online.target"
            "tailscaled.service"
          ];
          wants = [
            "network-online.target"
            "tailscaled.service"
          ];
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${lib.getExe pkgs.tailscale} up --ssh --timeout=30s";
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;
          settings = {
            "kerja btj-bliv-dev" = {
              HostName = "dev.vm.bliv.id";
              User = "adri.fadilah";
              Port = 22;
              IdentityFile =
                if pkgs.stdenv.hostPlatform.isDarwin then
                  "/Users/adrifadilah/Works/Bangunindo/BLIV/.ssh/id_ed25519/id_ed25519"
                else
                  "~/.ssh/bliv/id_ed25519";
              IdentitiesOnly = true;
            };
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            t14 = {
              HostName = "100.95.191.7";
              User = "adrioui";
            };
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            "github.com" = {
              HostName = "github.com";
              User = "git";
              IdentityFile = "~/.ssh/bliv/id_ed25519";
              IdentitiesOnly = true;
            };
          };
        };
      };
  };
}
