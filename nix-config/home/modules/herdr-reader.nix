{
  config,
  lib,
  pkgs,
  ...
}:
let
  reader = pkgs.callPackage ../../packages/herdr-reader.nix { };
  modDir = config._module.args.herdrReaderModDir or "${config.xdg.configHome}/herdr-app/mods/reader";
in
{
  home.activation.installHerdrReader = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    # Herdr rejects mod imports that resolve outside the mod directory.
    $DRY_RUN_CMD ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg "${modDir}/renderer"}
    $DRY_RUN_CMD ${pkgs.coreutils}/bin/cp --remove-destination ${reader}/main.js ${reader}/mod.json ${lib.escapeShellArg "${modDir}/"}
    $DRY_RUN_CMD ${pkgs.coreutils}/bin/cp --remove-destination ${reader}/renderer/render.mjs ${lib.escapeShellArg "${modDir}/renderer/"}
  '';
}
