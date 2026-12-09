{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../nixos/hardware/p14s-gen1-intel.nix
  ];

  networking = {
    hostName = "the-lurker";
  };

  boot = {
    initrd = {
      luks = {
        devices."luks-b7398499-ce82-4140-991e-a50fae4f12e2" = {
          device = "/dev/disk/by-uuid/b7398499-ce82-4140-991e-a50fae4f12e2";
        };
      };
    };
    resumeDevice = "/dev/mapper/luks-b7398499-ce82-4140-991e-a50fae4f12e2";
  };

  system.stateVersion = "26.05";
}
