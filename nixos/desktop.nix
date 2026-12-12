# ─────────────────────────────────────────────────────────────
#  desktop.nix: Hyprland, the login screen, sound, theme.
#
#  Hyprland's own settings (keybindings, monitors, idle/lock) are per
#  user, in home/hyprland.nix.
# ─────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  programs = {
    hyprland = {
      enable = true;
      withUWSM = true;
    };
    dconf = {
      enable = true;
    };
  };

  services = {
    # Login screen: tuigreet, then Hyprland.
    greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --background matrix --matrix-speed 0.2,0.8 --cmd 'uwsm start hyprland-uwsm.desktop'";
          user = "greeter";
        };
      };
    };
    # Stores passwords for apps (Signal, VS Code, ...); unlocked at login.
    gnome = {
      gnome-keyring = {
        enable = true;
      };
    };
    xserver = {
      enable = true; # Enable the X11 windowing system.
      xkb = {
        layout = "us";
        variant = "";
      };
    };
    # Sound
    pulseaudio = { # PulseAudio has been superseded by PipeWire.
      enable = false;
    };
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse = {
        enable = true;
      };
    };
  };

  security = {
    rtkit = {
      enable = true;
    };
    pam = {
      services = {
        greetd = {
          enableGnomeKeyring = true;
        };
      };
    };
  };

  xdg = {
    portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
      ];
    };
  };

  qt = {
    enable = true;
    platformTheme = "kde";
    style = "breeze";
  };

  environment = {
    sessionVariables = {
      NIXOS_OZONE_WL = "1";
    };
  };
}
