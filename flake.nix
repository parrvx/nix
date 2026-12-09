{
  description = "NixOS and Home Manager configuration";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      myPkgs = import ./modules/packages { inherit pkgs; };
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;

      packages.${system} = myPkgs;

      devShells.${system} = {
        default = import ./modules/shell {
          inherit pkgs myPkgs;
        };
        python = import ./modules/shell/python.nix {
          inherit pkgs myPkgs;
        };
        rust = import ./modules/shell/rust.nix {
          inherit pkgs myPkgs;
        };
        pentest = import ./modules/shell/pentest.nix {
          inherit pkgs myPkgs;
        };
      };

      nixosConfigurations.s145 = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs myPkgs; };
        modules = [
          ./modules/hosts/s145
        ];
      };

      homeConfigurations."parrvx@s145" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs myPkgs; };
        modules = [
          ./modules/home/users/parrvx
        ];
      };
    };
}
