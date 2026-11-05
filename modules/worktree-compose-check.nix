{ inputs, ... }:
let
  pkgs = inputs.nixpkgs-stable.legacyPackages.x86_64-linux;
  compose = pkgs.docker-compose;

  # Loaded into the VM so the check does not depend on registry access or the
  # VM resolver. Digests are the multi-arch indexes for the pinned tags.
  postgresImage = pkgs.dockerTools.pullImage {
    imageName = "docker.io/library/postgres";
    imageDigest = "sha256:0cefaabd882e42bcb2a2f3dc56d3ce4770560ba62fd7f197f1a2e008fd5731ab";
    finalImageTag = "16-alpine";
    sha256 = "sha256-y8cigyThllJT431NgSPnL/Wx97mB3ZEQCw+c2CSk4uY=";
  };

  redisImage = pkgs.dockerTools.pullImage {
    imageName = "docker.io/library/redis";
    imageDigest = "sha256:1cf73a2f04808e55a8bd2f5706c2aa0ebb0f71938f93deb7af79f48311cd5cb9";
    finalImageTag = "7-alpine";
    sha256 = "sha256-1lk8CwDK0QPzVdiQr202ebbSbAxI9qfDEbUkfKYrE54=";
  };
in
{
  # Reproduces the per-worktree Compose failure and proves the fix, inside a
  # VM so the check is not tied to the build host's daemon.
  flake.checks.x86_64-linux.worktree-compose = pkgs.testers.nixosTest {
    name = "worktree-compose";

    nodes.machine =
      { pkgs, ... }:
      {
        virtualisation = {
          writableStore = true;
          memorySize = 4096;
          cores = 2;
          podman = {
            enable = true;
            dockerCompat = true;
            dockerSocket.enable = true;
          };
        };

        environment.systemPackages = [
          pkgs.docker-compose
          pkgs.curl
        ];

        environment.etc."worktree-compose".source = ../tests/worktree-compose;

        # QEMU user networking: static addressing keeps the resolver fixed.
        # Compose must pull images, and DHCP does not always supply DNS here.
        networking = {
          useDHCP = false;
          interfaces.eth0.ipv4.addresses = [
            {
              address = "10.0.2.15";
              prefixLength = 24;
            }
          ];
          defaultGateway = "10.0.2.2";
          nameservers = [ "10.0.2.3" ];
          firewall.enable = false;
        };

        system.stateVersion = "26.05";
      };

    testScript = ''
      machine.start()
      machine.wait_for_unit("multi-user.target")
      machine.wait_for_unit("podman.socket")
      machine.succeed("test -S /run/docker.sock")
      machine.succeed("podman load -i ${postgresImage}")
      machine.succeed("podman load -i ${redisImage}")

      env = "DOCKER_HOST=unix:///run/docker.sock COMPOSE=${compose}/bin/docker-compose"

      # The current shape must fail: both worktrees derive the same project.
      machine.succeed(f"cd /etc/worktree-compose && {env} bash scenario.sh broken 2")

      # The fixed shape must pass: two stacks, same ports, no interference.
      machine.succeed(f"cd /etc/worktree-compose && {env} bash scenario.sh fixed 2")

      # Kill the client mid-up and prove teardown leaves nothing behind.
      machine.succeed(f"cd /etc/worktree-compose && {env} bash scenario.sh lifecycle")
    '';
  };
}
