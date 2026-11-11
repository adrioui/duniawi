{ inputs, ... }:
let
  puredataWithExternals =
    pkgs:
    pkgs.callPackage ../../pkgs/puredata-with-externals.nix {
      puredata = pkgs.callPackage ../../pkgs/puredata.nix { };
      plugins = [
        (pkgs.callPackage ../../pkgs/pd-else-darwin.nix { })
        (pkgs.callPackage ../../pkgs/pd-gem-darwin.nix { })
        (pkgs.callPackage ../../pkgs/pd-zexy-darwin.nix { })
        (pkgs.callPackage ../../pkgs/pd-flucoma-darwin.nix { })
        (pkgs.callPackage ../../pkgs/pdida.nix { })
        (pkgs.callPackage ../../pkgs/nn-tilde.nix { })
        (pkgs.callPackage ../../pkgs/rave-isis-model.nix { })
        (pkgs.callPackage ../../pkgs/rave-percussion-model.nix { })
        (pkgs.callPackage ../../pkgs/rave-water-model.nix { })
        (pkgs.callPackage ../../pkgs/vschaos2-ordinario-1024-model.nix { })
      ];
    };
in
{
  den.aspects.darwin = {
    darwin =
      { pkgs, ... }:
      {
        nixpkgs.overlays = [
          inputs.helium.overlays.default
          (_final: prev: {
            helium = prev.helium.overrideAttrs (_old: {
              installPhase = ''
                runHook preInstall
                appSrc=$(find . -maxdepth 4 -name "Helium.app" -type d | head -n 1)
                if [ -z "$appSrc" ]; then
                  echo "Helium.app not found, contents:"
                  find . -maxdepth 3 -print
                  exit 1
                fi
                echo "Using Helium.app at $appSrc"
                mkdir -p $out/Applications
                cp -R "$appSrc" $out/Applications/Helium.app
                mkdir -p $out/bin
                makeWrapper $out/Applications/Helium.app/Contents/MacOS/Helium $out/bin/helium \
                  --add-flags "--disable-component-update" \
                  --add-flags "--simulate-outdated-no-au='Tue, 31 Dec 2099 23:59:59 GMT'" \
                  --add-flags "--check-for-update-interval=0" \
                  --add-flags "--disable-background-networking"
                runHook postInstall
              '';
            });
          })
        ];

        homebrew = {
          enable = true;

          enableZshIntegration = true;

          onActivation = {
            autoUpdate = false;
            cleanup = "zap";
            upgrade = false;
          };

          casks = [
            "anydesk"
            "cycling74-max"
            "dbeaver-community"
            "discord"
            "firefox"
            "font-hack-nerd-font"
            "ghostty"
            "obs"
            "obsidian"
            "orbstack"
            "plugdata"
            "steam"
            "touchdesigner"
            "typora"
            "warp"
            "yoink"
            "zen"
            "zed"
            "raycast"
            "codex"
          ];
          brews = [ "beads" ];
        };

        environment.systemPackages = [
          pkgs.ffmpeg
          pkgs.helium
          pkgs.qbittorrent
          (pkgs.callPackage ../../pkgs/xcodebuildmcp.nix { src = inputs.xcodebuildmcp; })
          (puredataWithExternals pkgs)
        ];
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.yt-dlp ];

        home.file."Documents/Max 9/Packages/nn_tilde".source =
          pkgs.callPackage ../../pkgs/nn-tilde-max.nix
            {
              raveIsisModel = pkgs.callPackage ../../pkgs/rave-isis-model.nix { };
              ravePercussionModel = pkgs.callPackage ../../pkgs/rave-percussion-model.nix { };
              vschaos2Model = pkgs.callPackage ../../pkgs/vschaos2-ordinario-1024-model.nix { };
            };
      };
  };
}
