{ inputs }:
let
  mkHost =
    hostProfile: host:
    inputs.nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs hostProfile; };
      modules = [
        ../system
        ../home
        host
      ];
    };
in
builtins.mapAttrs mkHost {
  ritu = ./ritu;
  laptop = ./laptop;
}
