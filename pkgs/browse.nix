{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  autoPatchelfHook ? null,
  glibc ? null,
}:
let
  platforms = import ./platforms.nix;
  version = "0.1.5";
  isDarwin = stdenvNoCC.hostPlatform.isDarwin;
  isLinux = stdenvNoCC.hostPlatform.isLinux;

  platform =
    {
      x86_64-linux = {
        slug = "linux-x64";
        hash = "sha256-i6c/FjIqQlRMrTqXSQv9FJV7l7EItY9DkT5soIijzdc=";
      };
      aarch64-linux = {
        slug = "linux-arm64";
        hash = "sha256-C1UOi2YjmUqUe8mYcEtLxeeW4wcyPeX5R81KvXx9fas=";
      };
      aarch64-darwin = {
        slug = "darwin-arm64";
        hash = "sha256-1jsw2bidBQcKMxDS2AQ14Gq5zDUha4AazGj5aeFCAr8=";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "Unsupported browse platform: ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "browse";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@opencode/browse-${platform.slug}/-/browse-${platform.slug}-${version}.tgz";
    inherit (platform) hash;
  };

  sourceRoot = "package";

  nativeBuildInputs = [ makeWrapper ] ++ lib.optional isLinux autoPatchelfHook;

  buildInputs = lib.optional isLinux glibc;

  strictDeps = true;

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontFixup = isDarwin;

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/browse $out/libexec/browse/browse
    makeWrapper $out/libexec/browse/browse $out/bin/browse \
      --set OPENCODE_BROWSER_AUTO_UPDATE off

    install -Dm644 LICENSE $out/share/licenses/browse/LICENSE

    runHook postInstall
  '';

  meta = {
    description = "OpenCode browse CLI";
    homepage = "https://github.com/anomalyco/browse";
    changelog = "https://github.com/anomalyco/browse/releases";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "browse";
    platforms = platforms.darwinAndLinuxAll;
  };
}
