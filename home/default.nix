# ─────────────────────────────────────────────────────────────
#  Your user setup (Home Manager), shared by every laptop.
#
#  flake.nix loads this for the laptop's user. Each file below covers
#  one topic; README.md says which to edit.
# ─────────────────────────────────────────────────────────────
{ username, homeStateVersion, ... }:

{
  imports = [
    ./hyprland.nix   # window manager: keys, monitors, idle/lock/sleep, wallpaper
    ./waybar.nix     # top bar, power menu, Wi-Fi menu, tray apps
    ./theme.nix      # dark theme, cursor, fonts
    ./shell.nix      # bash + aliases, git, ssh
    ./browsers.nix   # Firefox, Chromium (+ extensions)
    ./vscode.nix     # VS Code, its extensions and settings
    ./packages.nix   # your apps
  ];

  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = homeStateVersion;
  };

  programs = {
    home-manager = {
      enable = true;
    };
  };
}
