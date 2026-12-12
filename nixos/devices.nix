# ─────────────────────────────────────────────────────────────
#  devices.nix: Bluetooth, printing, power and the lid, firmware
#  updates, USB gadgets (SDR, Flipper Zero, Wireshark USB capture).
#
#  Things specific to one laptop model are in hardware/<model>.nix.
# ─────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    flipperzero = {
      enable = true;
    };
    rtl-sdr = {
      enable = true;
    };
  };

  services = {
    blueman = {
      enable = true;
    };
    printing = {
      enable = true;
      drivers = with pkgs; [
        brlaser
        brgenml1lpr
        brgenml1cupswrapper
        cups-brother-hll3230cdw
      ];
    };
    # Power: profiles in the bar, closing the lid sleeps then hibernates.
    # (Idle sleep is set in home/hyprland.nix.)
    power-profiles-daemon = {
      enable = true;
    };
    tlp = {
      enable = false;
    };
    logind = {
      settings = {
        Login = {
          HandleLidSwitch = "suspend-then-hibernate";
        };
      };
    };
    fwupd = {
      enable = true;
    };
    fstrim = {
      enable = true;
    };
    udev = {
      extraRules = ''
        SUBSYSTEM=="usbmon", GROUP="wireshark", MODE="0640"
      '';
      packages = with pkgs; [
        rtl-sdr
      ];
    };
  };
}
