{ pkgs, inputs, ... }: {
  imports = [
    ./gnome-services.nix
    inputs.nix-flatpak.nixosModules.nix-flatpak
  ];

  # Required for noctalia features
  hardware.bluetooth.enable = true;

  # Power management (required for noctalia)
  services.upower.enable = true;

  # Keep the system timezone in sync with the current GeoClue location.
  services.automatic-timezoned.enable = true;

  # Location services (required for automatic timezone updates and Noctalia)
  services.geoclue2.enable = true;

  # Polkit authentication agent
  systemd.user.services.polkit-kde-agent = {
    description = "Polkit KDE Agent";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # Firmware updates
  services.fwupd.enable = true;

  # Flatpak
  services.flatpak = {
    enable = true;
    packages = [
      "app.zen_browser.zen"
    ];
    remotes = [
      {
        name = "flathub";
        location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
      }
    ];
  };
}
