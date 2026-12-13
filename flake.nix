{
  description = "Nix Configurations of Qiru Yang";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/release-26.11";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpkgs-old.url = "github:nixos/nixpkgs/release-26.05";

    system-manager = {
      url = "github:numtide/system-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin-old = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-old";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    disko = {
      url = "github:nix-community/disko/v1.12.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agent-multiplexer.url = "github:yayj/agent-multiplexer";
  };

  outputs = {self, ...} @ inputs:
    with inputs; let
      lib = nixpkgs.lib;
      helpers = import ./helpers.nix inputs;

      hosts = {
        cc = {
          system = "x86_64-linux";
          modules = ["emacs" "server"];
        };
        Freedom = {
          system = "x86_64-darwin";
          modules = ["browsers" "btc" "dev" "emacs" "im"];
        };
        Liberty = {
          system = "aarch64-darwin";
          modules = ["browsers" "dev" "emacs" "im" "office" "utilities"];
        };
        nix-lab = {
          system = "x86_64-linux";
          modules = ["dev" "emacs" "nixos" "server"];
        };
        ros = {
          system = "aarch64-linux";
          modules = ["emacs" "server"];
        };
      };
    in {
      darwinConfigurations =
        lib.mapAttrs
        (name: host: helpers.mkDarwin name host)
        (lib.filterAttrs (_: host: helpers.isDarwin host) hosts);
      nixosConfigurations =
        lib.mapAttrs
        (name: host: helpers.mkNixos name host)
        (lib.filterAttrs (_: host: helpers.isNixos host) hosts);
      systemConfigs =
        lib.mapAttrs
        (name: host: helpers.mkSystemConfigs name host)
        (lib.filterAttrs (_: {
          modules,
          system,
          ...
        }:
          (builtins.elem "server" modules)
          && (builtins.elem system ["aarch64-linux" "x86_64-linux"])
          && !(builtins.elem "nixos" modules))
        hosts);
      packages =
        lib.foldl' lib.recursiveUpdate {}
        (lib.mapAttrsToList (name: host:
          lib.setAttrByPath [host.system name] (helpers.buildEnv name host))
        hosts);
    };
}
