{ inputs, ... }:
let
  puredataWithExternals =
    pkgs:
    let
      raveModels = pkgs.callPackage ../../pkgs/rave-models.nix { };
      pdExternals = pkgs.callPackage ../../pkgs/pd-externals.nix { };
      nnTilde = pkgs.callPackage ../../pkgs/nn-tilde.nix { };
    in
    pkgs.callPackage ../../pkgs/puredata-with-externals.nix {
      plugins = [
        pdExternals.pd-else
        pdExternals.pd-gem
        pdExternals.pd-zexy
        pdExternals.pd-flucoma
        (pkgs.callPackage ../../pkgs/pdida.nix { })
        nnTilde.pd
        raveModels.isis
        raveModels.percussion
        raveModels.water
        raveModels.vschaos2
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

        networking.applicationFirewall = {
          enable = true;
          allowSigned = true;
          allowSignedApp = true;
          enableStealthMode = true;
        };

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
      let
        raveModels = pkgs.callPackage ../../pkgs/rave-models.nix { };
        nnTilde = pkgs.callPackage ../../pkgs/nn-tilde.nix { };
      in
      {
        home.packages = [ pkgs.yt-dlp ];

        home.file."Documents/Max 9/Packages/nn_tilde".source = nnTilde.max {
          raveIsisModel = raveModels.isis;
          ravePercussionModel = raveModels.percussion;
          vschaos2Model = raveModels.vschaos2;
        };
      };
  };
}
