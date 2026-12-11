{ pkgs, ... }:
{
  imports = [
    ./git.nix
    ./helix.nix
    ./yazi.nix
    ./btop.nix
    ./mpv.nix
    ./zathura.nix
    ./imv.nix
    ./zed.nix
    ./tmux.nix
  ];

  home.packages = with pkgs; [
    trashy
    p7zip
  ];
}
