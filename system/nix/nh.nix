{ config, ... }:
{
  programs.nh = {
    enable = true;
    flake = "${config.users.users.ritu.home}/nix-conf";
    # Weekly cleanup
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d";
    };
  };
}
