{ inputs, pkgs, ... }:
{
  imports = [
    inputs.hermes-agent.nixosModules.default
    ./auto-update.nix
    ./hardware.nix
    ./hermes.nix
    ./pihole.nix
    ./remote-dev.nix
  ];

  networking.hostName = "mnemosyne";
  networking.networkmanager.wifi.powersave = true;
  services.power-profiles-daemon.enable = true;
  services.printing.enable = true;
  environment.systemPackages = [ pkgs.nvtop ];

  fileSystems."/data" = {
    device = "/dev/disk/by-label/data";
    fsType = "ext4";
    options = [ "nofail" ];
  };
}
