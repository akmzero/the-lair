{ lib, pkgs, ... }:

let
  pubKeysIn = dir:
    map (name: dir + "/${name}")
      (builtins.filter (lib.hasSuffix ".pub")
        (builtins.attrNames (builtins.readDir dir)));

  # Your own SSH keys: log in as nomad, deploy with nixos-rebuild.
  adminKeys = pubKeysIn ../../keys/admin;
  # Each laptop's root nix-daemon build key (keys/nixremote/<laptop>.pub).
  buildKeys = pubKeysIn ../../keys/nixremote;
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  assertions = [
    {
      assertion = adminKeys != [ ];
      message = "keys/admin/ has no .pub file. Copy ~/.ssh/id_ed25519.pub there first.";
    }
  ];

  boot = {
    tmp = {
      cleanOnBoot = true;
    };
    loader = {
      grub = {
        enable = true;
        device = "/dev/sda";
        configurationLimit = 10;
      };
    };
    kernelModules = [
      "kvm-intel"
    ];
    kernelParams = [
      "console=tty1"
      "console=ttyS0,115200"
    ];
  };

  networking = {
    hostName = "the-builder";
    firewall = {
      enable = true;
      trustedInterfaces = [
        "tailscale0"
      ];
    };
  };

  time = {
    timeZone = "America/New_York";
  };

  i18n = {
    defaultLocale = "en_US.UTF-8";
  };

  services = {
    qemuGuest = {
      enable = true;
    };
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };
    tailscale = {
      enable = true;
      openFirewall = true;
    };
  };

  zramSwap = {
    enable = true;
  };

  users = {
    users = {
      nomad = {
        isNormalUser = true;
        extraGroups = [
          "wheel"
        ];
        openssh = {
          authorizedKeys = {
            keyFiles = adminKeys;
          };
        };
      };
      nixremote = {
        isNormalUser = true;
        openssh = {
          authorizedKeys = {
            keyFiles = buildKeys;
          };
        };
      };
    };
  };

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      download-buffer-size = 1000000000; # 1Gb
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
        "https://hyprland.cachix.org"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      ];
      trusted-users = [
        "root"
        "@wheel"
        "nixremote"
      ];
      max-jobs = "auto";
      cores = 0;
      auto-optimise-store = true;
      min-free = 10737418240;
      max-free = 53687091200;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  environment = {
    systemPackages = with pkgs; [
      git
      htop
      tmux
      ncdu
      duf
    ];
  };

  system.stateVersion = "26.05";
}
