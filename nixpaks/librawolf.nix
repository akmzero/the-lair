{ pkgs, nixpak, lib }:

let
  mkNixPak = nixpak.lib.nixpak {
    inherit pkgs lib;
  };
in
mkNixPak {
  #name = "librewolfSandbox";
  config = { sloth, ... }: {
    app.package = pkgs.librewolf;
    app.binPath = "bin/librewolf";

    dbus.enable = true;
    dbus.policies = {
      "org.freedesktop.DBus" = "talk";
      "ca.desrt.dconf"        = "talk";
    };

    flatpak.appId = "org.nixpak.LibreWolf"; # Set a Flatpak-like AppID

    env = {
      SSL_CERT_FILE     = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
      NIX_SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
    };

    bubblewrap = {
      network = true;
      bind.rw = [
        # config store
        (sloth.concat' sloth.homeDir "/.local/share/nixpak/librewolf/config")
        # user runtime dir (X11 socket)
        (sloth.env "XDG_RUNTIME_DIR")
        # Downloads, music, etc.
        (sloth.concat' sloth.homeDir "/librewolf-downloads")
      ];
      bind.dev = [
        "/dev/dri"  # GPU access
      ];
    };
  };
}
