# ─────────────────────────────────────────────────────────────
#  System config shared by every laptop.
#
#  flake.nix loads this for each laptop, together with that machine's
#  own hosts/<name>/ folder (disks, hostname, which hardware file).
#  Each file below covers one topic; README.md says which to edit.
# ─────────────────────────────────────────────────────────────
{
  imports = [
    ./common.nix          # also used by the-builder: Nix, time zone, language
    ./boot.nix            # boot menu, /tmp, kernel settings
    ./desktop.nix         # Hyprland, login screen, sound, theme
    ./devices.nix         # Bluetooth, printing, power/lid, firmware, USB gadgets
    ./network.nix         # Wi-Fi, Tailscale, firewall
    ./storage.nix         # NAS mounts, Syncthing, removable drives
    ./users.nix           # your account and its groups
    ./packages.nix        # system-wide programs, Steam
    ./secrets.nix         # which encrypted secrets the laptop gets
    ./luks.nix            # encrypted-disk unlock prompt
    ./remote-builder.nix  # send builds to the-builder
    ./ssh-tmux.nix        # SSH logins start in tmux
  ];
}
