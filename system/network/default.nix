{ config, pkgs, ... }:
{
  networking = {
    nftables.enable = true;
    networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      plugins = [ pkgs.networkmanager-openvpn ];
    };
  };

  services.resolved.enable = true;

  # Only the desktop enables the server.
  services.openssh.settings = {
    PasswordAuthentication = false;
    PermitRootLogin = "no";
  };

  # Both hosts use Tailscale for remote access and Taildrop. Leave WARP
  # disabled because its routes overlap the tailnet.
  services.tailscale = {
    enable = true;
    openFirewall = true;
    extraSetFlags = [
      "--hostname=${config.networking.hostName}"
      "--operator=ritu"
    ];
  };

  environment.systemPackages = [ pkgs.mosh ];

  # Don't block boot on NetworkManager declaring the network online.
  systemd.services.NetworkManager-wait-online.enable = false;
}
