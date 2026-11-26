{ lib, ... }:
{
  den.aspects.dev.homeManager =
    { inputs', pkgs, ... }:
    let
      browse = pkgs.callPackage ../../pkgs/browse.nix { };
    in
    {
      home = {
        packages =
          with pkgs;
          [
            browse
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
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [ pkgs.podman ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.zed-editor ];

        activation.piBrowseMcp = {
          after = [ "writeBoundary" ];
          before = [ ];
          data = ''
            mcp_file="$HOME/.pi/agent/mcp.json"
            mcp_dir="$(dirname "$mcp_file")"
            mkdir -p "$mcp_dir"
            tmp="$(mktemp "$mcp_dir/.mcp.json.XXXXXX")"
            trap 'rm -f "$tmp"' EXIT
            if [ -f "$mcp_file" ]; then
              ${lib.getExe pkgs.jq} --arg cmd "${lib.getExe browse}" \
                '.mcpServers.browse = { command: $cmd, args: ["mcp"] }' "$mcp_file" > "$tmp"
            else
              ${lib.getExe pkgs.jq} -n --arg cmd "${lib.getExe browse}" \
                '{ mcpServers: { browse: { command: $cmd, args: ["mcp"] } } }' > "$tmp"
            fi
            chmod 600 "$tmp"
            mv "$tmp" "$mcp_file"
            trap - EXIT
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
        defaultCacheTtl = 1800;
        maxCacheTtl = 7200;
        pinentry.package = pkgs.pinentry-curses;
      };
    };
}
