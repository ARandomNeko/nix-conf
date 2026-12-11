{ pkgs, ... }:
let
  # Sunshine loads NVENC through dlopen. LD_LIBRARY_PATH is intentionally
  # ignored for capability-wrapped executables, so add the live NVIDIA driver
  # directory to the binary's RUNPATH instead.
  sunshineNvidia =
    pkgs.runCommand "${pkgs.sunshine.name}-nvidia"
      {
        nativeBuildInputs = [ pkgs.addDriverRunpath ];
        meta.mainProgram = "sunshine";
      }
      ''
        cp -a ${pkgs.sunshine} $out
        chmod u+w $out/bin/sunshine
        addDriverRunpath $out/bin/sunshine
      '';
in
{
  services.tailscale.extraSetFlags = [
    # The desktop provides tailnet DNS and uses Pi-hole directly.
    "--accept-dns=false"
    # Explicitly clear any stored Tailscale SSH setting.
    "--ssh=false"
  ];

  # Accept key-based SSH inside the tailnet, without a separate Tailscale SSH
  # browser authentication check.
  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      AllowUsers = [ "ritu" ];
      KbdInteractiveAuthentication = false;
      PermitEmptyPasswords = false;
      PubkeyAuthentication = true;
      X11Forwarding = false;
      AllowAgentForwarding = false;
      AllowTcpForwarding = true;
      GatewayPorts = "no";
      UseDns = false;
      MaxAuthTries = 3;
      ClientAliveInterval = 60;
      ClientAliveCountMax = 3;
    };
  };

  # Authorize the laptop before handing port 22 back to OpenSSH. NixOS also
  # reads ~/.ssh/authorized_keys, preserving the existing Termius key.
  users.users.ritu.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAbhWbs6MFP+XaQRZlKQO34A8xco09DO04E00rci8+zR ritu@eschaton"
  ];

  networking.firewall.interfaces.tailscale0 = {
    # SSH plus Sunshine's HTTPS, HTTP, and RTSP endpoints. The Sunshine
    # administration UI (47990) stays closed and is reached through SSH.
    allowedTCPPorts = [
      22
      47984
      47989
      48010
    ];
    allowedUDPPorts = [
      47998
      47999
      48000
      48002
      48010
    ];
    allowedUDPPortRanges = [
      {
        from = 60000;
        to = 61000;
      }
    ];
  };

  # Remote shells and user services should survive disconnects and reboots.
  users.users.ritu.linger = true;
  environment.systemPackages = [ pkgs.tmux ];
  home-manager.users.ritu.programs.tmux.package = null;

  # Stream the existing Niri session to Moonlight. Sunshine is a user service
  # tied to graphical-session.target, so greetd must start that session after
  # an unattended reboot rather than waiting for a local login.
  services.sunshine = {
    enable = true;
    package = sunshineNvidia;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = false;
  };

  services.greetd.settings.initial_session = {
    command = "${pkgs.niri}/bin/niri-session";
    user = "ritu";
  };

  # A remote server must not disappear because a desktop power action put it
  # to sleep. Shutdown and reboot remain available.
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };
}
