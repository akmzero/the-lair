{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../nixos/hardware/p14s-gen1-intel.nix
  ];

  networking = {
    hostName = "the-nomad";
  };

  boot = {
    initrd = {
      luks = {
        devices."cryptroot" = {
          device = "/dev/disk/by-partlabel/NIXOS_LUKS";
          allowDiscards = true;
        };
      };
    };
    resumeDevice = "/dev/disk/by-label/swap";
  };

  swapDevices = [
    { device = "/dev/disk/by-label/swap"; }
  ];

  system.stateVersion = "25.11";
}
