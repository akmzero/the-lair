{
  description = "Flake-based NixOS + Home Manager + Nixpak setup";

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
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs = {
        nixpkgs = {
          follows = "nixpkgs";
        };
      };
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

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, nixpak, nixos-hardware, sops-nix, hyprcap, ... }:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      pkgsUnstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };

      lib = pkgs.lib;

      nixpaks = import ./nixpaks { 
        inherit pkgs nixpak; 
      };

      # Each hosts/<name>/default.nix imports its own hardware module.
      mkLaptop = { host, username, homeStateVersion }: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          pkgs-unstable = pkgsUnstable;
          inherit username nixos-hardware;
        };
        modules = [
          ./nixos/configuration.nix
          ./hosts/${host}
          ./nixos/remote-builder.nix
          ./nixos/luks.nix
          ./nixos/ssh-tmux.nix
          sops-nix.nixosModules.sops
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useUserPackages = true;
              useGlobalPkgs = true;
              backupFileExtension = "hm-backup";
              sharedModules = [
                sops-nix.homeManagerModules.sops
              ];
              extraSpecialArgs = {
                pkgs-unstable = pkgsUnstable;
                inherit nixpaks username host homeStateVersion;
                hyprcap = hyprcap.packages.${system}.default;
              };
              users = {
                ${username} = import ./home/home.nix;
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

        builder = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/builder
            ./nixos/ssh-tmux.nix
          ];
        };
      };
    };
  }
