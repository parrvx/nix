{
  description = "NixOS and Home Manager configuration";

  inputs = {
    # Usa o branch oficial do GitHub para melhor suporte ao flake.lock e cache binário
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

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

      # Instância única do pkgs reaproveitada por todos os outputs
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
        default = import ./modules/shell { inherit pkgs; };
        python = import ./modules/shell/python.nix { inherit pkgs; };
        rust = import ./modules/shell/rust.nix { inherit pkgs; };
        pentest = import ./modules/shell/pentest.nix { inherit pkgs; };
      };

      nixosConfigurations.s145 = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs myPkgs; };
        modules = [
          # Reutiliza exatamente o mesmo 'pkgs' já avaliado acima (evita avaliação dupla)
          { nixpkgs.pkgs = pkgs; }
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
