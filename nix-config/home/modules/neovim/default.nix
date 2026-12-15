{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    # Keep the pre-26.05 defaults while home.stateVersion stays at 25.11.
    withPython3 = true;
    withRuby = true;
  };

  home.packages = with pkgs; [
    gcc
    gnumake
    nil
    nixfmt
    statix
    tree-sitter
    unzip
  ];

  xdg.configFile."nvim".source = ./config;
}
