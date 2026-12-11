{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    # The GA402X profile also matches this G14's PRIME bus IDs
    # (AMD 65:00.0 in hex = bus 101, NVIDIA 01:00.0 = bus 1).
    inputs.nixos-hardware.nixosModules.asus-zephyrus-ga402x-nvidia
    ./eduroam.nix
    ./hardware.nix
    ./keepassxc.nix
    ./librepods.nix
    ./power.nix
    ./remote-dev.nix
    ./wheel.nix
  ];

  networking.hostName = "eschaton";
  # The desktop uses its local Pi-hole for these queries.
  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
    "2606:4700:4700::1111"
    "2606:4700:4700::1001"
  ];

  hardware.bluetooth.powerOnBoot = false;

  # Keep the discrete GPU idle between PRIME offload sessions.
  hardware.nvidia.powerManagement = {
    enable = true;
    finegrained = true;
  };

  # A live switch cannot replace the loaded NVIDIA kernel module.
  system.preSwitchChecks.nvidiaDriver = ''
    case "$2" in
      switch|test) ;;
      *) exit 0 ;;
    esac

    if [[ -r /sys/module/nvidia/version ]]; then
      read -r loaded_version < /sys/module/nvidia/version
      target_version=${lib.escapeShellArg config.hardware.nvidia.package.version}
      if [[ "$loaded_version" != "$target_version" ]]; then
        echo "NVIDIA driver mismatch: loaded $loaded_version, target $target_version." >&2
        echo "Run nixos-rebuild boot for this configuration, then reboot." >&2
        exit 1
      fi
    fi
  '';

  # asus-shutdown ignores SIGTERM until hardware is safe. Pick up changes
  # to both units on reboot instead of restarting them during a switch.
  systemd.services = lib.genAttrs [ "asusd" "asus-shutdown" ] (_: {
    overrideStrategy = "asDropin";
    restartIfChanged = false;
  });
}
