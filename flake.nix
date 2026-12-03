{
  description = "Multi-host NixOS flake (Snowfall Lib + Home Manager)";
  # Snowfall packages/ = custom derivations (flake outputs).
  # mine.packages = HM user package groups (modules/home/packages/).

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Noctalia ecosystem — no nixpkgs.follows so Cachix hashes match.
    # All three publish on branch `cachix` for binary-cache-aligned revs.
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter/cachix";
    umbriel.url = "github:noctalia-dev/umbriel/cachix";

    # Upstream is effectively unmaintained; rev is pinned only via flake.lock —
    # update deliberately, never on a casual `nix flake update`.
    snowfall-lib = {
      url = "github:snowfallorg/lib";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.rust-overlay.follows = "rust-overlay";
    };

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # v0.7.0 has no flake inputs; do not set nixpkgs.follows.
    nix-flatpak.url = "github:gmodena/nix-flatpak/v0.7.0";

    # Not in nixpkgs yet (browser-fork maintainer policy). Prebuilt betas.
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs:
    inputs.snowfall-lib.mkFlake {
      inherit inputs;
      src = ./.;

      # Options/lib live under mine.* — not tied to a username.
      snowfall.namespace = "mine";

      # Prefer this over nixpkgs.config modules (conflicts with Snowfall's pkgs).
      channels-config.allowUnfree = true;

      overlays = [ inputs.rust-overlay.overlays.default ];

      systems.modules.nixos = [
        inputs.lanzaboote.nixosModules.lanzaboote
        inputs.umbriel.nixosModules.default
        inputs.noctalia-greeter.nixosModules.default
        ./systems/common.nix
      ];
      homes.modules = [
        inputs.umbriel.homeModules.default
        inputs.noctalia.homeModules.default
        inputs.nix-flatpak.homeManagerModules.nix-flatpak
        inputs.zen-browser.homeModules.beta
        ./homes/common.nix
      ];

      # Replace Snowfall's default alejandra formatter.
      outputs-builder = channels: {
        formatter = inputs.treefmt-nix.lib.mkWrapper channels.nixpkgs {
          projectRootFile = "flake.nix";
          programs.nixfmt.enable = true;
        };
      };
    };
}
