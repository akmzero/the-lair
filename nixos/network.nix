# ─────────────────────────────────────────────────────────────
#  network.nix: Wi-Fi (NetworkManager), Tailscale, firewall.
#
#  Home Wi-Fi names (for the Tailscale routes switch below) are an
#  encrypted secret: secrets/network.yaml, declared in secrets.nix.
# ─────────────────────────────────────────────────────────────
{ pkgs, pkgs-unstable, ... }:

{
  networking = {
    enableIPv6 = true;
    interfaces = {
      tailscale0 = {
      };
    };
    useNetworkd = false;
    networkmanager = {
      enable = true;
      dispatcherScripts = [
        {
          type = "basic";
          source = pkgs.writeShellScript "tailscale-routes-by-ssid" ''
            # Home Wi-Fi → LAN direct (routes off). Anywhere else → reach home through Tailscale.
            # Home network names come from the encrypted secret (one per line).
            homeSSIDs=/run/secrets/home_ssids
            [ "$2" = "up" ] || exit 0
            [ -r "$homeSSIDs" ] || exit 0      # no list yet: leave Tailscale as it is
            ssid=$(${pkgs.networkmanager}/bin/nmcli -t -f active,ssid dev wifi | ${pkgs.gnugrep}/bin/grep '^yes:' | cut -d: -f2-)
            if [ -n "$ssid" ] && ${pkgs.gnugrep}/bin/grep -qxF -f "$homeSSIDs" <<<"$ssid"; then
              ${pkgs-unstable.tailscale}/bin/tailscale set --accept-routes=false
            else
              ${pkgs-unstable.tailscale}/bin/tailscale set --accept-routes=true
            fi
          '';
        }
      ];
    };
    firewall = {
      enable = true;
      allowedTCPPorts = [
        8384 # Syncthing port for remote access to GUI
        22000 # Syncthing port for sync traffic
        1234 # RTL-SDR
      ];
      allowedTCPPortRanges = [
        { from = 1714; to = 1764; } # For KDE Connect: https://wiki.nixos.org/wiki/KDE_Connect
      ];
      allowedUDPPortRanges = [
        { from = 1714; to = 1764; } # For KDE Connect: https://wiki.nixos.org/wiki/KDE_Connect
      ];
      allowedUDPPorts = [
        22000 # Syncthing port for sync traffic
        21027 # Syncthing port for discovery
        41641 # Tailscale
      ];
      extraCommands = ''
        # SMB: let replies to NetBIOS name lookups back in (network browsing)
        iptables -t raw -A OUTPUT -p udp -m udp --dport 137 -j CT --helper netbios-ns
        # Accept incoming multicast packets (device discovery)
        iptables -I INPUT -m pkttype --pkt-type multicast -j ACCEPT
      '';
      trustedInterfaces = [
        "tailscale0"
      ];
    };
  };

  services = {
    tailscale = {
      enable = true;
      package = pkgs-unstable.tailscale;
      useRoutingFeatures = "client";
      port = 41641;
      extraSetFlags = [ "--ssh" ];
    };
  };
}
