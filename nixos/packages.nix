# ─────────────────────────────────────────────────────────────
#  packages.nix: programs installed system-wide, plus Steam.
#
#  Most apps are per user instead: home/packages.nix. Put a program
#  here when it's a system tool or needed outside your session.
# ─────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  nixpkgs = {
    config = {
      allowUnfree = true;
    };
  };

  programs = {
    steam = {
      enable = true;
    };
  };

  environment = {
    systemPackages = with pkgs; [
      git
      xfwm4
      feh
      alacritty
      bash
      wget
      curl
      tmux
      nmap
      util-linux # fdisk, lsblk, mount, etc.
      pciutils
      usbutils
      lshw
      bluez
      clinfo
      ffmpeg
      virtualgl
      vulkan-tools
      wayland-utils
      gpu-viewer
      firmware-updater
      firmware-manager
      ncdu
      htop
      python3
      libvirt
      nfs-utils
      cifs-utils
      wsdd
      direnv
      libnfs
      wtype
      kdePackages.partitionmanager
      gparted
      kdePackages.discover # For Flatpak or fwupd firmware update service
      syncthing
      dig
      qemu
      nix-du
      duf
      wineWow64Packages.stable
      winetricks
      dosbox
      adwaita-icon-theme
      nwg-displays
    ] ++ (with kdePackages; [
      # Dolphin file manager and its extras
      dolphin
      dolphin-plugins
      kio-extras
      kio-fuse
      kio-admin
      ffmpegthumbs
      kdegraphics-thumbnailers
      breeze-icons
      ark
    ]);
  };
}
