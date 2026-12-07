# ─────────────────────────────────────────────────────────────
#  ThinkPad P14s Gen 1 (Intel): i7-10x10U Comet Lake + Quadro P520.
#  Shared by nomad and lurker.
#
#  nixos-hardware has no P14s Gen 1 Intel profile. The T14 Gen 1 Intel
#  is the same machine with a different NVIDIA chip (MX330 vs P520, both
#  Pascal GP108 at the same PCI address), so we start from that and add
#  what's specific to this laptop here.
#
#  Disk/hostname stay in hosts/<name>/default.nix.
# ─────────────────────────────────────────────────────────────
{ config, lib, pkgs, nixos-hardware, ... }:

{
  imports = [
    # Comet Lake CPU + Intel GPU (i915, GuC/HuC, VA-API), ThinkPad
    # trackpoint, laptop + SSD defaults (fstrim), microcode.
    nixos-hardware.nixosModules.lenovo-thinkpad-t14-intel-gen1
  ];

  boot = {
    # 6.12 is a long-term-support kernel.
    kernelPackages = pkgs.linuxPackages_6_12;
    kernelModules = [
      "btusb"
    ];
    kernelParams = lib.mkMerge [
      [ "btusb.enable_autosuspend=0" ]
      # The nixos-hardware T14 profile sets acpi_backlight=native; on this
      # panel "video" gives the full brightness range. The kernel uses the
      # last value given, so put ours at the end.
      (lib.mkAfter [ "acpi_backlight=video" ])
    ];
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
    # Intel AX201 Wi-Fi: keep the radio from changing power states, which
    # disrupts Bluetooth audio on this card.
    extraModprobeConfig = ''
      options iwlwifi power_save=0
      options iwlwifi uapsd_disable=1
      options iwlwifi d0i3_disable=1
      options iwlmvm power_scheme=1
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
    udev.extraRules = ''
      # Keep the Intel Bluetooth controller from autosuspending (drops audio).
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="8087", ATTR{idProduct}=="0026", TEST=="power/control", ATTR{power/control}="on"
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="8087", ATTR{idProduct}=="0029", TEST=="power/control", ATTR{power/control}="on"
    '';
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

  environment = {
    systemPackages = with pkgs; [
      throttled
    ];
    sessionVariables = {
      LIBVA_DRIVER_NAME = "iHD";   # Intel media driver for video decode
    };
  };

  # Extra boot-menu entry "battery-saver": NVIDIA switched off completely.
  # Pick it when you're on battery and don't need the P520.
  specialisation.battery-saver.configuration = {
    system.nixos.tags = [ "battery-saver" ];
    imports = [
      nixos-hardware.nixosModules.common-gpu-nvidia-disable
    ];
    hardware.nvidia = {
      prime.offload.enable = lib.mkForce false;
      prime.offload.enableOffloadCmd = lib.mkForce false;
      powerManagement.enable = lib.mkForce false;
    };
    services.xserver.videoDrivers = lib.mkForce [ "modesetting" ];
  };
}
