# ─────────────────────────────────────────────────────────────
#  ssh-tmux.nix: SSH logins start in tmux.
#
#  Every interactive SSH login joins the tmux session "main", creating
#  it if needed. If the connection drops, everything keeps running:
#  SSH back in and you're right where you left off.
#
#  Used by the laptops and the-builder.
#
#  - Ctrl-b d      detach: back to a plain shell (exit to log out)
#  - Skipped for:  scp/rsync/ssh <command>, nested tmux, VS Code's
#                  terminal, and when NO_TMUX is set:
#                  ssh -t <host> 'NO_TMUX=1 bash -l'
# ─────────────────────────────────────────────────────────────
{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.tmux
  ];

  programs.bash.interactiveShellInit = ''
    if [ -n "$SSH_CONNECTION" ] && [ -z "$TMUX" ] && [ -z "$NO_TMUX" ] \
       && [ -t 0 ] && [ -t 1 ] && [ "$TERM_PROGRAM" != "vscode" ]; then
      tmux new-session -A -s main
    fi
  '';
}
