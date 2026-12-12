# ─────────────────────────────────────────────────────────────
#  shell.nix: bash (aliases and helpers), git, ssh.
#
#  Personal details stay out of the repo, in two files on each laptop:
#  ~/.config/git/identity (git name/email) and ~/.ssh/config.local
#  (per-host SSH settings). See README.md.
# ─────────────────────────────────────────────────────────────
{ ... }:

{
  programs = {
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
  };
}
