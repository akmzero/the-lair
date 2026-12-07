# ─────────────────────────────────────────────────────────────
#  remote-builder.nix: send Nix builds to the-builder.
#
#  If the builder is off or unreachable, Nix gives up after
#  5 seconds and builds locally like before.
# ─────────────────────────────────────────────────────────────
{ lib, ... }:

let
  # Tailscale MagicDNS short name of the builder VM (the tailnet's search
  # domain completes it, so the tailnet name isn't stored in the repo).
  builderHost = "the-builder";

  # The builder's SSH host key, so root's ssh can verify it.
  hostKeyFile = ../keys/builder-host.pub;
  builderReady = builtins.pathExists hostKeyFile;
in
{
  nix = {
    distributedBuilds = builderReady;
    buildMachines = lib.optionals builderReady [
      {
        hostName = builderHost;
        protocol = "ssh-ng";
        sshUser = "nixremote";
        sshKey = "/root/.ssh/nixremote";
        systems = [
          "x86_64-linux"
        ];
        maxJobs = 4;
        speedFactor = 4;
        supportedFeatures = [
          "nixos-test"
          "benchmark"
          "big-parallel"
          "kvm"
        ];
      }
    ];
    settings = {
      builders-use-substitutes = true;
    };
  };

  programs = {
    ssh = {
      knownHosts = lib.mkIf builderReady {
        the-builder = {
          hostNames = [
            builderHost
          ];
          publicKeyFile = hostKeyFile;
        };
      };
      extraConfig = ''
        Host ${builderHost}
          ConnectTimeout 5
      '';
    };
  };
}
