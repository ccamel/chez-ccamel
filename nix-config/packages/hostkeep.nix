{
  fetchurl,
  lib,
  stdenvNoCC,
}:
let
  # managed by update-resource
  version = "0.2.1";
  source =
    {
      x86_64-linux = {
        url = "https://github.com/volodymyr-malishevskyi/hostkeep/releases/download/v${version}/hostkeep-x86_64-unknown-linux-musl.tar.xz";
        # managed by update-resource
        hash = "sha256-1xIOJ71D1Q0Ds/qzQEemLEMhoIq/BIJ4VUBu7ruAU/A=";
      };
      aarch64-darwin = {
        url = "https://github.com/volodymyr-malishevskyi/hostkeep/releases/download/v${version}/hostkeep-aarch64-apple-darwin.tar.xz";
        # managed by update-resource
        hash = "sha256-SjQ79dPhtZ9IsLtOTMjGFGadRwKlDUvZfi5BOb1jCpQ=";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "hostkeep is only supported on x86_64-linux and aarch64-darwin");
in
stdenvNoCC.mkDerivation {
  pname = "hostkeep";
  inherit version;

  src = fetchurl source;

  dontPatchELF = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 hostkeep "$out/bin/hostkeep"
    runHook postInstall
  '';

  meta = {
    description = "Terminal UI and command-line editor for hosts files";
    homepage = "https://github.com/volodymyr-malishevskyi/hostkeep";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "hostkeep";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
