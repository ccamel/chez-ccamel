{
  fetchurl,
  lib,
  stdenvNoCC,
}:
let
  # managed by update-resource
  version = "0.32.1";
  source =
    {
      x86_64-linux = {
        url = "https://github.com/kannandreams/agent-top/releases/download/v${version}/agent-top-v${version}-x86_64-unknown-linux-gnu.tar.gz";
        # managed by update-resource
        hash = "sha256-qybQ12+JleaFig36hTG8ps9W7nM7W1c1DXCv/32pqbQ=";
        directory = "agent-top-v${version}-x86_64-unknown-linux-gnu";
      };
      aarch64-darwin = {
        url = "https://github.com/kannandreams/agent-top/releases/download/v${version}/agent-top-v${version}-aarch64-apple-darwin.tar.gz";
        # managed by update-resource
        hash = "sha256-+9apVgp3FxMx67iodbjsLSoWlKZZghfeYwwZhuxuNZA=";
        directory = "agent-top-v${version}-aarch64-apple-darwin";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "agent-top is only supported on x86_64-linux and aarch64-darwin");
in
stdenvNoCC.mkDerivation {
  pname = "agent-top";
  inherit version;

  src = fetchurl {
    inherit (source) url hash;
  };

  dontPatchELF = true;

  unpackPhase = "tar -xzf $src";

  installPhase = ''
    runHook preInstall
    install -Dm755 "${source.directory}/agent-top" "$out/bin/agent-top"
    runHook postInstall
  '';

  meta = {
    description = "Terminal dashboard for local coding agents";
    homepage = "https://agenttop.dev/";
    license = lib.licenses.mit;
    mainProgram = "agent-top";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
