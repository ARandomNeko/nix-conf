{ lib, pkgs, ... }:
let
  btopNoGpu = pkgs.btop.overrideAttrs (previousAttrs: {
    cmakeFlags = previousAttrs.cmakeFlags ++ [ (lib.cmakeBool "BTOP_GPU" false) ];
  });
  btopGpu = pkgs.writeShellScriptBin "btop-gpu" ''
    exec ${lib.getExe pkgs.btop-cuda} "$@"
  '';
  codexbar = pkgs.callPackage ./packages/codexbar.nix { };
in
{
  imports = [
    ./packages/development.nix
  ];

  # System-wide packages
  environment.systemPackages = with pkgs; [
    # Core utilities
    wget
    unzip
    zip
    ripgrep
    fd
    eza
    bat
    jq
    sshfs

    # System tools
    htop
    btopNoGpu
    btopGpu
    matugen
    fastfetch
    pciutils
    usbutils
    lshw
    stress
    openssl
    kanshi
    calcure

    # Applications
    obsidian
    obs-studio
    keepassxc
    prismlauncher
    glfw3-minecraft
    komikku
    kicad
    qbittorrent
    bambu-studio

    # AI tools
    codexbar
    code-cursor-fhs
    opencode
    codex
    cursor-cli
    antigravity-ide
    antigravity-cli
    antigravity-acp
    t3code
    chatgpt
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    inter
    roboto
    noto-fonts
  ];

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      monospace = [ "JetBrainsMono Nerd Font" ];
      sansSerif = [ "Inter" ];
      serif = [ "Roboto" ];
    };
  };
}
