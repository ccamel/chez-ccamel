{
  lib,
  fetchurl,
  makeWrapper,
  glibc,
  stdenvNoCC,
}:
let
  # managed by update-resource
  version = "19.6.0";
  source =
    {
      x86_64-linux = {
        url = "https://github.com/can1357/oh-my-pi/releases/download/v${version}/omp-linux-x64";
        # managed by update-resource
        hash = "sha256-fipc6Df5kkt/fz+9X3RXf9zPCPl+QodtRIFHLifCbXw=";
      };
      aarch64-darwin = {
        url = "https://github.com/can1357/oh-my-pi/releases/download/v${version}/omp-darwin-arm64";
        # managed by update-resource
        hash = "sha256-d2Y1e4r8OPOVQ3G0+HOq1Mqwm4XEQXE7raA1w6035FM=";
      };
      aarch64-linux = {
        url = "https://github.com/can1357/oh-my-pi/releases/download/v${version}/omp-linux-arm64";
        # managed by update-resource
        hash = "sha256-27JrRNpKesh84k/YPfRtpLc1pDqchzeCwv2psp+zMXI=";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "omp is unsupported on ${stdenvNoCC.hostPlatform.system}");
  linuxLoader =
    if stdenvNoCC.hostPlatform.isAarch64 then "ld-linux-aarch64.so.1" else "ld-linux-x86-64.so.2";
in
stdenvNoCC.mkDerivation {
  pname = "omp";
  inherit version;

  src = fetchurl source;

  dontUnpack = true;

  # Upstream ships a self-contained bun-compiled executable: fetching it beats
  # building the bun2nix + rust-overlay toolchain from source on every flake
  # update. `autoPatchelfHook` rewrites the ELF and corrupts bun's embedded
  # bundle trailer, so only the dynamic-linker path is fixed via a wrapper
  # that execs the untouched binary through the correct `ld.so`; glibc's own
  # loader already finds libc/libm/libpthread/libdl next to itself. Preserve
  # argv[0] so Lig's process mirror exposes omp rather than ld.so.
  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [ makeWrapper ];

  installPhase =
    if stdenvNoCC.hostPlatform.isLinux then
      ''
        runHook preInstall
        install -Dm755 "$src" "$out/libexec/omp"
        makeWrapper "${glibc}/lib/${linuxLoader}" "$out/bin/omp" --argv0 omp --add-flags "$out/libexec/omp"
        runHook postInstall
      ''
    else
      ''
        runHook preInstall
        install -Dm755 "$src" "$out/bin/omp"
        runHook postInstall
      '';

  meta = {
    description = "Terminal-first AI coding agent";
    homepage = "https://github.com/can1357/oh-my-pi";
    license = lib.licenses.mit;
    mainProgram = "omp";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
      "aarch64-linux"
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
