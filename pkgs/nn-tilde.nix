{
  stdenv,
  fetchurl,
  lib,
}:
let
  mkNnTilde =
    {
      pname,
      artifact,
      sha256,
      description,
      nativeBuildInputs ? [ ],
      extraInstall ? "",
    }:
    stdenv.mkDerivation rec {
      inherit pname;
      version = "1.6.0";

      src = fetchurl {
        url = "https://github.com/acids-ircam/nn_tilde/releases/download/v${version}/${artifact}";
        inherit sha256;
      };

      sourceRoot = "nn_tilde";

      inherit nativeBuildInputs;

      dontConfigure = true;
      dontBuild = true;

      installPhase = ''
        runHook preInstall
        mkdir -p $out
        cp -R . $out/
      ''
      + extraInstall
      + ''
        runHook postInstall
      '';

      meta = {
        inherit description;
        homepage = "https://github.com/acids-ircam/nn_tilde";
        license = lib.licenses.gpl3Plus;
        platforms = lib.platforms.darwin;
      };
    };
in
{
  pd = mkNnTilde {
    pname = "nn-tilde";
    artifact = "nn_puredata_macos_ub.tar.gz";
    sha256 = "sha256-8zOdFBk1u6Hkd6TnZ/lAq4rzBMORBDw8R2ygKXK2Kw0=";
    description = "nn~ Pure Data external for running TorchScript audio models (RAVE, vschaos2)";
  };

  max =
    {
      raveIsisModel,
      ravePercussionModel,
      vschaos2Model,
    }:
    mkNnTilde {
      pname = "nn-tilde-max";
      artifact = "nn_max_msp_macos_ub.tar.gz";
      sha256 = "057a4yvi1ycc6cc41s4gr8w0dl4jaz5nafn7fad6afncvs3g9n8m";
      description = "nn~ Max/MSP external for running TorchScript audio models (RAVE, vschaos2)";
      nativeBuildInputs = [
        raveIsisModel
        ravePercussionModel
        vschaos2Model
      ];
      extraInstall = ''
        mkdir -p $out/models
        cp ${raveIsisModel}/isis.ts $out/models/
        cp ${ravePercussionModel}/percussion.ts $out/models/
        cp ${vschaos2Model}/ordinario_1024.ts $out/models/
      '';
    };
}
