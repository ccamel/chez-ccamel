{
  agenticArgs,
  lib,
  pkgs,
  ...
}:
let
  descriptors = import ../../agentic/packages.nix;
  ompConfig = (pkgs.formats.yaml { }).generate "omp-config.yml" (
    import ../../agentic/omp.nix { inherit pkgs; }
  );
  extensionNames = map (extension: extension.pname) (
    builtins.fromJSON (builtins.readFile ../../agentic/omp-npm-extensions.json)
  );
  managedExtensionPattern = "^/nix/store/[a-z0-9]{32}-((${lib.concatStringsSep "|" extensionNames})-[^/]*|herdr-omp-release\\.ts)$";
in
{
  home.packages = map (descriptor: descriptor.package agenticArgs) (
    builtins.filter (descriptor: descriptor.install or true) descriptors
  );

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
    fi
  '';
}
