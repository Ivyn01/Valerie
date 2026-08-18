{
  description = "Ivyn's NixOS configuration";

  inputs = {

    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser.url = "github:0xc000022070/zen-browser-flake";

  };

  outputs = { self, nixpkgs, home-manager, zen-browser}@inputs:
  {
    nixosConfigurations = {
      nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

	specialArgs = {
	  inherit inputs;
	};

        modules = [
	  ./hardware-configuration.nix
	  home-manager.nixosModules.home-manager
	  ./configuration.nix

	  {
            home-manager.useGlobalPkgs = true;
	    home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = {
              inherit inputs;
            };

	    home-manager.users.ivyn = import ./home.nix;
	  }
        ];
      };
    };
  };
}
