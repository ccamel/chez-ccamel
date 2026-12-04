{
  inputs,
  agenticArgs,
  kdbx,
  pkgs,
  ...
}:
{
  wsl = {
    enable = true;
    defaultUser = "chris";
    interop.register = true;
  };
  virtualisation.docker = {
    enable = true;
    package = pkgs.docker_29;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  networking.hostName = "forge";
  security.pki.certificateFiles = [ ../../assets/zscaler-root-ca.pem ];

  environment = {
    systemPackages = [ pkgs.xdg-utils ];

    sessionVariables = {
      SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";
      REQUESTS_CA_BUNDLE = "/etc/ssl/certs/ca-certificates.crt";
      CURL_CA_BUNDLE = "/etc/ssl/certs/ca-certificates.crt";
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  programs = {
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 14d --keep 5";
      };
    };

    zsh.enable = true;
    nix-ld.enable = true;

  };

  users.users.chris = {
    isNormalUser = true;
    home = "/home/chris";
    # Real UID of the account; NixOS-WSL defaults to 1000 and Home Manager checks it.
    uid = 1001;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "docker"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs kdbx agenticArgs; };
    sharedModules = [ inputs.sops-nix.homeManagerModules.sops ];
    users.chris = {
      imports = [ ./home.nix ];
    };
  };

  system.stateVersion = "25.11";
}
