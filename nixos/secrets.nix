# ─────────────────────────────────────────────────────────────
#  secrets.nix: which encrypted secrets each laptop gets (sops-nix).
#
#  The encrypted files are in secrets/; who can open them is set in
#  .sops.yaml. At boot each secret is decrypted to /run/secrets/<name>
#  with the laptop's key below (never in the repo).
# ─────────────────────────────────────────────────────────────
{
  sops = {
    age.keyFile = "/var/lib/sops-nix/key.txt";

    # Home Wi-Fi names, one per line. Used by the Tailscale routes switch
    # in network.nix.
    secrets."home_ssids" = {
      sopsFile = ../secrets/network.yaml;
    };
  };
}
