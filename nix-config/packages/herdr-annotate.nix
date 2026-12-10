{
  lib,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "herdr-annotate";
  # managed by update-resource
  version = "0.21.1-unstable-2026-12-09";

  # Cargo.lock is read during evaluation, including on the other host platform.
  src =
    let
      # managed by update-resource
      rev = "55662acdaf217a33c8a77006f19dac07189c7868";
      # managed by update-resource
      hash = "sha256-P+HZZLEnzoXtd6XOehzRy/LVULU9pVICRIqc0X/cSB8=";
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
