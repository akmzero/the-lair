# ─────────────────────────────────────────────────────────────
#  storage.nix: NAS shares (NFS and SMB), Syncthing, removable drives.
#
#  The laptop's own disks are in hosts/<name>/hardware-configuration.nix.
# ─────────────────────────────────────────────────────────────
{ config, username, ... }:

{
  # NAS shares: mounted on first access, unmounted after 10 idle minutes,
  # skipped (not an error) when the NAS can't be reached.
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
    "/mnt/shares" = {
      device = "nas:/mnt/blerg/shares";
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
    # The whole NAS pool over SMB. The login is an encrypted secret:
    # secrets/smb.yaml, declared in secrets.nix.
    "/mnt/blerg" = {
      device = "//nas/blerg";
      fsType = "cifs";
      options = [
        "credentials=${config.sops.templates."smb-credentials".path}"
        "uid=${username}"    # files belong to you, not root
        "gid=users"
        "nofail"
        "x-systemd.automount"
        "noauto"
        "x-systemd.idle-timeout=600"
      ];
    };
  };

  services = {
    rpcbind = { # Needed for NFS.
      enable = true;
    };
    # USB drives and phones in the file manager.
    gvfs = {
      enable = true;
    };
    udisks2 = {
      enable = true;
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
}
