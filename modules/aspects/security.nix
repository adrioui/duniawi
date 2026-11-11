_: {
  den.aspects.security.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        trivy
        grype
        syft
        osv-scanner
        dive
        crane
        skopeo
        cosign
        k6
        postgresql
        jdk21
        maven
        shellcheck
        hadolint
        jq
        yq
      ];
    };
}
