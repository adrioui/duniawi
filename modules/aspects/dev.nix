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
            (pkgs.callPackage ../../pkgs/browse.nix { })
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
            python313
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
          ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.podman ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.zed-editor ];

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

        activation.piBrowseMcp = {
          after = [ "writeBoundary" ];
          before = [ ];
          data = ''
            mcp_file="$HOME/.pi/agent/mcp.json"
            mkdir -p "$(dirname "$mcp_file")"
            if [ -f "$mcp_file" ]; then
              tmp="$(mktemp)"
              ${lib.getExe pkgs.jq} '.mcpServers.browse = { command: "browse", args: ["mcp"] }' "$mcp_file" > "$tmp"
              mv "$tmp" "$mcp_file"
            else
              printf '%s\n' '{"mcpServers":{"browse":{"command":"browse","args":["mcp"]}}}' | ${lib.getExe pkgs.jq} '.' > "$mcp_file"
            fi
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
