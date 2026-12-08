{
  description = "Balling's Nix configuration for MacOS, Linux(WIP) & NixOS(WIP)";

  outputs =
    {
      self,
      darwin,
      nix-homebrew,
      brew-src,
      homebrew-bundle,
      homebrew-core,
      homebrew-cask,
      home-manager,
      nixpkgs,
      nixpkgs-stable,
    }@inputs:
    let
      user = "balling";
      hostname = "balling";
      email = "mathias@ballingo.dk";
      linuxSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      darwinSystems = [
        "aarch64-darwin"
      ];

      # Function to create an app script
      mkApp = scriptName: system: {
        type = "app";
        program = "${
          (nixpkgs.legacyPackages.${system}.writeScriptBin scriptName ''
            #!/usr/bin/env bash
            PATH=${nixpkgs.legacyPackages.${system}.git}/bin:$PATH
            echo "Running ${scriptName} for ${system}"
            exec ${self}/nix/apps/${system}/${scriptName}
            # exec ${self}/nix/apps/${scriptName}
          '')
        }/bin/${scriptName}";
      };

      mkLinuxApps = system: {
        "build-switch" = mkApp "build-switch" system;
      };

      mkDarwinApps = system: {
        "build" = mkApp "build" system;
        "build-switch" = mkApp "build-switch" system;
        "rollback" = mkApp "rollback" system;
      };
    in
    {
      # devShells = forAllSystems devShell;
      apps =
        nixpkgs.lib.genAttrs linuxSystems mkLinuxApps // nixpkgs.lib.genAttrs darwinSystems mkDarwinApps;

      darwinConfigurations = nixpkgs.lib.genAttrs darwinSystems (
        system:
        let
          inherit user;
        in
        darwin.lib.darwinSystem {
          inherit system;

          specialArgs =
            let
              pkgs-stable = import nixpkgs-stable {
                config.allowUnfree = true;
                localSystem = {
                  inherit system;
                };
              };

            in
            {
              inherit pkgs-stable inputs;
            }; # Add nix-stable to the list of inputs

          modules = [
            home-manager.darwinModules.home-manager
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                inherit user;
                enable = true;
                taps = {
                  "homebrew/homebrew-core" = homebrew-core;
                  "homebrew/homebrew-cask" = homebrew-cask;
                  "homebrew/homebrew-bundle" = homebrew-bundle;
                };
                mutableTaps = false;
              };
            }
            ./nix/hosts/darwin
          ];
        }
      );
      #  Standalone home-manager configuration entrypoint
      #  Available through 'home-manager --flake .# your-username@your-hostname'
      # homeConfigurations = {
      #   "ubuntu" = home-manager.lib.homeManagerConfiguration {
      #     inherit pkgs; # > Our main home-manager configuration file <
      #     modules = [ ./nix/modules/ubuntu ];
      #     extraSpecialArgs =
      #       let
      #         inherit hostname;
      #         username = user;
      #       in
      #       {
      #         inherit
      #           self
      #           inputs
      #           username
      #           hostname
      #           email
      #           ;
      #       };
      #   };
      # };
    };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-25.05";

    home-manager.url = "github:nix-community/home-manager";
    darwin = {
      url = "github:LnL7/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Pin brew ourselves: nix-homebrew's bundled brew (7.0.11) is too old for
    # current homebrew-core formulae (e.g. the `manifest_sha256` bottle field).
    # Bump this alongside homebrew-core when brew errors on unknown formula DSL.
    brew-src = {
      url = "github:Homebrew/brew/7.0.16";
      flake = false;
    };
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
      inputs.brew-src.follows = "brew-src";
    };
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
  };
}
