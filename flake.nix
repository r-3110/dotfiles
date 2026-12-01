{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    determinate.url = "github:DeterminateSystems/determinate";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    skills = {
      url = "path:./nix/skills";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.agent-skills.inputs.home-manager.follows = "home-manager";
    };
    mcp = {
      url = "path:./nix/mcp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    version-lsp = {
      url = "github:skanehira/version-lsp";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-darwin,
      home-manager,
      nix-darwin,
      nix-homebrew,
      llm-agents,
      skills,
      mcp,
      determinate,
      nix-index-database,
      version-lsp,
      ...
    }:
    let
      # 複数システムをサポートするヘルパー関数
      mkHomeConfiguration =
        nixpkgsInput: system: username: homeDirectory: extraModules:
        let
          pkgs = import nixpkgsInput {
            inherit system;
            config.allowUnfree = true;
            overlays = [ (import ./nix/overlays/worktrunk.nix) ];
          };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./nix/home/common.nix
            (import ./nix/agent-teams {
              agentPackages = llm-agents.packages.${system};
            })
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
              home.packages = [
                # llm-agents.packages.${system}.copilot-cli
                llm-agents.packages.${system}.antigravity-cli
                llm-agents.packages.${system}.claude-code
                llm-agents.packages.${system}.opencode
                llm-agents.packages.${system}.hunk
                llm-agents.packages.${system}.tuicr
                llm-agents.packages.${system}.agent-desktop
                llm-agents.packages.${system}.agent-slack

                version-lsp.packages.${system}.default
              ];
            }
          ]
          ++ extraModules;
        };
    in
    {
      # macOS for work
      homeConfigurations."macos-work" =
        mkHomeConfiguration nixpkgs-darwin "aarch64-darwin" "ryo" "/Users/ryo"
          [
            skills.homeManagerModules.default
            mcp.homeManagerModules.default
            nix-index-database.homeModules.default
            ./nix/home/macos-work.nix
          ];

      # Linux (x86_64)
      homeConfigurations."linux" = mkHomeConfiguration nixpkgs "x86_64-linux" "ryo" "/home/ryo" [
        skills.homeManagerModules.default
        mcp.homeManagerModules.default
        ./nix/home/linux.nix
      ];

      # デフォルト設定（macOS Apple Silicon）
      homeConfigurations."macos" =
        mkHomeConfiguration nixpkgs-darwin "aarch64-darwin" "ryo" "/Users/ryo"
          [
            skills.homeManagerModules.default
            mcp.homeManagerModules.default
            ./nix/home/macos.nix
          ];

      # nix-darwin configuration (macOS for work)
      darwinConfigurations."macos-work" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        modules = [
          determinate.darwinModules.default
          nix-homebrew.darwinModules.nix-homebrew
          ./nix/darwin/configuration.nix
        ];
      };
    };
}
