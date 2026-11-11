{ lib, ... }:
{
  den.aspects.shell = {
    darwin =
      { pkgs, ... }:
      {
        environment.systemPackages = [
          pkgs.alacritty
          pkgs.kitty
        ];
      };

    homeManager =
      { config, pkgs, ... }:
      {
        xdg.enable = true;

        programs.starship = {
          enable = true;
          enableZshIntegration = true;
          presets = [ "nerd-font-symbols" ];
        };

        home.sessionPath = [
          "$HOME/.npm-global/bin"
          "$HOME/.local/bin"
        ];

        programs.zsh = {
          dotDir = config.home.homeDirectory;
          initContent = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
            # Drop an expired OpenCode key inherited from long-running processes.
            unset OPENCODE_API_KEY OPENCODE_GO_API_KEY
            export HCNOTE_API_KEY="$(/usr/bin/security find-generic-password -ws hcnote 2>/dev/null || true)"
            export COMMANDCODE_API_KEY="$(/usr/bin/security find-generic-password -s commandcode-api-key -w 2>/dev/null || true)"
          '';
        };

        home.sessionVariables = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          MAGNITUDE_USE_LOCAL = "1";
          MAGNITUDE_ENDPOINT = "http://100.87.7.118:8317/api/v1";
        };
      };
  };
}
