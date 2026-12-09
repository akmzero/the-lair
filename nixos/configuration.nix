{ config, lib, pkgs, pkgs-unstable, username, ... }:

{
  systemd = {
    services = {
      #fprintd = { # https://wiki.nixos.org/wiki/Fingerprint_scanner
      #  wantedBy = [ "multi-user.target" ];
      #  serviceConfig.Type = "simple";
      #  enable = true;
      #};
    };
  };
  qt = {
    enable = true;
    platformTheme = "kde";
    style = "breeze";
  };
  boot = {
    tmp = {
      cleanOnBoot = true;
    };
    loader = {
      systemd-boot = {
        enable = true;
        #configurationLimit = 3;
      };
      efi = {
        canTouchEfiVariables = true;
      };
    };
    kernel = {
      sysctl = {
        "kernel.sysrq" = 1;
        "net.ipv4.ip_default_ttl" = 65;
        "net.ipv6.conf.all.hop_limit" = 65;
      };
    };
  };

  sops = {
    age.keyFile = "/var/lib/sops-nix/key.txt";

    secrets."smb_username".sopsFile = ../secrets/smb.yaml;
    secrets."smb_password".sopsFile = ../secrets/smb.yaml;

    templates."smb-credentials".content = ''
      username=${config.sops.placeholder.smb_username}
      password=${config.sops.placeholder.smb_password}
    '';
    # Home Wi-Fi names, one per line (used by the Tailscale routes script below).
    # Encrypted so they aren't published; only set up once secrets/network.yaml exists.
    secrets."home_ssids" = lib.mkIf (builtins.pathExists ../secrets/network.yaml) {
      sopsFile = ../secrets/network.yaml;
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

  fileSystems = {
    "/mnt/media" = {
      device = "nas:/mnt/blerg/media";
      fsType = "nfs";
      options = [
        "nfsvers=4.2"
        "rw"
      "nofail"
      "x-systemd.automount"
      "noauto"
      "x-systemd.idle-timeout=600"
      "noatime"
      ];
    };
    "/mnt/tdl" = {
      device = "nas:/mnt/blerg/tdl";
      fsType = "nfs";
      options = [
        "nfsvers=4.2"
        "rw"
      "nofail"
      "x-systemd.automount"
      "noauto"
      "x-systemd.idle-timeout=600"
      "noatime"
      ];
    };
  };

  nix = {
    settings = {
      experimental-features = [ 
        "nix-command"
        "flakes"
      ];
      download-buffer-size = 1000000000; # 1Gb
      #auto-optimise-store = true;
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
        "https://hyprland.cachix.org"
      ];
      trusted-substituters = [
        "https://hyprland.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      ];
      trusted-users = [
        "root" "@wheel"
      ];
      max-jobs = "auto";
      cores = 0;
    };
    gc = {
      automatic = false;   # manual cleanup only (nix-collect-garbage)
    };
  };

  services = {
    gnome = {
      gnome-keyring = {
        enable = true;
      };
    };
    fstrim = {
      enable = true;
    };
    logind = {
      settings = {
        Login = {
          HandleLidSwitch = "suspend-then-hibernate";
        };
      };
    };
    blueman = {
      enable = true;
    };
    fwupd = {
      enable = true;
    };
    printing = {
      enable = true;
      drivers = with pkgs; [
        brlaser
        brgenml1lpr
        brgenml1cupswrapper
        cups-brother-hll3230cdw
      ];
    };
    pulseaudio = { # PulseAudio has been supersceded by PipeWire.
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
    gvfs = {
      enable = true;
    };
    udisks2 = {
      enable = true;
    };
    rpcbind = { # Needed for NFS.
      enable = true; 
    };
    xserver = {
      enable = true; # Enable the X11 windowing system. 
      xkb = {
        layout = "us";
        variant = "";
      };
    };
    tlp = {
      enable = false;
    };
    power-profiles-daemon = {
      enable = true;
    };
    udev = {
      extraRules = ''
        SUBSYSTEM=="usbmon", GROUP="wireshark", MODE="0640"
      '';
      packages = with pkgs; [
        rtl-sdr
      ];
    };
    greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --background matrix --matrix-speed 0.2,0.8 --cmd 'uwsm start hyprland-uwsm.desktop'";
          user = "greeter";
        };
      };
    };
    tailscale = {
      enable = true;
      package = pkgs-unstable.tailscale;
      #package = pkgs.tailscale.overrideAttrs { doCheck = false; };
      useRoutingFeatures = "client";
      port = 41641;
      extraSetFlags = [ "--ssh" ]; 
    };
    syncthing = {
      enable = true;
      dataDir = "/home/${username}";
      openDefaultPorts = true;
      configDir = "/home/${username}/.config/syncthing";
      user = username;
      group = "users";
      guiAddress = "127.0.0.1:8384";
      overrideDevices = false;
      overrideFolders = false;
      settings = {
        options = {
          urAccepted = -1;
        };
      };
    };
  };

  programs = {
    dconf = {
      enable = true;
    };
    hyprland = {
      enable = true;
      withUWSM = true;
    };
    steam = {
      enable = true;
    };
  };
  
  time = {
    timeZone = "America/New_York";
  };

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    flipperzero = {
      enable = true;
    };
    rtl-sdr = {
      enable = true;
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

  users = {
    users = {
      ${username} = {
        isNormalUser = true;
      };
    };
    groups = {
      dialout = {
        members = [
          username
        ];
      };
      networkmanager = {
        members = [
          username
        ];
      };
      wheel = {
        members = [
          username
        ];
      };
      plugdev = {
        members = [
          username
        ];
      };
      input = {
        members = [
          username
        ] ;
      };
      wireshark = {
        members = [
          username
        ];
      };
      users = {
        members = [
          username
        ];
      };
      video = {
        members = [
          username
        ];
      };
      render = {
        members = [
          username
        ];
      };
    };
  };

  nixpkgs = {
    config = {
      android_sdk = {
        accept_license = true;
      };
      allowUnfree = true;
      permittedInsecurePackages = [
        "electron-39.8.10" # For Ferdium & Obsidian.
      ];
    };
  };
  
  # Global Packages
  environment = {
    systemPackages = with pkgs; [
      git
      #kitty
      xfwm4
      feh
      alacritty
      bash
      wget
      curl
      tmux
      nmap
      util-linux # https://search.nixos.org/packages?channel=25.05&from=0&size=50&sort=relevance&type=packages&query=fdisk
      pciutils
      usbutils
      lshw
      bluez
      #tailscale
      clinfo
      ffmpeg
      virtualgl
      #glxinfo Renamed to 'mesa-demos'
      vulkan-tools
      wayland-utils
      gpu-viewer
      firmware-updater
      firmware-manager
      ncdu
      htop
      python3
      #python313Packages.pyserial
      #esptool
      #espflash
      libvirt
      nfs-utils
      cifs-utils
      wsdd
      direnv
      libnfs
      #s-tui
      wtype
      kdePackages.partitionmanager
      gparted
      kdePackages.discover # For Flatpak or fwupd firmware update sevice
      #rclone
      #plasma5Packages.plasma-thunderbolt
      syncthing
      dig
      qemu
      nix-du
      duf
      #lbry-desktop
      #androidsdk-tools
      #brpi-imager
      #sweethome3d
      #sweethome3d.TexturesLibraryEditor
      #sweethome3d.FurnitureLibraryEditor
      #stress-ng
      wineWow64Packages.stable
      winetricks
      dosbox
      adwaita-icon-theme
      nwg-displays
      ] ++ (with kdePackages; [
        dolphin
        dolphin-plugins        
        kio-extras             
        kio-fuse               
        kio-admin              
        ffmpegthumbs           
        kdegraphics-thumbnailers
        breeze-icons           
        ark                    
      ]);
    sessionVariables = { 
      NIXOS_OZONE_WL = "1";
    };
  };

  networking = {
    enableIPv6 = true;
    interfaces = {
      tailscale0 = {
      };
    };
    useNetworkd = false;
    networkmanager = {
      enable = true;
      dispatcherScripts = [
        {
          type = "basic";
          source = pkgs.writeShellScript "tailscale-routes-by-ssid" ''
            # Home Wi-Fi → LAN direct (routes off). Anywhere else → reach home through Tailscale.
            # Home network names come from the encrypted secret (one per line).
            homeSSIDs=/run/secrets/home_ssids
            [ "$2" = "up" ] || exit 0
            [ -r "$homeSSIDs" ] || exit 0      # no list yet: leave Tailscale as it is
            ssid=$(${pkgs.networkmanager}/bin/nmcli -t -f active,ssid dev wifi | ${pkgs.gnugrep}/bin/grep '^yes:' | cut -d: -f2-)
            if [ -n "$ssid" ] && ${pkgs.gnugrep}/bin/grep -qxF -f "$homeSSIDs" <<<"$ssid"; then
              ${pkgs-unstable.tailscale}/bin/tailscale set --accept-routes=false
            else
              ${pkgs-unstable.tailscale}/bin/tailscale set --accept-routes=true
            fi
          '';
        }
      ];
    };
    firewall = {
      enable = true;
      allowedTCPPorts = [ 
        8384 # Syncthing port for remote access to GUI
        22000 # Syncthing port for sync traffic
        1234 # RTL-SDR
      ];
      allowedTCPPortRanges = [
        { from = 1714; to = 1764; } # For KDE Connect: https://wiki.nixos.org/wiki/KDE_Connect
      ];
      allowedUDPPortRanges = [
        { from = 1714; to = 1764; }# For KDE Connect: https://wiki.nixos.org/wiki/KDE_Connect
      ];
      allowedUDPPorts = [ 
        22000 # Syncthing port for sync traffic
        21027 # Syncthing port for discovery
        41641 # Tailscale
      ];
      extraCommands = ''
        #SMB
        iptables -t raw -A OUTPUT -p udp -m udp --dport 137 -j CT --helper netbios-ns
        #Accept incoming multicast packets (for discovery or multicast services)
        iptables -I INPUT -m pkttype --pkt-type multicast -j ACCEPT
        # For KDE Connect: https://userbase.kde.org/KDEConnect#iptables
        #iptables -I INPUT -i enp0s31f6 -p udp --dport 1714:1764 -m state --state NEW,ESTABLISHED -j ACCEPT
        #iptables -I INPUT -i enp0s31f6 -p tcp --dport 1714:1764 -m state --state NEW,ESTABLISHED -j ACCEPT
        #iptables -A OUTPUT -o enp0s31f6 -p udp --sport 1714:1764 -m state --state NEW,ESTABLISHED -j ACCEPT
        #iptables -A OUTPUT -o enp0s31f6 -p tcp --sport 1714:1764 -m state --state NEW,ESTABLISHED -j ACCEPT
      '';
      trustedInterfaces = [
        "tailscale0"
      ];
    };
  };
}

  # Tailscale keys
  # Create a secrets location for your tailscale auth keys.  Create a reusable key at
  # https://login.tailscale.com/admin/settings/authkeys, save it in a file, and put that file in your secrets location
  # If you're running an "Erase Your Darlings" setup, don't forget to persist your tailscale secrets location
  #environment.etc."tailscale".source = "/persist/etc/tailscale/";
 
 
  # source: https://docs.syncthing.net/users/firewall.html