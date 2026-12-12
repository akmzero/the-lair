# ─────────────────────────────────────────────────────────────
#  boot.nix: boot menu, /tmp, kernel settings.
#
#  Encrypted-disk unlock prompt: luks.nix. Kernel version and drivers
#  for a laptop model: hardware/<model>.nix.
# ─────────────────────────────────────────────────────────────
{
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
      };
      efi = {
        canTouchEfiVariables = true;
      };
    };
    tmp = {
      cleanOnBoot = true;
    };
    kernel = {
      sysctl = {
        "kernel.sysrq" = 1;
        # TTL / hop limit 65: tethered traffic leaves the phone hotspot at
        # 64, like the phone's own traffic.
        "net.ipv4.ip_default_ttl" = 65;
        "net.ipv6.conf.all.hop_limit" = 65;
      };
    };
  };
}
