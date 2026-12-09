{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../nixos/hardware/zbook-firefly-14-g7.nix
  ];

  networking = {
    hostName = "the-weevil";
  };

  boot = {
    initrd = {
      luks = {
        devices."luks-496db3e6-4910-4be4-84d3-b54922a5bd5a" = {
          device = "/dev/disk/by-uuid/496db3e6-4910-4be4-84d3-b54922a5bd5a";
        };
      };
    };
    resumeDevice = "/dev/mapper/luks-496db3e6-4910-4be4-84d3-b54922a5bd5a";
  };

  system.stateVersion = "26.05";
}
