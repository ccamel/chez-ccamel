{
  lib,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "herdr-annotate";
  # managed by update-resource
  version = "0.14.0-unstable-2026-11-30";

  # Cargo.lock is read during evaluation, including on the other host platform.
  src =
    let
      # managed by update-resource
      rev = "ba3ca14e00cdcb01d6833b064c731ba3efe2cac0";
      # managed by update-resource
      hash = "sha256-0yBGfRUBGgm6b1aMunBo6ssuh6G35uZzpAsoXNkKqVk=";
    in
    builtins.fetchTarball {
      url = "https://github.com/plannotator/herdr-annotate/archive/${rev}.tar.gz";
      sha256 = hash;
    };

  cargoRoot = "rust";
  buildAndTestSubdir = "rust";
  cargoLock.lockFile = "${finalAttrs.src}/rust/Cargo.lock";
  cargoBuildFlags = [ "--ignore-rust-version" ];
  cargoTestFlags = [ "--ignore-rust-version" ];

  installPhase = ''
    runHook preInstall
    cp -R . "$out"
    install -Dm755 target/*/release/herdr-annotate "$out/bin/herdr-annotate.exe"
    runHook postInstall
  '';

  meta = {
    description = "HerdR plugin for annotating terminal selections as agent context";
    homepage = "https://github.com/plannotator/herdr-annotate";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
  };
})
