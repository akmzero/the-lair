# ─────────────────────────────────────────────────────────────
#  luks.nix: settings for every encrypted drive on every laptop.
#
#  Applies to each boot.initrd.luks.devices entry, wherever it's
#  defined (hosts/<name>/default.nix or hardware-configuration.nix),
#  so new machines get it without listing their drives here.
# ─────────────────────────────────────────────────────────────
{ lib, ... }:

{
  options.boot.initrd.luks.devices = lib.mkOption {
    type = lib.types.attrsOf (lib.types.submodule {
      # Show nothing while typing the passphrase at boot (systemd's
      # default prints a * per key). Tab at the prompt still toggles it.
      crypttabExtraOpts = [ "password-echo=no" ];
    });
  };
}
