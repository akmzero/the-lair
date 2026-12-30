# ─────────────────────────────────────────────────────────────
#  packages.nix: your apps.
#
#  Add a package to the first list (stable). Use the pkgs-unstable list
#  only when you need a newer version than stable has. Programs that
#  need system-wide setup go in nixos/packages.nix instead.
# ─────────────────────────────────────────────────────────────
{ pkgs, pkgs-unstable, hyprcap, ... }:

{
  home.packages = with pkgs; [
    sops
    terraform
    ansible
    obsidian
    fuse
    vlc
    signal-desktop
    freecad-wayland
    moonlight-qt
    chirp
    bitwarden-desktop
    rtl-sdr
    gqrx
    kicad
    kdiff3
    kdePackages.isoimagewriter
    kdePackages.kcalc
    obs-studio
    libreoffice
    hashcat
    hashcat-utils
    wireshark
    ghidra
    openscad
    gamescope
    nixd
    gsettings-desktop-schemas
    nixfmt
    dbeaver-bin
    cheese
    # Hyprland desktop tools
    fuzzel
    hyprlock
    hyprpolkitagent
    grim
    slurp
    wl-clipboard
    brightnessctl
    pamixer
    playerctl
    noto-fonts
    networkmanagerapplet
    nerd-fonts.jetbrains-mono
    pavucontrol
    lutris
    networkmanager_dmenu
    rustdesk-flutter
    android-tools
    esphome
    espflash
    esptool
    rtabmap
  ] ++ (with pkgs-unstable; [
    orca-slicer
    trayscale
  ]) ++ [
    hyprcap   # screenshots and recordings (flake input)
  ];

  # Start Signal with GNOME Keyring (stores its database key).
  xdg = {
    desktopEntries = {
      signal = {
        name = "Signal";
        exec = "signal-desktop --password-store=gnome-libsecret %U";
        icon = "signal-desktop";
        categories = [ "Network" "InstantMessaging" ];
      };
    };
  };
}
