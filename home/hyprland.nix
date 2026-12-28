# ─────────────────────────────────────────────────────────────
#  hyprland.nix: the window manager. Keybindings, monitors, idle
#  (lock → screen off → sleep), wallpaper, clipboard, notifications.
#
#  Monitor layout is set with nwg-displays and saved to
#  ~/.config/hypr/monitors.conf (per laptop, not in the repo).
# ─────────────────────────────────────────────────────────────
{ lib, pkgs, ... }:

{
  wayland = {
    windowManager = {
      hyprland = {
        enable = true;
        package = null;
        portalPackage = null;
        plugins = with pkgs.hyprlandPlugins; [
          hy3
        ];
        configType = "hyprlang";
        systemd = {
          variables = [
            "--all"
          ];
        };
        settings = {
          "$mod" = "SUPER";
          "$terminal" = "alacritty";
          "$menu" = "fuzzel";
          monitor = [
            ",preferred,auto,1"
          ];
          source = [
            "~/.config/hypr/monitors.conf"
          ];
          exec-once = [
            "systemctl --user start hyprpolkitagent"
          ];
          general = {
            layout = "hy3";
            gaps_in = 4;
            gaps_out = 8;
            border_size = 2;
          };
          misc = {
            initial_workspace_tracking = 0;
          };
          # Apps that always open floating. Super+V tiles a window again.
          # Find an app's class with `hyprctl clients` while it's open.
          windowrule = [
            "match:class ^(firefox)$, float on"
          ];
          bind = [
            "$mod, Return, exec, $terminal"
            "$mod, D, exec, $menu"
            "$mod, Q, killactive"
            "$mod SHIFT, E, exit"
            "$mod, V, togglefloating"
            "$mod, F, fullscreen"
            "$mod, L, exec, hyprlock"
            "$mod, left,  movefocus, l"
            "$mod, right, movefocus, r"
            "$mod, up,    movefocus, u"
            "$mod, down,  movefocus, d"
            "$mod, W, hy3:makegroup, tab"
            "$mod, E, hy3:makegroup, h"
            "$mod, 1, workspace, 1"
            "$mod, 2, workspace, 2"
            "$mod, 3, workspace, 3"
            "$mod, 4, workspace, 4"
            "$mod, 5, workspace, 5"
            "$mod, 6, workspace, 6"
            "$mod, 7, workspace, 7"
            "$mod, 8, workspace, 8"
            "$mod, 9, workspace, 9"
            "$mod, 0, workspace, 10"
            "$mod SHIFT, 1, movetoworkspace, 1"
            "$mod SHIFT, 2, movetoworkspace, 2"
            "$mod SHIFT, 3, movetoworkspace, 3"
            "$mod SHIFT, 4, movetoworkspace, 4"
            "$mod SHIFT, 5, movetoworkspace, 5"
            "$mod SHIFT, 6, movetoworkspace, 6"
            "$mod SHIFT, 7, movetoworkspace, 7"
            "$mod SHIFT, 8, movetoworkspace, 8"
            "$mod SHIFT, 9, movetoworkspace, 9"
            "$mod SHIFT, 0, movetoworkspace, 10"
            ", Print,       exec, hyprcap -w -c shot region"         # pick an area: save + copy
            "$mod SHIFT, S, exec, hyprcap -w -c shot monitor:active" # whole screen
            "$mod SHIFT, R, exec, hyprcap -w rec region"             # start/stop recording an area
          ];
          bindm = [
            "$mod, mouse:272, movewindow"
            "$mod, mouse:273, resizewindow"
          ];
          bindel = [
            ",XF86AudioRaiseVolume, exec, pamixer -i 5"
            ",XF86AudioLowerVolume, exec, pamixer -d 5"
            ",XF86AudioMute,        exec, pamixer -t"
            ",XF86MonBrightnessUp,   exec, brightnessctl set 5%+"
            ",XF86MonBrightnessDown, exec, brightnessctl set 5%-"
          ];
        };
      };
    };
  };

  # Make sure ~/.config/hypr/monitors.conf exists (sourced above).
  home = {
    activation = {
      hyprMonitorsConf = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
        run mkdir -p "$HOME/.config/hypr"
        [ -e "$HOME/.config/hypr/monitors.conf" ] || run touch "$HOME/.config/hypr/monitors.conf"
      '';
    };
  };

  services = {
    # Idle: lock at 10 min, screen off at 11, sleep at 30.
    hypridle = {
      enable = true;
      settings = {
        general = {
          lock_cmd = "pidof hyprlock || hyprlock";
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "hyprctl dispatch dpms on";
        };
        listener = [
          { timeout = 600;  on-timeout = "loginctl lock-session"; }                                              # 10 min: lock
          { timeout = 660;  on-timeout = "hyprctl dispatch dpms off"; on-resume = "hyprctl dispatch dpms on"; }  # 11 min: screen off
          { timeout = 1800; on-timeout = "systemctl suspend-then-hibernate"; }                                   # 30 min: sleep, hibernate later
        ];
      };
    };
    hyprpaper = {
      enable = true;
    };
    cliphist = {
      enable = true;
    };
    mako = {
      enable = true;
    };
  };
}
