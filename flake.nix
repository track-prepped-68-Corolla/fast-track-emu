{
  description = "Self-contained Home Manager module flake for EmuDeck-compatible emulation";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak";
  };

  outputs =
    {
      self,
      nix-flatpak,
      ...
    }:
    {
      homeManagerModules.default = {
        imports = [
          nix-flatpak.homeManagerModules.nix-flatpak
          ./emulation.nix
        ];
      };
    };
}
