{
  fetchurl,
  lib,
  stdenvNoCC,
}:
let
  # managed by update-resource
  version = "0.14.0";
  source =
    {
      x86_64-linux = {
        url = "https://github.com/daxartio/kdbx/releases/download/${version}/kdbx-${version}-x86_64-unknown-linux-musl.tar.gz";
        # managed by update-resource
        hash = "sha256-8RuMOOHKJ0tO8k5slGOxPunGVS/68r/zFJUavv84CRI=";
        directory = "kdbx-${version}-x86_64-unknown-linux-musl";
      };
      aarch64-darwin = {
        url = "https://github.com/daxartio/kdbx/releases/download/${version}/kdbx-${version}-aarch64-apple-darwin.tar.gz";
        # managed by update-resource
        hash = "sha256-cQRSwXrTsBpjz+F0kYv8AHlbH9Hl6hKUx/itWNtsp8M=";
        directory = "kdbx-${version}-aarch64-apple-darwin";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "kdbx is only supported on x86_64-linux and aarch64-darwin");
in
stdenvNoCC.mkDerivation {
  pname = "kdbx";
  inherit version;

  src = fetchurl {
    inherit (source) url hash;
  };

  dontPatchELF = true;

  unpackPhase = "tar -xzf $src";

  installPhase = ''
    runHook preInstall
    install -Dm755 "${source.directory}/kdbx" "$out/bin/kdbx"
    runHook postInstall
  '';

  meta = {
    description = "Terminal password manager for KDBX databases";
    homepage = "https://github.com/daxartio/kdbx";
    license = lib.licenses.mit;
    mainProgram = "kdbx";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
