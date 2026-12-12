# ─────────────────────────────────────────────────────────────
#  theme.nix: dark mode for GTK and KDE/Qt apps, cursor, fonts.
#
#  The system-wide Qt theme is in nixos/desktop.nix.
# ─────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  home = {
    pointerCursor = {
      gtk = {
        enable = true;   # same cursor in GTK apps
      };
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size = 24;
    };
  };

  gtk = {
    enable = true;
    colorScheme = "dark";
  };

  # KDE apps (Dolphin, Ark, ...) read their colours from kdeglobals.
  xdg = {
    configFile = {
      "kdeglobals" = {
        source = "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors";
        force = true;
      };
    };
  };

  fonts = {
    fontconfig = {
      enable = true;
    };
  };
}
