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
    git
    wget
    curl
    unzip
    zip
    ripgrep
    fd
    eza
    bat
    fzf
    jq
    sshfs

    # System tools
    htop
    btopNoGpu
    btopGpu
    procps
    matugen
    fastfetch
    pciutils
    usbutils
    lshw
    stress
    openssl
    kanshi
    calcure

    # System packages
    obsidian
    keepassxc
    prismlauncher
    glfw3-minecraft
    komikku
    kicad
    qbittorrent
    # Development
    gcc
    gnumake
    gcc-arm-embedded
    qemu
    libclang
    google-cloud-sdk
    lldb
    chromium
    playwright-test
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

    # Fonts
    nerd-fonts.jetbrains-mono
    inter
    roboto
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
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
