# ─────────────────────────────────────────────────────────────
#  HP ZBook Firefly 14 G7: i7-10610U Comet Lake, Intel UHD graphics
#  only (no NVIDIA), Intel AX201 Wi-Fi/Bluetooth. Used by weevil.
#
#  nixos-hardware has no ZBook profile, so this uses the same Comet Lake
#  CPU/GPU settings as its T14 Gen 1 Intel profile (what nomad and lurker
#  use), plus its generic laptop and SSD pieces.
#
#  Imported by hosts/weevil. Disk/hostname stay there.
# ─────────────────────────────────────────────────────────────
{ nixos-hardware, ... }:

{
  imports = [
    # Comet Lake CPU + Intel GPU: i915 with GuC/HuC firmware, the
    # intel-media-driver for VA-API, the compute runtime for this GPU
    # generation, microcode. Not exported as a named module, so by path.
    "${nixos-hardware}/common/cpu/intel/comet-lake"
    # Laptop + SSD defaults.
    nixos-hardware.nixosModules.common-pc-laptop
    nixos-hardware.nixosModules.common-pc-laptop-ssd
    # Wi-Fi/Bluetooth power tweaks (shared with nomad and lurker).
    ./intel-ax201.nix
  ];

  # Firmware for Wi-Fi, Bluetooth and the SOF audio DSP (built-in mics).
  hardware.enableRedistributableFirmware = true;

  hardware.graphics.enable = true;

  services = {
    # Thunderbolt 3 ports.
    hardware.bolt.enable = true;
    # Intel thermal daemon; HP's firmware works with it (no throttled needed).
    thermald.enable = true;
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";   # Intel media driver for video decode
  };
}
