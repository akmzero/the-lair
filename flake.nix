{
  description = "NixOS + Home Manager for my laptops and build server";

  inputs = {
    nixpkgs = {
      url = "github:NixOS/nixpkgs/nixos-26.05";
    };
    nixpkgs-unstable = {
      url = "github:NixOS/nixpkgs/nixos-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
    };
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };
    };
    hyprcap = {
      url = "github:alonso-herreros/hyprcap";
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, nixos-hardware, sops-nix, hyprcap, ... }:
    let
      system = "x86_64-linux";

      pkgsUnstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      # A laptop = the shared system config (nixos/) + its own hosts/<host>/
      # folder + the shared user config (home/) for its user.
      mkLaptop = { host, username, homeStateVersion }: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          pkgs-unstable = pkgsUnstable;
          inherit username nixos-hardware;
        };
        modules = [
          ./nixos
          ./hosts/${host}
          sops-nix.nixosModules.sops
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useUserPackages = true;
              useGlobalPkgs = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = {
                pkgs-unstable = pkgsUnstable;
                inherit username host homeStateVersion;
                hyprcap = hyprcap.packages.${system}.default;
              };
              users = {
                ${username} = import ./home;
              };
            };
          }
        ];
      };

    in {
      nixosConfigurations = {
        nomad = mkLaptop {
          host = "nomad";
          username = "nomad";
          homeStateVersion = "25.11";
        };
        lurker = mkLaptop {
          host = "lurker";
          username = "lurker";
          homeStateVersion = "26.05";
        };
        weevil = mkLaptop {
          host = "weevil";
          username = "weevil";
          homeStateVersion = "26.05";
        };

        # The build server (Proxmox VM): its own config plus the few shared files.
        builder = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./nixos/common.nix
            ./hosts/builder
            ./nixos/ssh-tmux.nix
          ];
        };
      };
    };
  }
