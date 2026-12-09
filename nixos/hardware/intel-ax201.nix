# ─────────────────────────────────────────────────────────────
#  Intel AX201 Wi-Fi + Bluetooth (CNVi, Bluetooth on USB 8087:0026).
#  In the P14s Gen 1 Intel (nomad, lurker) and the ZBook Firefly 14 G7
#  (weevil). Imported by those hardware modules.
#
#  Keeps the radios out of power-saving states that make Bluetooth
#  audio drop out on this card.
# ─────────────────────────────────────────────────────────────
{ ... }:

{
  boot = {
    kernelModules = [
      "btusb"
    ];
    kernelParams = [
      "btusb.enable_autosuspend=0"
    ];
    extraModprobeConfig = ''
      options iwlwifi power_save=0
      options iwlwifi uapsd_disable=1
      options iwlwifi d0i3_disable=1
      options iwlmvm power_scheme=1
    '';
  };

  services.udev.extraRules = ''
    # Keep the Intel Bluetooth controller from autosuspending (drops audio).
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="8087", ATTR{idProduct}=="0026", TEST=="power/control", ATTR{power/control}="on"
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="8087", ATTR{idProduct}=="0029", TEST=="power/control", ATTR{power/control}="on"
  '';
}
