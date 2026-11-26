{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  ripgrep,
  wrapBuddy ? null,
}:
let
  platforms = import ./platforms.nix;
  version = "2.3.2";

  platform =
    {
      x86_64-linux = {
        slug = "linux-x64";
        hash = "sha256-hFRo41qlorV0lFoLlmdeZMYE9Sec7ZqnJFBo2MC29rs=";
      };
      aarch64-linux = {
        slug = "linux-arm64";
        hash = "sha256-kak3Ep79ro64wMUBiuUz+fNRF/Jv/ZpNH3pfnaHmkwY=";
      };
      aarch64-darwin = {
        slug = "darwin-arm64";
        hash = "sha256-gp+RF5pvQID1KNOmdWuH0umVPev7CgaKWb9HPS11Nak=";
      };
    }
    .${stdenv.hostPlatform.system}
      or (throw "Unsupported OpenCode 2 platform: ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "opencode2";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@opencode/cli-${platform.slug}/-/cli-${platform.slug}-${version}.tgz";
    inherit (platform) hash;
  };

  sourceRoot = "package";

  nativeBuildInputs = [ makeWrapper ] ++ lib.optional stdenv.hostPlatform.isLinux wrapBuddy;

  buildInputs = lib.optional stdenv.hostPlatform.isLinux stdenv.cc.cc.lib;

  wrapBuddyExtraNeeded = lib.optional stdenv.hostPlatform.isLinux "libstdc++.so.6";

  dontBuild = true;
  # Bun-compiled executable; stripping corrupts the embedded payload.
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/opencode $out/bin/opencode2
    wrapProgram $out/bin/opencode2 \
      --prefix PATH : ${lib.makeBinPath [ ripgrep ]}

    runHook postInstall
  '';

  meta = {
    description = "OpenCode 2 CLI";
    homepage = "https://opencode.ai";
    changelog = "https://github.com/anomalyco/opencode/commits/v2";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "opencode2";
    platforms = platforms.darwinAndLinuxAll;
  };
}
