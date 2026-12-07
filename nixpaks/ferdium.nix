{ pkgs }:
{ sloth, ... }: {
  app.package = pkgs.ferdium.overrideAttrs (old: {
    meta = (old.meta or {}) // {
      mainProgram = "ferdium";
    };
  });

  flatpak.appId = "org.ferdium.Ferdium";

  dbus = {
    enable = true;
    policies = {
      "org.freedesktop.Notifications"       = "talk";
      "org.freedesktop.portal.Desktop"      = "talk";
      "org.freedesktop.portal.FileChooser"  = "talk";
      "org.freedesktop.portal.OpenURI"      = "talk";
      "org.freedesktop.portal.Notification" = "talk";
      "org.freedesktop.portal.ScreenCast"   = "talk";
      "org.freedesktop.secrets"             = "talk";
      "org.gnome.keyring.SystemPrompter"    = "talk";
      "org.kde.kwalletd5"                   = "talk";
      "org.kde.kwalletd6"                   = "talk";
      "org.freedesktop.NetworkManager"      = "talk";
      "org.kde.StatusNotifierWatcher"       = "talk";
    };
  };

  bubblewrap = {
    network = true;
    sockets = {
      wayland  = true;
      x11      = true;
      pulse    = true;
      pipewire = true;
    };
    bind.rw = [
      (sloth.concat' sloth.xdgConfigHome "/Ferdium")
      (sloth.concat' sloth.xdgDataHome   "/Ferdium")
      (sloth.concat' sloth.xdgCacheHome  "/Ferdium")
      sloth.xdgDownloadDir
    ];
    bind.ro = [
      "/etc/fonts"
      "/etc/ssl/certs"
      "/etc/resolv.conf"
      "/etc/hosts"
      "/etc/nsswitch.conf"
      "/etc/passwd"
      "/etc/group"
      "${pkgs.adwaita-icon-theme}/share"
      "${pkgs.hicolor-icon-theme}/share"
    ];
    bind.dev = [ "/dev/dri" "/dev/snd" ];
    env = {
      OZONE_PLATFORM               = "wayland";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      ELECTRON_NO_SANDBOX          = "1";
      LIBVA_DRIVER_NAME            = "nvidia";
    };
  };
}