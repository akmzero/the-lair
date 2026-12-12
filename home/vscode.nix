# ─────────────────────────────────────────────────────────────
#  vscode.nix: VS Code, its extensions, and the settings this repo
#  manages.
#
#  The settings below are merged into ~/.config/Code/User/settings.json
#  at each rebuild; anything else you change in VS Code is kept.
# ─────────────────────────────────────────────────────────────
{ lib, pkgs, pkgs-unstable, username, host, ... }:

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
    activation = {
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

  programs = {
    vscode = {
      enable = true;
      package = pkgs-unstable.vscode;
      mutableExtensionsDir = false;
      profiles.default = {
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
          ms-vscode.cpptools-extension-pack
          ms-azuretools.vscode-containers
        ];
      };
    };
  };
}
