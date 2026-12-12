# ─────────────────────────────────────────────────────────────
#  users.nix: your account and the groups it's in.
#
#  The account name is the laptop's name (username in flake.nix).
# ─────────────────────────────────────────────────────────────
{ username, ... }:

{
  users = {
    users = {
      ${username} = {
        isNormalUser = true;
      };
    };
    groups = {
      wheel.members = [ username ];          # sudo
      networkmanager.members = [ username ]; # change Wi-Fi without a password
      dialout.members = [ username ];        # serial ports (Arduino, ESP)
      plugdev.members = [ username ];        # USB gadgets (SDR, Flipper Zero)
      input.members = [ username ];          # input devices
      wireshark.members = [ username ];      # packet capture
      video.members = [ username ];          # GPU and screen
      render.members = [ username ];         # GPU compute
      users.members = [ username ];
    };
  };
}
