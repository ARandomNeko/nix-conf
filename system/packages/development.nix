{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Editors
    helix

    # Compilers, debugging and virtualization
    gcc
    gnumake
    gcc-arm-embedded
    libclang
    lldb
    qemu
    google-cloud-sdk

    # Nix
    nil
    nixfmt

    # Rust
    rust-analyzer
    rustc
    cargo
    clippy

    # Haskell
    haskell-language-server
    ghc
    cabal-install

    # Web
    nodejs
    typescript
    typescript-language-server
    tailwindcss-language-server
    svelte-language-server
    angular-language-server
    vscode-langservers-extracted
    prettier
    bun
    chromium
    playwright-test

    # Python
    pyright
    python314
    uv
  ];
}
