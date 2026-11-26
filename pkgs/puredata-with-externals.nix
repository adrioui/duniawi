{
  symlinkJoin,
  puredata,
  makeWrapper,
  plugins,
}:
let
  patchedPuredata = puredata.overrideAttrs (old: {
    NIX_CFLAGS_COMPILE = (old.NIX_CFLAGS_COMPILE or "") + " -Wno-error=unguarded-availability";
  });
in
symlinkJoin {
  name = "puredata-with-externals-${patchedPuredata.version}";

  paths = [ patchedPuredata ] ++ plugins;

  nativeBuildInputs = [ makeWrapper ];

  postBuild = ''
    wrapProgram $out/bin/pd \
      --add-flags "${toString (map (x: "-path ${x}/") plugins)}"
  '';
}
