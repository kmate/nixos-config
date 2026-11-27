{
  description = "NixOS Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence.url = "github:nix-community/impermanence";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    anyrun = {
      url = "github:Kirottu/anyrun";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    anyrun-nixos-options = {
      url = "github:n3oney/anyrun-nixos-options";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pin OpenCode to v1.2.14 (compatible with bun 1.3.9 available in nixpkgs)
    # v1.2.15+ requires bun 1.3.10+, which isn't yet in nixpkgs stable or unstable
    # To update: check `nix eval nixpkgs#bun.version`, then:
    # - If bun >= 1.3.10: update to "github:anomalyco/opencode" or latest tag
    # - If bun = 1.3.9: can use v1.2.13 or v1.2.14
    opencode.url = "github:anomalyco/opencode/v1.2.14";

    artcraft.url = "github:ipeglin/artcraft-nix";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    pre-commit-hooks,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    nixosConfigurations = {
      x = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
          inherit system;
        };

        modules = [
          ./nix.nix
          ./hardware.nix
          #./boot.nix - enable if needed to disable secure boot, e.g. on reinstall
          ./secureboot.nix
          ./impermanence.nix
          ./secrets.nix
          ./network.nix
          ./utils.nix
          ./locale.nix
          ./users.nix
          ./fingerprint.nix
          ./flatpak.nix
          ./fonts.nix
          ./desktop.nix
          ./platformio.nix
          ./virtualization.nix
          ./dlna.nix
          ./steam.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.km = import ./home.nix;
              extraSpecialArgs = {
                inherit inputs;
                inherit system;
              };
            };
          }
        ];
      };
    };

    formatter.${system} = pkgs.alejandra;

    checks.${system} = {
      pre-commit-check = pre-commit-hooks.lib.${system}.run {
        src = ./.;
        hooks = {
          alejandra.enable = true; # formatter
          deadnix.enable = true; # detect unused variable bindings in `*.nix`
          statix.enable = true; # lints and suggestions for Nix code
        };
      };
    };

    devShells.${system}.default = pkgs.mkShell {
      name = "nixos-flake-shell";
      shellHook = ''
        zsh
        ${self.checks.${system}.pre-commit-check.shellHook}
      '';
    };
  };
}
