{
  config,
  inputs,
  kdbx,
  pkgs,
  ...
}:
{
  imports = [ inputs.lig.homeModules.default ];

  home = {
    # HerdR's embedded terminal does not apply bold ANSI colours as bright variants.
    sessionVariables.EZA_COLORS = "di=94";
    sessionPath = [ "$HOME/.local/bin" ];
    file.".local/bin/.keep".text = "";

    packages = with pkgs; [
      # Search and navigation
      ripgrep
      fd

      # Files and output
      eza
      tree
      file
      _7zz
      zip
      glow
      imagemagick
      exiftool
      poppler-utils
      qpdf
      # Data and scripting
      jq
      yq-go
      python3

      # HTTP
      curl
      wget

      # System
      btop
      dust
      procs
      inputs.nixpkgs-codex.legacyPackages.${pkgs.stdenv.hostPlatform.system}.witr
      which
      just
      lazydocker

      age
      gnupg
      sops
      kdbx
    ];
  };

  programs = {
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    nix-index = {
      enable = true;
      enableZshIntegration = true;
    };

    nix-index-database.comma.enable = true;

    bat = {
      enable = true;
      config = {
        pager = "less";
        italic-text = "always";
        map-syntax = ".ignore:.gitignore";
      };
    };

    fzf = {
      enable = true;
      enableZshIntegration = true;
    };
    lig = {
      enable = true;
      enableZshIntegration = true;
      # Upstream's git completion tests invoke git inside the Nix sandbox.
      package = inputs.lig.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
        nativeCheckInputs = (old.nativeCheckInputs or [ ]) ++ [ pkgs.gitMinimal ];
      });
      settings = {
        ui = {
          theme = "gruvbox";
          border = "rounded";
          icons = "auto";
          height = 8;
        };
      };
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
  };

}
