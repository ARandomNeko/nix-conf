{
  self,
  inputs,
  ...
}:
let
  inherit (inputs.nixpkgs.lib) nixosSystem;
  mod = "${self}/system";
  home = "${self}/home";

  # Get the basic config from system
  inherit (import "${self}/system") desktop laptop;

  specialArgs = { inherit inputs self; };
in
{
  # Desktop with NVIDIA
  ritu = nixosSystem {
    inherit specialArgs;
    modules = desktop ++ [
      ./ritu
      "${mod}/services/gnome-services.nix"
      "${home}"

      inputs.hermes-agent.nixosModules.default

      ({ pkgs, config, ... }: {
        networking.hostName = "mnemosyne";

        # NVIDIA
        hardware.graphics.enable = true;
        services.xserver.videoDrivers = [ "nvidia" ];
        hardware.nvidia = {
          modesetting.enable = true;
          powerManagement.enable = false;
          powerManagement.finegrained = false;
          open = false;
          nvidiaSettings = true;
          # Use NVIDIA drivers matching the kernel version
          package = config.boot.kernelPackages.nvidiaPackages.stable;
        };

        # Services
        services.cloudflare-warp.enable = true;
      })
    ];
  };

  # Laptop with NVIDIA + AMD hybrid (ASUS ROG Zephyrus G14)
  laptop = nixosSystem {
    inherit specialArgs;
    modules = laptop ++ [
      ./laptop
      "${mod}/services/gnome-services.nix"
      "${home}"

      inputs.nixos-hardware.nixosModules.asus-zephyrus-ga402x-nvidia

      (
        {
          pkgs,
          lib,
          config,
          ...
        }:
        {
          networking.hostName = "eschaton";

          # NVIDIA Prime for the laptop RTX 4070 Max-Q.
          # Keep runtime PM enabled so PRIME offload can idle the dGPU.
          hardware.graphics.enable = true;
          services.xserver.videoDrivers = [ "nvidia" ];
          hardware.nvidia = {
            modesetting.enable = true;
            powerManagement.enable = true;
            powerManagement.finegrained = true;
            open = false;
            nvidiaSettings = true;
            # Use NVIDIA drivers matching the kernel version
            package = config.boot.kernelPackages.nvidiaPackages.stable;
            prime = {
              offload = {
                enable = lib.mkForce true;
                enableOffloadCmd = lib.mkForce true;
              };
              amdgpuBusId = lib.mkForce "PCI:65:0:0";
              nvidiaBusId = lib.mkForce "PCI:0:2:0";
            };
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

          # ASUS services
          services.asusd.enable = true;
          services.supergfxd.enable = true;
          systemd.services = {
            # asus-shutdown is PartOf=asusd and intentionally ignores SIGTERM
            # until it reaches a hardware-safe point. Avoid restarting these
            # package-provided ASUS units during a config switch; reboot picks
            # up updated binaries cleanly.
            asusd = {
              overrideStrategy = "asDropin";
              restartIfChanged = false;
            };
            "asus-shutdown" = {
              overrideStrategy = "asDropin";
              restartIfChanged = false;
            };
          };

          # Laptop service budget
          hardware.bluetooth.powerOnBoot = lib.mkForce false;
          services.printing.enable = lib.mkForce false;
          services.cloudflare-warp.enable = true;
        }
      )
    ];
  };
}
