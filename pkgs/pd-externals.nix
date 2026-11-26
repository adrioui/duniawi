{
  stdenv,
  fetchurl,
  lib,
  unzip,
  _7zz,
}:
let
  mkZipExternal =
    {
      pname,
      version,
      srcArgs,
      sourceRoot,
      description,
      homepage,
      license,
    }:
    stdenv.mkDerivation rec {
      inherit pname version sourceRoot;

      src = fetchurl (srcArgs version);

      nativeBuildInputs = [ unzip ];

      dontConfigure = true;
      dontBuild = true;

      installPhase = ''
        runHook preInstall
        mkdir -p $out
        cp -R . $out/
        runHook postInstall
      '';

      meta = {
        inherit description homepage license;
        platforms = lib.platforms.darwin;
      };
    };

  mkDmgExternal =
    {
      pname,
      version,
      srcArgs,
      markerFile,
      description,
      homepage,
      license,
    }:
    stdenv.mkDerivation rec {
      inherit pname version;

      src = fetchurl (srcArgs version);

      nativeBuildInputs = [ _7zz ];

      dontConfigure = true;
      dontBuild = true;

      unpackPhase = ''
        runHook preUnpack
        7zz x "$src"
        runHook postUnpack
      '';

      installPhase = ''
        runHook preInstall
        mkdir -p $out
        payload=$(dirname "$(find . -name '${markerFile}' | head -n 1)")
        cp -R "$payload"/. $out/
        runHook postInstall
      '';

      meta = {
        inherit description homepage license;
        platforms = lib.platforms.darwin;
      };
    };
in
{
  pd-else = mkZipExternal {
    pname = "pd-else";
    version = "1.0-rc14";
    srcArgs = version: {
      url = "https://github.com/porres/pd-else/releases/download/v.${version}/else-Winsow-Linux-macOS.zip";
      sha256 = "sha256-IaXKGFiwITi/73KDqLGf8axHbrFxujlNoSOCh2w0A9c=";
    };
    sourceRoot = "else";
    description = "EL Locus Solus' Externals for Pure Data (prebuilt macOS)";
    homepage = "https://github.com/porres/pd-else";
    license = lib.licenses.wtfpl;
  };

  pd-gem = mkZipExternal {
    pname = "pd-gem";
    version = "0.95.0";
    srcArgs = version: {
      name = "Gem-${version}.zip";
      url = "https://puredata.info/Members/iembot/software/Gem/${version}/Gem%5Bv${version}%5D(Darwin-amd64-32)(Darwin-amd64-64)(Darwin-arm64-32)(Darwin-arm64-64).dek";
      hash = "sha256-+WTWNVcaellnlf4kwtHe/X57aYFjLAq2fWTIvrNAhmI=";
    };
    sourceRoot = "Gem";
    description = "Graphics Environment for Multimedia for Pure Data (prebuilt macOS)";
    homepage = "https://gem.iem.at/";
    license = lib.licenses.gpl2Plus;
  };

  pd-zexy = mkZipExternal {
    pname = "pd-zexy";
    version = "2.4.1";
    srcArgs = version: {
      name = "zexy-${version}.zip";
      url = "https://puredata.info/Members/zmoelnigbot/software/zexy/${version}/zexy%5Bv${version}%5D%28Darwin-amd64-32%29%28Darwin-arm64-32%29%28Linux-amd64-32%29%28Linux-arm64-32%29%28Linux-armv7-32%29%28Linux-i386-32%29%28Windows-amd64-32%29%28Windows-i386-32%29.dek";
      hash = "sha256-BVZWmczuSIPbeKHF2dIKo+lv3noX0NxtFIrMDr54lqY=";
    };
    sourceRoot = "zexy";
    description = "zexy externals for Pure Data, incl. [repeat] (prebuilt macOS)";
    homepage = "https://git.iem.at/pd/zexy";
    license = lib.licenses.gpl2Plus;
  };

  pd-flucoma = mkDmgExternal {
    pname = "pd-flucoma";
    version = "1.0.10";
    srcArgs = version: {
      url = "https://github.com/flucoma/flucoma-pd/releases/download/${version}/FluCoMa-PD-Mac.dmg";
      hash = "sha256-g/78an4EWceesj5lQKysxevTAJZJZzfzxaQEkoHsVC0=";
    };
    markerFile = "fluid.loudness~.pd_darwin";
    description = "FluCoMa machine-listening externals for Pure Data (universal macOS)";
    homepage = "https://www.flucoma.org/";
    license = lib.licenses.bsd3;
  };
}
