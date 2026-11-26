{ lib, ... }:
{
  den.aspects.shell.homeManager =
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

          hcnote() {
            local key
            key="$(/usr/bin/security find-generic-password -ws hcnote)" || return 1
            HCNOTE_API_KEY="$key" command hcnote "$@"
          }

          commandcode() {
            local key
            key="$(/usr/bin/security find-generic-password -s commandcode-api-key -w)" || return 1
            COMMANDCODE_API_KEY="$key" command commandcode "$@"
          }
        '';
      };

      home.sessionVariables = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        MAGNITUDE_USE_LOCAL = "1";
        MAGNITUDE_ENDPOINT = "http://100.87.7.118:8317/api/v1";
      };
    };
}
