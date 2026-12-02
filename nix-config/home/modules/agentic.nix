{
  agenticArgs,
  lib,
  pkgs,
  ...
}:
let
  inherit (agenticArgs)
    herdr
    herdrAnnotate
    herdrBar
    herdrRadar
    herdrRemote
    herdrShellProgress
    shepherdr
    ;
  descriptors = import ../../agentic/packages.nix;
  ompConfig = (pkgs.formats.yaml { }).generate "omp-config.yml" (
    import ../../agentic/omp.nix { inherit pkgs; }
  );
  extensionNames = map (extension: extension.pname) (
    builtins.fromJSON (builtins.readFile ../../agentic/omp-npm-extensions.json)
  );
  managedExtensionPattern = "^/nix/store/[a-z0-9]{32}-((${lib.concatStringsSep "|" extensionNames})-[^/]*|herdr-omp-release\\.ts)$";
  shepherdrPlugin = pkgs.writeTextFile {
    name = "shepherdr-herdr-plugin";
    destination = "/herdr-plugin.toml";
    text =
      lib.replaceStrings [ ''command = ["shepherdr",'' ] [ ''command = ["${shepherdr}/bin/shepherdr",'' ]
        (builtins.readFile ../../agentic/herdr/herdr-plugin.toml);
  };
  progressWatcher = pkgs.writeShellScript "herdr-shell-progress" ''
    export HERDR_PLUGIN_CONFIG_DIR="''${XDG_CONFIG_HOME:-$HOME/.config}/herdr/plugins/config/bayoudhi.shell-progress"
    exec ${herdrShellProgress}/target/release/herdr-shell-progress "$@"
  '';
  # Linking a plugin does not run its startup hooks in an existing server.
  # On an explicit interactive launch, start those hooks without stopping panes.
  herdrLauncher = pkgs.writeShellScriptBin "herdr" ''
    session_args=()
    if [ "$#" -eq 1 ] && [[ "$1" == --session=* ]]; then
      session_args=("$1")
    elif [ "$#" -eq 2 ] && [ "$1" = --session ]; then
      session_args=("$1" "$2")
    elif [ "$#" -ne 0 ]; then
      exec ${herdr}/bin/herdr "$@"
    fi
    case "$(${herdr}/bin/herdr "''${session_args[@]}" status server)" in
      *"status: running"*)
        ${herdr}/bin/herdr "''${session_args[@]}" plugin action invoke state-start --plugin hhdebb.herdr-radar >/dev/null || \
          echo "herdr: could not start radar; inspect the plugin logs" >&2
        ${herdr}/bin/herdr "''${session_args[@]}" plugin action invoke start-titles --plugin herdr-bar >/dev/null || \
          echo "herdr: could not start the title watcher; inspect the plugin logs" >&2
        ;;
    esac
    exec ${herdr}/bin/herdr "$@"
  '';
in
{
  home.packages =
    map (descriptor: descriptor.package agenticArgs) (
      builtins.filter (descriptor: descriptor.install or true) descriptors
    )
    ++ [ (lib.hiPrio herdrLauncher) ];

  programs.zsh.initContent = lib.mkAfter ''
    HSP_BIN=''${HSP_BIN:-${progressWatcher}}
    source ${herdrShellProgress}/shell/init.zsh
  '';

  home.activation.configureAgentic = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -z "''${DRY_RUN_CMD:-}" ]; then
      omp_dir="$HOME/.omp/agent"
      ${pkgs.coreutils}/bin/mkdir -p "$omp_dir/extensions"
      omp_config="$omp_dir/config.yml"
      if [ ! -e "$omp_config" ] && [ ! -L "$omp_config" ]; then
        ${pkgs.coreutils}/bin/install -m 600 ${ompConfig} "$omp_config"
      else
        # Preserve custom settings and extensions while refreshing Nix-owned fields.
        omp_tmp="$(${pkgs.coreutils}/bin/mktemp "$omp_dir/.config.yml.XXXXXXXX")"
        export OMP_MANAGED_PATTERN=${lib.escapeShellArg managedExtensionPattern}
        export OMP_DEFAULT_CONFIG=${lib.escapeShellArg (toString ompConfig)}
        export OMP_EXISTING_CONFIG="$omp_config"
        ${pkgs.yq-go}/bin/yq eval-all 'select(fileIndex == 0) * select(fileIndex == 1)' \
          "$omp_config" ${ompConfig} > "$omp_tmp"
        ${pkgs.yq-go}/bin/yq eval -i '.extensions = ((load(strenv(OMP_EXISTING_CONFIG)).extensions // [] | map(select(tag != "!!str" or (test(strenv(OMP_MANAGED_PATTERN)) | not)))) + load(strenv(OMP_DEFAULT_CONFIG)).extensions)' "$omp_tmp"
        if ! ${pkgs.diffutils}/bin/cmp -s "$omp_tmp" "$omp_config"; then
          ${pkgs.coreutils}/bin/mv -f "$omp_tmp" "$omp_config"
        else
          ${pkgs.coreutils}/bin/rm "$omp_tmp"
        fi
      fi
      ${pkgs.coreutils}/bin/env -u PI_CONFIG_DIR -u PI_CODING_AGENT_DIR \
        ${herdr}/bin/herdr integration install omp >/dev/null

      config_home="''${XDG_CONFIG_HOME:-$HOME/.config}"
      if [ ! -e "$config_home/herdr/config.toml" ] && [ ! -L "$config_home/herdr/config.toml" ]; then
        ${pkgs.coreutils}/bin/install -Dm600 ${../../agentic/herdr/config.toml} "$config_home/herdr/config.toml"
      fi

      # Use the offline registry even if a different HerdR version is running;
      # activation must neither start nor restart a server or its plugins.
      offline_dir="$(${pkgs.coreutils}/bin/mktemp -d "''${TMPDIR:-/tmp}/herdr-offline.XXXXXXXX")"
      for plugin in ${
        lib.concatMapStringsSep " " (path: lib.escapeShellArg (toString path)) [
          herdrAnnotate
          shepherdrPlugin
          herdrRemote
          herdrRadar
          herdrBar
          herdrShellProgress
        ]
      }; do
        HERDR_SOCKET_PATH="$offline_dir/socket" ${herdr}/bin/herdr plugin link "$plugin" --enabled >/dev/null
      done
      ${pkgs.coreutils}/bin/rmdir "$offline_dir"
    fi
  '';
}
