{
  description = "NixOS and nix-darwin configurations for multiple hosts and environments";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-codex.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    qmd.url = "github:tobi/qmd";
    lig = {
      url = "github:KevenGoncalves/lig";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forEachSystem = nixpkgs.lib.genAttrs supportedSystems;
      toolboxArgsFor =
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          codexPkgs = import inputs.nixpkgs-codex {
            inherit system;
            config.allowUnfree = true;
          };
          omp = pkgs.callPackage ./packages/omp.nix { };
          agtx = pkgs.callPackage ./packages/agtx.nix { };
          agentTop = pkgs.callPackage ./packages/agent-top.nix { };
          qmd = pkgs.callPackage ./packages/qmd.nix {
            upstreamQmd = inputs.qmd.packages.${system}.qmd;
            src = inputs.qmd;
          };
          lig = inputs.lig.packages.${system}.default;
          herdr = pkgs.callPackage ./packages/herdr.nix { };
          herdrBar = pkgs.callPackage ./packages/herdr-bar.nix { };
          herdrShellProgress = pkgs.callPackage ./packages/herdr-shell-progress.nix { };
          herdrAnnotate = pkgs.callPackage ./packages/herdr-annotate.nix { };
          herdrRadar = pkgs.callPackage ./packages/herdr-radar.nix { };
          herdrRemote = pkgs.callPackage ./packages/herdr-remote.nix { };
          shepherdr = pkgs.callPackage ./packages/shepherdr.nix { };
          herd = pkgs.callPackage ./packages/herd.nix { inherit herdr omp; };
          rtk = pkgs.callPackage ./packages/rtk.nix { };
          apm = pkgs.callPackage ./packages/apm.nix { };
          livediff = pkgs.callPackage ./packages/livediff.nix { };
          kdbx = pkgs.callPackage ./packages/kdbx.nix { };
          hostkeep = pkgs.callPackage ./packages/hostkeep.nix { };
        in
        {
          inherit
            pkgs
            omp
            herdr
            herdrAnnotate
            herdrBar
            herdrRadar
            herdrShellProgress
            herdrRemote
            shepherdr
            herd
            rtk
            livediff
            kdbx
            hostkeep
            qmd
            lig
            apm
            agtx
            agentTop
            ;
          inherit (codexPkgs) codex ollama witr;
          antigravityCli = codexPkgs.antigravity-cli;
          githubCopilotCli = codexPkgs.github-copilot-cli;
          huggingFaceCli = codexPkgs.python3Packages.huggingface-hub;
        };
    in
    {
      nixosConfigurations.forge = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          inherit (toolboxArgsFor "x86_64-linux") kdbx;
          agenticArgs = toolboxArgsFor "x86_64-linux";
        };
        modules = [
          inputs.nixos-wsl.nixosModules.default
          inputs.home-manager.nixosModules.home-manager
          ./hosts/forge/nixos.nix
        ];
      };

      darwinConfigurations.tinymac = inputs.nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = {
          inherit inputs;
          inherit (toolboxArgsFor "aarch64-darwin") kdbx;
          agenticArgs = toolboxArgsFor "aarch64-darwin";
        };
        modules = [
          inputs.home-manager.darwinModules.home-manager
          ./hosts/tinymac/darwin.nix
        ];
      };

      packages.aarch64-linux.browser =
        let
          pkgs = nixpkgs.legacyPackages.aarch64-linux;
        in
        pkgs.callPackage ./browser { };

      formatter = forEachSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);
      lib.readmeDocumentation = forEachSystem (
        system:
        let
          toolboxArgs = toolboxArgsFor system;
        in
        import ./readme-metadata.nix {
          inherit toolboxArgs;
          inherit (toolboxArgs) pkgs kdbx;
        }
      );

      devShells = forEachSystem (
        system:
        let
          toolboxArgs = toolboxArgsFor system;
          inherit (toolboxArgs) pkgs;
          devopsToolbox = import ./toolboxes/devops.nix;
          devopsPackages = map (descriptor: descriptor.package toolboxArgs) devopsToolbox;
        in
        {
          devops = pkgs.mkShell {
            packages = devopsPackages;
            shellHook = ''
              export SHELL="${pkgs.zsh}/bin/zsh"
              export TOOLBOX_NAME="devops"
              export TOOLBOX_PROMPT="🛠️"
            '';
          };
        }
      );

      checks = {
        x86_64-linux.forge = self.nixosConfigurations.forge.config.system.build.toplevel;
        aarch64-darwin.tinymac = self.darwinConfigurations.tinymac.config.system.build.toplevel;
      };
    };
}
