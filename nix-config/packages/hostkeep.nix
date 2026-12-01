{
  fetchurl,
  lib,
  stdenvNoCC,
}:
let
  version = "0.2.1";
  source =
    {
      x86_64-linux = {
        url = "https://github.com/volodymyr-malishevskyi/hostkeep/releases/download/v${version}/hostkeep-x86_64-unknown-linux-musl.tar.xz";
        sha256 = "d7120e27bd43d50d03b3fab34047a62c4321a08abf04827855406eeebb8053f0";
      };
      aarch64-darwin = {
        url = "https://github.com/volodymyr-malishevskyi/hostkeep/releases/download/v${version}/hostkeep-aarch64-apple-darwin.tar.xz";
        sha256 = "4a343bf5d3e1b59f48b0bb4e4cc8c614669d4702a50d4bd97e2e4139bd630a94";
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
