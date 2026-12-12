# ─────────────────────────────────────────────────────────────
#  ThinkPad P14s Gen 1 (Intel): i7-10x10U Comet Lake + Quadro P520.
#  Shared by nomad and lurker.
#
#  nixos-hardware has no P14s Gen 1 Intel profile. The T14 Gen 1 Intel
#  is the same machine with a different NVIDIA chip (MX330 vs P520, both
#  Pascal GP108 at the same PCI address), so we start from that and add
#  what's specific to this laptop here.
#
#  Imported by hosts/nomad and hosts/lurker. Disk/hostname stay there.
# ─────────────────────────────────────────────────────────────
{ config, lib, pkgs, nixos-hardware, ... }:

{
  imports = [
    # Comet Lake CPU + Intel GPU (i915, GuC/HuC, VA-API), ThinkPad
    # trackpoint, laptop + SSD defaults (fstrim), microcode.
    nixos-hardware.nixosModules.lenovo-thinkpad-t14-intel-gen1
    # Wi-Fi/Bluetooth power tweaks (shared with weevil).
    ./intel-ax201.nix
  ];

  boot = {
    # 6.12 is a long-term-support kernel.
    kernelPackages = pkgs.linuxPackages_6_12;
    # The nixos-hardware T14 profile sets acpi_backlight=native; on this
    # panel "video" gives the full brightness range. The kernel uses the
    # last value given, so put ours at the end.
    kernelParams = lib.mkAfter [ "acpi_backlight=video" ];
    blacklistedKernelModules = [
      "nouveau"   # the proprietary NVIDIA driver is used instead
    ];
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "usbhid"
        "usb_storage"
      ];
      # i915 in initrd is added by nixos-hardware (common/gpu/intel).
    };
    # Use the SOF audio driver directly; auto-detection crashed on lurker
    # (no sound).
    extraModprobeConfig = ''
      options snd-intel-dspcfg dsp_driver=3
    '';
  };

  powerManagement = {
    enable = false;
  };

  services = {
    # Thunderbolt 3 port.
    hardware.bolt.enable = true;
    # Lenovo's firmware throttles Comet Lake too early; throttled fixes it.
    # thermald conflicts with throttled, so keep it off.
    throttled.enable = true;
    thermald.enable = lib.mkForce false;
    xserver.videoDrivers = [
      "modesetting"
      "nvidia"
    ];
  };

  hardware = {
    graphics = {
      enable = true;
      # nixos-hardware already adds intel-media-driver and the compute runtime.
      extraPackages = with pkgs; [
        libva-vdpau-driver
        libvdpau-va-gl
        nvidia-vaapi-driver
      ];
    };
    nvidia = {
      modesetting.enable = true;
      powerManagement = {
        enable = true;
        finegrained = false;   # needs Turing or newer; the P520 is Pascal
      };
      open = false;            # the open kernel module doesn't support Pascal
      nvidiaSettings = true;
      # NVIDIA dropped Pascal after the 580 driver series. nixpkgs' "stable"
      # is now 595, which no longer drives the P520, so pin 580.
      package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
      prime = {
        offload = {
          enable = true;
          enableOffloadCmd = true;   # `nvidia-offload <app>`
        };
        intelBusId = "PCI:0:2:0";    # 00:02.0 UHD Graphics
        nvidiaBusId = "PCI:45:0:0";  # 2d:00.0 Quadro P520
      };
    };
  };

  # NixOS attaches NVIDIA's sleep steps only to plain suspend and hibernate.
  # The lid and hypridle use suspend-then-hibernate, where the driver then
  # refuses to suspend and the whole sleep is cancelled. Attach them there too.
  # (Driver 595+ can do this by itself; the P520 is stuck on 580.)
  systemd.services = {
    nvidia-suspend = {
      before = [ "systemd-suspend-then-hibernate.service" ];
      requiredBy = [ "systemd-suspend-then-hibernate.service" ];
    };
    nvidia-resume = {
      after = [ "systemd-suspend-then-hibernate.service" ];
      requiredBy = [ "systemd-suspend-then-hibernate.service" ];
    };
  };

  environment = {
    systemPackages = with pkgs; [
      throttled
    ];
    sessionVariables = {
      LIBVA_DRIVER_NAME = "iHD";   # Intel media driver for video decode
    };
  };
}
