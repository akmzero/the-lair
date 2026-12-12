# ─────────────────────────────────────────────────────────────
#  common.nix: settings every machine shares, the builder included.
#
#  Loaded by nixos/default.nix (laptops) and directly by the builder
#  (flake.nix). Builder-only extras live in hosts/builder/default.nix.
# ─────────────────────────────────────────────────────────────
{ lib, ... }:

{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      download-buffer-size = 1000000000; # 1 GB
      # Where ready-made packages are downloaded from, and their signing keys.
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
        "https://hyprland.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      ];
      trusted-users = [
        "root"
        "@wheel"
      ];
      max-jobs = "auto";
      cores = 0;
    };
    # No automatic cleanup on the laptops: run nix-collect-garbage yourself.
    # The builder turns it on in hosts/builder/default.nix.
    gc = {
      automatic = lib.mkDefault false;
    };
  };

  time = {
    timeZone = "America/New_York";
  };

  i18n = {
    defaultLocale = "en_US.UTF-8";
  };
}
