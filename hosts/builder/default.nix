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

  # Shared Nix settings (flakes, binary caches, root/@wheel trusted) are
  # in nixos/common.nix; these are the builder's extras.
  nix = {
    settings = {
      trusted-users = [
        "nixremote"   # the laptops' build account
      ];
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
