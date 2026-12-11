{
  description = "NixOS configuration with niri and noctalia-shell";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia-legacy-templates = {
      url = "github:noctalia-dev/noctalia-shell/a7c724181fca5d1aff2d47b18fa733504cfdbda2";
      flake = false;
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak";

    hermes-agent.url = "github:NousResearch/hermes-agent";
  };

  outputs = inputs: {
    nixosConfigurations = import ./hosts { inherit inputs; };
  };
}
