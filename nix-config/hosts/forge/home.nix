{ inputs, pkgs, ... }:
{
  imports = [
    ../../home/common.nix
    ../../home/modules/sops.nix
    ../../home/modules/git-signing.nix
    ../../home/modules/git-mine.nix
    ../../home/modules/git-corp.nix
    inputs.nix-index-database.homeModules.nix-index
  ];

  home = {
    username = "chris";
    homeDirectory = "/home/chris";
    stateVersion = "25.11";
  };

  home.packages = [ pkgs.chafa ];

  home.sessionVariables.CHEZ_CCAMEL_ROOT = "/home/chris/src/mine/chez-ccamel";
  _module.args.herdrReaderModDir = "/mnt/c/Users/ccamel/.config/herdr-app/mods/reader";

  xdg.enable = true;
  xdg.configFile."rebar3/rebar.config".text = ''
    {ssl_cacerts_path, "/etc/ssl/certs/ca-certificates.crt"}.
  '';

}
