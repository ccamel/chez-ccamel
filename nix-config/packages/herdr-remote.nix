{
  fetchFromGitHub,
  lib,
  python3,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "herdr-remote";
  # managed by update-resource
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "dcolinmorgan";
    repo = "herdr-remote";
    # managed by update-resource
    rev = "590a1c4c552352a00a6386f88f73c9f618c26677";
    # managed by update-resource
    hash = "sha256-jgwuS5AfyKdiJc/NG/9HXrXqdQ6k6pE203hcV8jAVcs=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm444 herdr-plugin.toml "$out/herdr-plugin.toml"
    install -Dm444 relay/on_event.py "$out/relay/on_event.py"
    substituteInPlace "$out/herdr-plugin.toml" \
      --replace-fail '["uv", "run", "--script",' '["${python3}/bin/python3",'
    runHook postInstall
  '';

  meta = {
    description = "HerdR plugin for remote agent monitoring and approvals";
    homepage = "https://github.com/dcolinmorgan/herdr-remote";
    license = lib.licenses.agpl3Plus;
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
  };
})
