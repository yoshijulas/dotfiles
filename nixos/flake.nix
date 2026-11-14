{

  description = "My NixOS Flake Config";

  nixConfig = {
    extra-substituters = [
      "https://noctalia.cachix.org"
      "https://nix-community.cachix.org"
      "https://umbriel.cachix.org"
      "https://yazi.cachix.org"
      "https://sonora.cachix.org"
      "https://cache.manic.systems"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
      "yazi.cachix.org-1:Dcdz63NZKfvUCbDGngQDAZq6kOroIrFoyO064uvLh8k="
      "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
      "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    amethyst = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:ChrisDKN/Amethyst-Mod-Manager";
    };
    appmanager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:kem-a/AppManager";
    };
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    fluxer.url = "github:Hy4ri/fluxer-flake";
    helium = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:oxcl/nix-flake-helium-browser";
    };
    luciole.url = "github:noctalia-dev/luciole/cachix";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    noctalia-greeter = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:noctalia-dev/noctalia-greeter";
    };
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    omniflake = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:fzakaria/omniflake";
    };
    openchamber = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:openchamber/openchamber";
    };
    rustowl.url = "github:nix-community/rustowl-flake";
    yazi.url = "github:sxyazi/yazi";
    sonora.url = "github:sonorahq/sonora/stable";
    opencode-hex = {
      url = "github:anomalyco/hex/v3.5.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # tack.url = "github:manic-systems/tack";
    # AI
    llm-agents.url = "github:numtide/llm-agents.nix";

  };
  outputs =
    inputs@{
      self,
      amethyst,
      chaotic,
      luciole,
      neovim-nightly-overlay,
      nixpkgs,
      noctalia,
      noctalia-greeter,
      omniflake,
      opencode-hex,
      rustowl,
      sonora,
      umbriel,
      yazi,
      ...
    }:
    {

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        system = "x86_64-linux";
        modules = [
          chaotic.nixosModules.default
          noctalia-greeter.nixosModules.default
          noctalia.nixosModules.default
          umbriel.nixosModules.default
          luciole.nixosModules.default
          ./configuration.nix
        ];
      };
    };

}
