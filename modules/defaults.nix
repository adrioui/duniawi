{
  den,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.den.flakeModule
    inputs.den.flakeModules.strict
  ];

  den = {
    schema = {
      user = {
        classes = lib.mkDefault [ "homeManager" ];

        includes = [
          den.batteries.define-user
          (den.batteries.user-shell "zsh")
        ];

        imports = [
          {
            options.uid =
              (lib.mkOption {
                type = lib.types.int;
                description = "User id at the host-local account.";
              })
              // {
                identity = false;
              };
            options.gid =
              (lib.mkOption {
                type = lib.types.int;
                description = "Primary group id at the host-local account.";
              })
              // {
                identity = false;
              };
          }
        ];
      };

      host.includes = [
        den.batteries.primary-user
        den.batteries.hostname
      ];

      aspect.imports = [
        ({ lib, ... }: {
          options = lib.genAttrs [ "os" "nixos" "darwin" "homeManager" ] (
            name:
            lib.mkOption {
              type = lib.types.deferredModule;
              default = { };
              description = "Class content for ${name}.";
            }
          );
        })
      ];
    };

    default.includes = [
      (den.batteries.unfree [
        "amp-cli"
        "rave-isis-model"
        "rave-percussion-model"
        "rave-water-model"
        "slack"
        "vschaos2-ordinario-1024-model"
      ])
    ];
  };
}
