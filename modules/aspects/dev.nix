{ lib, ... }:
{
  den.aspects.dev.homeManager =
    { inputs', pkgs, ... }:
    {
      home = {
        packages =
          with pkgs;
          [
            (pkgs.callPackage ../../pkgs/amp-cli.nix { })
            (pkgs.callPackage ../../pkgs/opencode2.nix { })
            inputs'.pi.packages.coding-agent
            inputs'.bend.packages.default

            age
            btop
            bun
            coreutils
            curl
            deadnix
            eslint
            fastfetch
            fd
            gcc
            gh
            gnumake
            go
            helix
            lazygit
            lazydocker
            mkdocs
            neovim
            nix-tree
            nixd
            nixfmt-tree
            nodejs
            pkg-config
            pnpm
            python3
            rclone
            ripgrep
            rustup
            sops
            sqlite
            statix
            tmux
            tree
            uv
            vim
            zellij
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.podman ];

        activation.ampOfficialModes = {
          after = [ "writeBoundary" ];
          before = [ ];
          data = ''
            target="$HOME/.config/amp/plugins/official-modes"
            source="${../../pkgs/amp-official-modes}"
            rm -rf "$target"
            mkdir -p "$target"
            cp -R "$source"/. "$target"/
            chmod -R u+w "$target"
          '';
        };

        sessionVariables = {
          EDITOR = "nvim";
          VISUAL = "nvim";
          PAGER = "less";
          BROWSER = "helium";
        };
      };

      programs = {
        bat.enable = true;
        direnv = {
          enable = true;
          nix-direnv.enable = true;
        };
        eza.enable = true;
        fzf = {
          enable = true;
          enableZshIntegration = true;
        };
        gpg.enable = true;
        zoxide = {
          enable = true;
          enableZshIntegration = true;
        };
      };

      services.gpg-agent = {
        enable = true;
        defaultCacheTtl = 34560000;
        maxCacheTtl = 34560000;
        pinentry.package = pkgs.pinentry-curses;
        extraConfig = "allow-preset-passphrase";
      };
    };
}
