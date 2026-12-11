{
  # Client for the Sunshine desktop stream hosted by `mnemosyne`.
  programs.moonlight-qt.enable = true;

  # This is also consumed by editors that use the OpenSSH config, including
  # VS Code/Cursor Remote SSH. Tailscale MagicDNS resolves `mnemosyne`.
  home-manager.users.ritu.programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        ForwardAgent = false;
        ServerAliveInterval = 30;
        ServerAliveCountMax = 6;
        HashKnownHosts = true;
      };

      mnemosyne = {
        HostName = "mnemosyne";
        User = "ritu";
        Port = 22;
        Compression = true;
        ControlMaster = "auto";
        ControlPath = "~/.ssh/cm-%C";
        ControlPersist = "10m";
      };
    };
  };
}
