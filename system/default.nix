{
  imports = [
    ./core
    ./core/boot.nix
    ./core/security.nix
    ./nix
    ./hardware/graphics.nix
    ./network
    ./desktop/niri.nix
    ./desktop/audio.nix
    ./programs/xdg.nix
    ./programs/qt.nix
    ./services
    ./packages.nix
  ];
}
