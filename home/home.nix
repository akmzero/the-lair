{ lib, pkgs, pkgs-unstable, nixpaks, hyprcap, username, host, homeStateVersion, ... }:

let
  flake = "/home/${username}/nixos";
  vscodeSettings = {
    "extensions.autoUpdate" = false;
    "extensions.autoCheckUpdates" = false;
    "update.mode" = "none";
    "nix.enableLanguageServer" = true;
    "nix.serverPath" = "nixd";
    "nix.serverSettings" = {
      nixd = {
        formatting.command = [ "nixfmt" ];
        nixpkgs.expr = "import (builtins.getFlake \"${flake}\").inputs.nixpkgs { }";
        options = {
          nixos.expr = "(builtins.getFlake \"${flake}\").nixosConfigurations.${host}.options";
          home-manager.expr = "(builtins.getFlake \"${flake}\").nixosConfigurations.${host}.options.home-manager.users.type.getSubOptions []";
        };
      };
    };
  };
in
{
  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = homeStateVersion; 
    pointerCursor = {
      gtk = {
        enable = true;   # same cursor in GTK apps
      };
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size = 24;
    };
    activation = {
      hyprMonitorsConf = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
        run mkdir -p "$HOME/.config/hypr"
        [ -e "$HOME/.config/hypr/monitors.conf" ] || run touch "$HOME/.config/hypr/monitors.conf"
      '';
      vscodeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        f="$HOME/.config/Code/User/settings.json"
        nix_settings=${pkgs.writeText "vscode-settings.json" (builtins.toJSON vscodeSettings)}
        run mkdir -p "$HOME/.config/Code/User"
        if [ -L "$f" ]; then run rm "$f"; fi
        if [ ! -e "$f" ]; then run cp "$nix_settings" "$f"; run chmod u+w "$f"; fi
        if [[ ! -v DRY_RUN ]]; then
          if ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$f" "$nix_settings" > "$f.new"; then
            mv "$f.new" "$f"
          else
            rm -f "$f.new"
            echo "VS Code settings.json isn't plain JSON (comments?); left unchanged" >&2
          fi
        fi
      '';
    };
  };
  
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
        "kdeglobals" = {
          source = "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors";
          force = true;
        };
      };
      desktopEntries = {
        signal = {
          name = "Signal";
          exec = "signal-desktop --password-store=gnome-libsecret %U";
          icon = "signal-desktop";
          categories = [ "Network" "InstantMessaging" ];
        };
      };
    };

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

  programs = {
    home-manager = {
      enable = true;
    };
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
    git = {
      enable = true;
      includes = [
        { path = "~/.config/git/identity"; }
      ];
      settings = {
        init.defaultBranch = "main";
        pull.rebase = false;
        color.ui = "auto";
      };
    };
    bash = {
      enable = true;
      bashrcExtra = ''
        # launch a GUI app fully detached from this terminal
        gui() { setsid "$@" >/dev/null 2>&1 </dev/null & }

        # block wall/write-style broadcasts into this tty
        mesg n 2>/dev/null || true
      '';
      shellAliases = {
        rebuild = "sudo nixos-rebuild switch --flake ~/nixos#$(hostname | sed s/^the-//)";
        deploy-builder = "nixos-rebuild switch --flake ~/nixos#builder --target-host nomad@the-builder --build-host nomad@the-builder --sudo --ask-sudo-password";
        gc-roots = "nix-store --gc --print-roots 2>/dev/null | sed -E 's/^\"?([^\"]*)\"? -> .*$/\\1/' | grep -E '/result(-[^/]*)?$|/\\.direnv/' | sort -u";
      };
    };
    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          serverAliveInterval = 60;
          serverAliveCountMax = 3;
        };
      };
      includes = [ "~/.ssh/config.local" ];
    };
    firefox = let
      ext = slug: id: private: {
        name = id;
        value = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
          installation_mode = "force_installed";
          private_browsing = private;
        };
      };
    in {
      enable = true;
      configPath = ".mozilla/firefox";
      policies = {
        DisableAppUpdate = true;
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        OfferToSaveLogins = false;
        HardwareAcceleration = true;
        ExtensionSettings = builtins.listToAttrs [
          (ext "noscript"                   "{73a6fe31-595d-460b-a920-fcc0f8843232}" true)
          (ext "bitwarden-password-manager" "{446900e4-71c2-419f-a6a7-df9c091e268b}" true)
          (ext "simplelogin"                "addon@simplelogin"                      true)
          (ext "karakeep"                   "addon@karakeep.app"                     true)
          (ext "privacy-badger17"           "jid1-MnnxcxisBPnSXQ@jetpack"            true)
          (ext "ublock-origin"              "uBlock0@raymondhill.net"                true)
          (ext "darkreader"                 "addon@darkreader.org"                   true)
          (ext "metubedownloader"           "{6c6751df-7510-4e27-9637-9ae354c86f8c}" true)
        ];
      };
    };
    chromium = {
      enable = true;
      package = pkgs.chromium;
      commandLineArgs = [
        "--disable-features=AutofillSavePaymentMethods"
        "--ignore-gpu-blocklist"
        "--enable-gpu-rasterization"
        "--enable-zero-copy"
        "--enable-features=VaapiVideoDecoder,VaapiVideoEncoder"
      ];
      extensions = [
        { id = "kefcfmgmlhmankjmnbijimhofdjekbop"; } # ChangeDetecion.io
        { id = "nngceckbapebfimnlniiiahkandclblb"; } # Bitwarden
        { id = "dphilobhebphkdjbpfohgikllaljmgbn"; } # SimpleLogin
        { id = "hmgpakheknboplhmlicfkkgjipfabmhp"; } # Privacy Payments
        { id = "kgcjekpmcjjogibpjebkhaanilehneje"; } # Hoarder/Karakeep
        { id = "aapbdbdomjkkjkaonfhkkikfgjllcleb"; } # Google Translate
        { id = "cclelndahbckbenkjhflpdbgdldlbecc"; } # Extract Cookies
        { id = "fbmkmdnlhacefjljljlbhkodfmfkijdh"; } # MeTube Sender
        { id = "pkehgijcmpdhfbdbbnkijodmdjhbjlgp"; } # Privacy Badger EFF
        { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; } # Ublock Origin Light
      ];
    };
    vscode = {
      enable = true;
      package = pkgs-unstable.vscode;
      mutableExtensionsDir = false; 
      profiles.default = {
        #extensions = with pkgs-unstable.vscode-extensions; [
        extensions = with pkgs.vscode-extensions; [
          ms-azuretools.vscode-docker
          ms-vscode-remote.remote-ssh
          ms-vscode-remote.remote-containers
          jnoortheen.nix-ide
          ms-python.vscode-pylance
          ms-python.python
          ms-python.debugpy
          ms-vscode-remote.remote-ssh-edit
          tailscale.vscode-tailscale
          redhat.ansible
          #ms-azuretools.vscode-azureterraform
          ms-vscode.cpptools-extension-pack
          ms-azuretools.vscode-containers
          #ms-vscode.remote-server
          #hashicorp.terraform
        ];
      };
    };
  };

  services = {
    kdeconnect = {
      enable = true;
      indicator = true;
    };
    trayscale = {
      enable = true;
      hideWindow = true;
    };
    mako = {
      enable = true;
    };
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
    network-manager-applet = {
      enable = true;
    };
    blueman-applet = {
      enable = true;
    };
  };

  fonts = {
    fontconfig = {
      enable = true;
    };
  };

  gtk = {
    enable = true;
    colorScheme = "dark";
  };

  home.packages = with pkgs; [
    sops
    terraform
    ansible
    obsidian
    fuse
    vlc
    signal-desktop
    freecad-wayland
    moonlight-qt
    chirp
    bitwarden-desktop
    rtl-sdr
    gqrx
    kicad
    kdiff3
    kdePackages.isoimagewriter
    kdePackages.kcalc
    obs-studio
    libreoffice
    hashcat
    hashcat-utils
    wireshark
    ghidra
    openscad
    gamescope
    #zoom-us
    #kon
    nixd
    gsettings-desktop-schemas
    #glibm
    nixfmt
    #teams-for-linux
    dbeaver-bin
    cheese
    #Hyprland Shell Sofware
    fuzzel
    hyprlock
    hyprpolkitagent
    grim
    slurp
    wl-clipboard
    brightnessctl
    pamixer
    playerctl
    noto-fonts
    networkmanagerapplet
    nerd-fonts.jetbrains-mono
    pavucontrol
    lutris 
    networkmanager_dmenu
    rustdesk-flutter
    ] ++ (with pkgs-unstable; [
      orca-slicer
      #rustdesk-flutter
      trayscale
    #]) ++ (with nixpaks; [
      #brave
      #ferdium
    ]) ++ [
      hyprcap
    ];
}