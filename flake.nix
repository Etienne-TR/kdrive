{
  description = "kDrive (Infomaniak) pour NixOS, depuis l'AppImage officielle";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system}.default = pkgs.callPackage ./package.nix { };
      overlays.default = final: _: { kdrive = final.callPackage ./package.nix { }; };

      # Outils de scripts/update.sh.
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [ curl jq ];
      };
    };
}
