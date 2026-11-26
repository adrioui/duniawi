{
  stdenv,
  fetchurl,
  lib,
}:
let
  mkModel =
    {
      pname,
      url,
      sha256,
      outName,
      description,
      homepage,
      platforms ? lib.platforms.darwin,
    }:
    stdenv.mkDerivation rec {
      inherit pname;
      version = "1.0";

      src = fetchurl {
        inherit url sha256;
      };

      dontConfigure = true;
      dontBuild = true;
      dontUnpack = true;

      installPhase = ''
        runHook preInstall
        mkdir -p $out
        cp $src $out/${outName}
        runHook postInstall
      '';

      meta = {
        inherit description homepage platforms;
        license = lib.licenses.unfree;
      };
    };
in
{
  isis = mkModel {
    pname = "rave-isis-model";
    url = "https://play.forum.ircam.fr/rave-vst-api/download_model/ircam/rave/isis";
    sha256 = "sha256-FsVQIRLrJ82TSGkKd24dYO5PkALihV05NU11QBuMQIs=";
    outName = "isis.ts";
    description = "RAVE vocal model trained on the ISiS database";
    homepage = "https://forum.ircam.fr/projects/detail/isis/";
  };

  percussion = mkModel {
    pname = "rave-percussion-model";
    url = "https://play.forum.ircam.fr/rave-vst-api/download_model/ircam/rave/percussion";
    sha256 = "sha256-EuBE+kzw9GH6eNxeEIJT1f+qOVYEpmqkPjqcOWfe4Pk=";
    outName = "percussion.ts";
    description = "RAVE percussion model";
    homepage = "https://forum.ircam.fr/projects/detail/rave/";
  };

  water = mkModel {
    pname = "rave-water-model";
    url = "https://huggingface.co/Intelligent-Instruments-Lab/rave-models/resolve/main/water_pondbrain_b2048_r48000_z16.ts";
    sha256 = "sha256-kJCIgfcfr/XrhCo2cHiBjPaMjznNczaZ4I/8L3Zd5lg=";
    outName = "water_pondbrain_b2048_r48000_z16.ts";
    description = "RAVE model trained on water recordings (mono, 48kHz)";
    homepage = "https://huggingface.co/Intelligent-Instruments-Lab/rave-models";
    platforms = lib.platforms.all;
  };

  vschaos2 = mkModel {
    pname = "vschaos2-ordinario-1024-model";
    url = "https://play.forum.ircam.fr/rave-vst-api/download_model/ircam/vschaos2/ordinario_1024";
    sha256 = "sha256-XGmDIknI9Z+2FUggkEmMbGFJmqeU0Vt5pEwlsCQ8iqo=";
    outName = "ordinario_1024.ts";
    description = "RAVE vSchaos2 ordinario 1024 model";
    homepage = "https://forum.ircam.fr/projects/detail/rave/";
  };
}
