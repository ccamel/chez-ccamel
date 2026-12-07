{
  lib,
  callPackage,
  writeShellApplication,
  writeText,
  formats,
  bash,
  bat,
  coreutils,
  eza,
  gitMinimal,
  jq,
  neovim,
  ripgrep,
  starship,
  zsh,
  zsh-vi-mode,
  pkgs,
}:
let
  herdr = callPackage ../packages/herdr.nix { };
  omp = callPackage ../packages/omp.nix { };
  zshDir = ../home/modules/zsh;
  aliases = import (zshDir + "/aliases.nix");
  zshrc = writeText "atelier-zshrc" ''
    autoload -Uz compinit
    compinit -d "$XDG_CACHE_HOME/zcompdump"
    ${lib.concatLines (
      lib.mapAttrsToList (name: value: "alias ${name}=${lib.escapeShellArg value}") aliases
    )}
    ${builtins.readFile (zshDir + "/config")}
    export EDITOR=nvim
    source ${zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
    eval "$(starship init zsh)"
  '';
  herdrConfig = writeText "atelier-herdr.toml" ''
    ${lib.replaceStrings [ "[ui]\n" ] [ "[ui]\nsidebar_width = 20\nsidebar_max_width = 20\n" ] (
      builtins.readFile ../agentic/herdr/config.toml
    )}
    [update]
    version_check = false
    manifest_check = false
  '';
  # Git takes longer than Starship's default budget under emulation.
  starshipConfig = writeText "atelier-starship.toml" ''
    command_timeout = 5000
    ${builtins.readFile ../home/modules/starship/config.toml}
  '';
  ompConfig = (formats.yaml { }).generate "atelier-omp.yml" (
    let
      config = import ../agentic/omp.nix { inherit pkgs; };
    in
    {
      inherit (config)
        composer
        display
        setupVersion
        statusLine
        symbolPreset
        theme
        ;
    }
  );
in
writeShellApplication {
  name = "chez-atelier";
  runtimeInputs = [
    bash
    bat
    coreutils
    eza
    gitMinimal
    herdr
    jq
    neovim
    omp
    ripgrep
    starship
    zsh
  ];
  text = ''
    export ATELIER_ZSHRC=${zshrc}
    export ATELIER_HERDR_CONFIG=${herdrConfig}
    export ATELIER_OMP_CONFIG=${ompConfig}
    export ATELIER_SESSION=${./session.jsonl}
    export STARSHIP_CONFIG=${starshipConfig}
    export SHELL=${lib.getExe zsh}
    ${builtins.readFile ./launch.sh}
  '';
}
