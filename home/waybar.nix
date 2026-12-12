# ─────────────────────────────────────────────────────────────
#  waybar.nix: the top bar, its power menu and Wi-Fi menu, and the
#  apps that sit in its tray.
# ─────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  programs = {
    waybar = let
      icon = hex: builtins.fromJSON ''"\u${hex}"'';
      powerMenu = pkgs.writeShellScript "power-menu" ''
        choice=$(printf '%s\n' "Lock" "Sleep" "Hibernate" "Restart" "Shut down" "Log out" \
          | ${pkgs.fuzzel}/bin/fuzzel --dmenu --prompt "Power: " --lines 6)
        case "$choice" in
          "Lock")      loginctl lock-session ;;
          "Sleep")     systemctl suspend-then-hibernate ;;
          "Hibernate") systemctl hibernate ;;
          "Restart")   systemctl reboot ;;
          "Shut down") systemctl poweroff ;;
          "Log out")   uwsm stop ;;
        esac
      '';
    in {
      enable = true;
      systemd = {
        enable = true;
        targets = [ "graphical-session.target" ];
      };
      style = ''
        @import url("${pkgs.waybar}/etc/xdg/waybar/style.css");

        #custom-power {
          padding: 0 14px;
          font-size: 18px;
          color: #ffffff;
          background-color: #c62828;
        }
        #custom-power:hover {
          background-color: #e53935;
        }
      '';
      settings = {
        mainBar = {
          layer = "top";
          position = "top";
          height = 30;
          modules-left = [ "hyprland/workspaces" ];
          modules-center = [ "clock" ];
          modules-right = [
            "idle_inhibitor"
            "power-profiles-daemon"
            "tray"
            "network"
            "pulseaudio"
            "battery"
            "custom/power"
          ];
          idle_inhibitor = {
            format = "{icon}";
            format-icons = {
              activated = "!";
              deactivated = icon "f186";
            };
            tooltip-format-activated = "Stay awake: ON";
            tooltip-format-deactivated = "Stay awake: Off";
          };
          "power-profiles-daemon" = {
            format = "{icon}";
            tooltip = true;
            tooltip-format = "Power profile: {profile}\nDriver: {driver}";
            format-icons = {
              default = icon "f0e7";
              performance = icon "f135";
              balanced = icon "f24e";
              power-saver = icon "f06c";
            };
          };
          "hyprland/workspaces" = {
            format = "{id} {windows}";
            format-window-separator = " ";
            window-rewrite-default = icon "f2d0";
            window-rewrite = {
              "class<firefox>"          = icon "f269";
              "class<brave-browser>"    = icon "f268";
              "class<[Cc]ode>"          = icon "f121";
              "class<kitty|Alacritty>"  = icon "f120";
              "class<org.kde.dolphin>"  = icon "f07b";
              "class<steam>"            = icon "f1b6";
              "class<[Ss]ignal>"        = icon "f075";
            };
          };
          clock = {
            format = "{:%a %d %b  %H:%M}";
          };
          network = {
            format-wifi = "${icon "f1eb"}  {essid}";
            format-ethernet = "${icon "f0e8"}  wired";
            format-disconnected = "${icon "f127"}  offline";
            on-click = "networkmanager_dmenu";
            on-click-right = "nm-connection-editor";
          };
          battery = {
            format = "{capacity}% {icon}";
            format-icons = map icon [ "f244" "f243" "f242" "f241" "f240" ];
            states = { warning = 30; critical = 15; };
          };
          pulseaudio = {
            format = "{volume}% {icon}";
            format-muted = "${icon "f026"} muted";
            format-icons.default = map icon [ "f026" "f027" "f028" ];
            on-click = "pavucontrol";
          };
          "custom/power" = {
            format = icon "f011";
            tooltip = false;
            on-click = "${powerMenu}";
          };
        };
      };
    };
  };

  # Wi-Fi menu opened by clicking the network item in the bar.
  xdg = {
    configFile = {
      "networkmanager-dmenu/config.ini".text = ''
        [dmenu]
        dmenu_command = fuzzel
        prompt = Wi-Fi
        format = {name}  {sec}  {bars}
        list_saved = False

        [dmenu_passphrase]
        obscure = True

        [editor]
        terminal = alacritty
        gui_if_available = True
        gui = nm-connection-editor
      '';
    };
  };

  # Apps that sit in the bar's tray.
  services = {
    kdeconnect = {
      enable = true;
      indicator = true;
    };
    trayscale = {
      enable = true;
      hideWindow = true;
    };
    network-manager-applet = {
      enable = true;
    };
    blueman-applet = {
      enable = true;
    };
  };
}
