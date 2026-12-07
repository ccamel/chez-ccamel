{ config, pkgs, ... }:
{
  programs.zsh = {
    # Keep the pre-26.05 location while home.stateVersion stays at 25.11.
    dotDir = config.home.homeDirectory;
    enable = true;
    plugins = [
      {
        name = "zsh-vi-mode";
        src = pkgs.zsh-vi-mode;
        file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      }
    ];
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = import ./aliases.nix;
    history = {
      path = "$HOME/.zsh_history";
      size = 100000;
      save = 100000;
      share = true;
      ignoreDups = true;
      expireDuplicatesFirst = true;
    };
    envExtra = ''
      # Lig re-execs Zsh without -c, dropping commands from OMP's !/!! PTYs.
      # Keep it for terminal prompts, not shells started to execute a command.
      if [[ -o interactive && -v ZSH_EXECUTION_STRING ]]; then
        export LIG_DISABLE=1
      fi
    '';
    initContent = builtins.readFile ./config + ''
      toolbox() {
        if (( $# != 1 )) || [[ $1 != devops ]]; then
          print -u2 "usage: toolbox devops"
          return 2
        fi

        if [[ ''${TOOLBOX_NAME-} == devops ]]; then
          return
        fi

        nix develop \
          "$CHEZ_CCAMEL_ROOT/nix-config#devops" \
          --command zsh
      }
    '';
  };
}
