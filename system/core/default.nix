{ pkgs, ... }:
{
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  users.users.ritu = {
    isNormalUser = true;
    description = "ritu";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "docker"
    ];
    shell = pkgs.nushell;
  };

  system.stateVersion = "24.11";
}
