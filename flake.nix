{
  description = "Minimal flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    vpn-confinement.url = "github:Maroka-chan/VPN-Confinement";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

<<<<<<< HEAD
  outputs = { self, nixpkgs, vpn-confinement, home-manager, sops-nix, ... }:
=======
  outputs = { self, nixpkgs, vpn-confinement, home-manager, sops-nix, ... }@inputs: 
>>>>>>> c03500d (Add sops secret manager)
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nixd
          nixfmt
          sops
          age
          ssh-to-age
        ];
      };
      nixosConfigurations = {
        nixos-Desktop = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [ 
            sops-nix.nixosModules.sops
            vpn-confinement.nixosModules.default
            ./hosts/desktop/configuration.nix 
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.mero = import ./home/home.nix;
                backupFileExtension = "backup";
              };
            }
          ];
        };
      };
    };
}     
