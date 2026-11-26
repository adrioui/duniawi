{
  den,
  inputs,
  lib,
  ...
}:
let
  mkIdentityInt =
    description:
    (lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
      inherit description;
    })
    // {
      identity = false;
    };
in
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
          den.aspects.dev
          den.aspects.security
          den.aspects.shell
          den.batteries.host-aspects
        ];

        imports = [
          {
            options = {
              uid = mkIdentityInt "User id at the host-local account.";
              gid = mkIdentityInt "Primary group id at the host-local account.";
            };
          }
        ];
      };

      host.includes = [
        den.batteries.primary-user
        den.batteries.hostname
        den.aspects.base
      ];

      aspect.imports = [
        (
          { lib, ... }:
          {
            options = lib.genAttrs [ "os" "nixos" "darwin" "homeManager" "user" ] (
              name:
              lib.mkOption {
                type = lib.types.deferredModule;
                default = { };
                description = "Class content for ${name}.";
              }
            );
          }
        )
      ];
    };

    default.includes = [
      den.batteries.inputs'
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
