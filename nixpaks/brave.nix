{ pkgs, nixpak, lib }:

let
  mkNixPak = nixpak.lib.nixpak {
    inherit pkgs lib;
  };
in
mkNixPak {
  #name = "brave";
  config = { sloth, ... }: {
    app.package = pkgs.brave;
    app.binPath = "bin/brave";

    dbus.enable = true;
    dbus.policies = {
      "org.freedesktop.DBus"               = "talk";
      "ca.desrt.dconf"                     = "talk";
      "org.freedesktop.portal.FileChooser" = "talk";
      "org.freedesktop.portal.Desktop"     = "talk";  # XDG portals (file picker, etc.)
    };

    #flatpak.appId = "org.nixpak.brave"; # Set a Flatpak-like AppID

    bubblewrap = {
      network = true;
      bind.rw = [
        # config store
        (sloth.concat' sloth.homeDir "/.local/share/nixpak/brave/config")
        # user runtime dir (X11 socket)
        (sloth.env "XDG_RUNTIME_DIR")
        # Downloads, music, etc.
        (sloth.concat' sloth.homeDir "/Downloads")
      ];
      bind.dev = [
        "/dev/dri"  # GPU access
      ];
    };
  };
}
