{ pkgs, nixpak }:
let
  mkNixpak = nixpak.lib.nixpak {
    inherit pkgs;
    inherit (pkgs) lib;
  };
  mkSandbox = configFn:
    (mkNixpak { config = configFn; }).config.env;
in
{
  ferdium = mkSandbox (import ./ferdium.nix { inherit pkgs; });
  # brave  = mkSandbox (import ./brave.nix  { inherit pkgs; });
}