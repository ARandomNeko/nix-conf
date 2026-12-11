{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    acpi
    powertop
  ];

  # Leave Wi-Fi power saving to TLP when NetworkManager reconnects.
  networking.networkmanager.connectionConfig."wifi.powersave" = 1;

  services.tlp = {
    enable = true;
    settings = {
      # Keep the driver's governor. Active amd-pstate uses EPP and doesn't
      # offer schedutil. Forcing powersave would cap acpi-cpufreq at minimum.
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;

      NMI_WATCHDOG = 0;
      RUNTIME_PM_ON_AC = "on";
      RUNTIME_PM_ON_BAT = "auto";
      SOUND_POWER_SAVE_ON_AC = 0;
      SOUND_POWER_SAVE_ON_BAT = 1;
      USB_AUTOSUSPEND = 1;
      WIFI_PWR_ON_AC = "off";
      WIFI_PWR_ON_BAT = "on";
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 100;
  };

  # Lid switch behavior:
  # - On battery: suspend (Noctalia locks via logind integration before sleep)
  # - On AC power: lock only (logind lock signal handled by Noctalia)
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "lock";
  };
}
